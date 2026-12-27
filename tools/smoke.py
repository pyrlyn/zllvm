#!/usr/bin/env python3
"""Correctness smoke suite for the corpus.

Every program is built several ways per toolchain and must print exactly the
blessed output in corpus/expect:

  O0g, O2        clang compile and link
  llc-O0g/O2     clang emits bitcode, llc generates the object (the backend-only path)
  lld-O2         O2 objects linked by the toolchain's ld64.lld
  cross-A-B      first file by toolchain A at O0g, the rest by B at O2 (ABI agreement)

It also checks that compiling twice gives identical objects, that -g does not
change the generated code, and that the O0g debug info verifies.
Variants a toolchain cannot run are reported as skipped, never as passed.

  tools/smoke.py --cc base=~/.cache/zllvm/build/<tag>-release/bin --cc apple=$(xcrun -f clang)
"""
import argparse
import concurrent.futures
import pathlib
import shutil
import subprocess
import sys
import tempfile

import corpus


def run(cmd, **kw):
    return subprocess.run(cmd, cwd=corpus.CORPUS, capture_output=True, text=True, **kw)


def must(cmd):
    proc = run(cmd)
    if proc.returncode != 0:
        raise RuntimeError(f"command failed ({proc.returncode}): {' '.join(map(str, cmd))}\n{proc.stderr[-2000:]}")
    return proc


def text_bytes(obj):
    return must(["xcrun", "otool", "-t", str(obj)]).stdout.split("\n", 1)[1]


class Unit:
    """All variants of one program for one toolchain."""

    def __init__(self, tc, prog, work, args):
        self.tc, self.prog, self.args = tc, prog, args
        self.dir = work / tc.name / prog["name"]
        self.dir.mkdir(parents=True)
        self.runs, self.checks, self.skipped = {}, {}, []   # variant -> (exit status, stdout); check -> failure or None; reasons

    def objects(self, config, tag="", via_llc=False, extra=()):
        objs = []
        for i, src in enumerate(self.prog["src"]):
            obj = self.dir / f"{config}{tag}.{i}.o"
            flags = corpus.CONFIGS[config] + list(extra)
            if via_llc:
                bc = obj.with_suffix(".bc")
                must(corpus.compile_cmd(self.tc, self.prog, src, flags, bc, emit_llvm=True))
                must([self.tc.tool("llc"), "-O0" if config == "O0g" else "-O2", "-filetype=obj", str(bc), "-o", str(obj)])
            else:
                must(corpus.compile_cmd(self.tc, self.prog, src, flags, obj))
            objs.append(obj)
        return objs

    def execute(self, variant, objs, lld=False, driver=None):
        exe = self.dir / variant
        must(corpus.link_cmd(driver or self.tc, self.prog, objs, exe, lld=lld))
        proc = run([str(exe), str(self.args.scale_of(self.prog))], timeout=600)
        self.runs[variant] = (proc.returncode, proc.stdout)

    def check(self, name, ok, detail):
        self.checks[name] = None if ok else detail

    def build_all(self, others):
        full = self.args.scale == "smoke"
        built = {}
        for config in corpus.CONFIGS:
            built[config] = self.objects(config)
            self.execute(config, built[config])
            if not full:
                continue
            again = self.objects(config, tag=".rep")
            self.check(f"deterministic-{config}", all(a.read_bytes() == b.read_bytes() for a, b in zip(built[config], again)),
                       "two identical compiles produced different objects")
            if self.tc.tool("llc"):
                self.execute(f"llc-{config}", self.objects(config, tag=".llc", via_llc=True))
            else:
                self.skipped.append(f"llc-{config}: no llc in toolchain")
        if not full:
            return
        with_g = self.objects("O2", tag=".g", extra=["-g"])
        self.check("g-invariant-O2", all(text_bytes(a) == text_bytes(b) for a, b in zip(built["O2"], with_g)), "-g changed the O2 code")
        if self.tc.tool("ld64.lld"):
            self.execute("lld-O2", built["O2"], lld=True)
        else:
            self.skipped.append("lld-O2: no ld64.lld in toolchain")
        dwarfdump = [self.tc.tool("llvm-dwarfdump")] if self.tc.tool("llvm-dwarfdump") else ["xcrun", "dwarfdump"]
        verify = [run(dwarfdump + ["--verify", str(obj)]) for obj in built["O0g"]]
        has_main = "DW_TAG_subprogram" in run(dwarfdump + ["--name", "main", str(built["O0g"][0])]).stdout
        self.check("debug-info-O0g", all(v.returncode == 0 for v in verify) and has_main, "dwarfdump --verify failed or main has no DIE")
        if self.prog.get("cross"):
            for other in others:
                mixed = [built["O0g"][0]] + Unit.cross_objects(other, self)
                self.execute(f"cross-{self.tc.name}-{other.name}", mixed)

    @staticmethod
    def cross_objects(other_tc, unit):
        objs = []
        for i, src in enumerate(unit.prog["src"][1:], 1):
            obj = unit.dir / f"cross-{other_tc.name}.{i}.o"
            must(corpus.compile_cmd(other_tc, unit.prog, src, corpus.CONFIGS["O2"], obj))
            objs.append(obj)
        return objs


def can_bless(units, runs, checks, xfail, expected_exit):
    if not units or not runs or len(set(runs.values())) != 1:
        return False
    if any(not {"O0g", "O2"}.issubset(u.runs) for u in units):
        return False
    if any(failure and key not in xfail for key, failure in checks.items()):
        return False
    return next(iter(runs.values()))[0] == expected_exit


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--cc", action="append", required=True, metavar="NAME=CLANG_OR_BINDIR", help="toolchain; repeat for differential runs")
    ap.add_argument("--only", action="append", help="program name; repeatable")
    ap.add_argument("--scale", choices=["smoke", "bench"], default="smoke", help="bench: kernels at benchmark size, O0g and O2 only")
    ap.add_argument("--bless", action="store_true", help="write corpus/expect when every variant of every toolchain agrees")
    ap.add_argument("-j", type=int, default=4)
    args = ap.parse_args()
    if not 1 <= args.j <= 256:
        ap.error("jobs must be between 1 and 256")
    args.scale_of = lambda prog: 1 if args.scale == "smoke" else prog["bench"]
    tcs = corpus.toolchains(args.cc)
    progs = corpus.programs(kind="kernel" if args.scale == "bench" else None, only=args.only)
    work = pathlib.Path(tempfile.mkdtemp(prefix="zllvm-smoke-"))
    units = [Unit(tc, prog, work, args) for prog in progs for tc in tcs]

    def build(unit):
        try:
            unit.build_all([tc for tc in tcs if tc is not unit.tc])
        except (RuntimeError, subprocess.TimeoutExpired) as err:
            unit.checks["build"] = str(err)
        return unit

    failed, notes, known = 0, [], corpus.xfails()
    with concurrent.futures.ThreadPoolExecutor(args.j) as pool:
        done = list(pool.map(build, units))
    for prog in progs:
        mine = [u for u in done if u.prog is prog]
        runs = {(u.tc.name, v): r for u in mine for v, r in u.runs.items()}
        checks = {(u.tc.name, v): r for u in mine for v, r in u.checks.items()}
        path = corpus.expect_path(prog, args.scale_of(prog))
        want = (prog.get("exit", 0), path.read_text() if path.exists() else None)
        xfail = {k for k in checks if f"{prog['name']}:{k[1]}" in known}
        blessing_refused = False
        if args.bless:
            if can_bless(mine, runs, checks, xfail, want[0]):
                path.write_text(next(iter(runs.values()))[1])
                want = (want[0], path.read_text())
            else:
                print(f"BLESS REFUSED {prog['name']}: build failed, variants disagree, or exit status is not {want[0]}")
                blessing_refused = True
        notes += [f"XFAIL {prog['name']}:{v} [{tc}] {known[prog['name'] + ':' + v]}" if checks[tc, v] else f"XPASS {prog['name']}:{v} [{tc}] expected failure did not occur" for tc, v in sorted(xfail)]
        bad = [f"{tc}:{v}" for (tc, v), r in runs.items() if r != want] + [f"{tc}:{v} {r}" for (tc, v), r in checks.items() if r and (tc, v) not in xfail]
        if blessing_refused:
            bad.append("blessing refused")
        failed += bool(bad)
        print(f"{'FAIL' if bad else 'PASS'} {prog['name']:<13} {len(runs)} runs, {len(checks)} checks" + (f"  <- {'; '.join(bad)}" if bad else ""))
        if bad and want[1] is None:
            print(f"     no expected output at {path}; run with --bless once the variants agree")
    for line in notes + sorted({f"SKIP {u.tc.name}: {s}" for u in done for s in u.skipped}):
        print(line)
    print(f"{len(progs) - failed}/{len(progs)} programs passed; toolchains: " + ", ".join(f"{tc.name} = {tc.version()}" for tc in tcs))
    if failed:
        print(f"work directory kept: {work}")
    else:
        shutil.rmtree(work)
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()

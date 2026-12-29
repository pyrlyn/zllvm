#!/usr/bin/env python3
"""Paired benchmark harness for ZLLVM toolchains.

  tools/zbench.py run --tc base=<bindir> [--tc cand=<bindir> [--tc control=<bindir>]] [--suite startup,micro,kernels,tu]
                      [--only PROGRAM] [--case REGEX] [--rounds 10] [--label NAME]
  tools/zbench.py report bench/results/<run>/raw.json

Protocol. Every sample is a fresh process (or a fixed sequence of fresh
processes) with its outputs deleted first; nothing is cached between samples
(no compiler daemon, module cache, precompiled header or compiler cache).
Within a round each case runs once per toolchain, back to back, and the order
of the toolchains rotates between rounds, so drift hits all sides. Every
toolchain after the first is compared with the first. Round 0
is a warm-up and is excluded from statistics: it absorbs first-touch page-ins,
so the reported numbers are "process-cold, page-cache-warm". Disk-cold numbers
need a purge of the page cache and are not produced here.

Per sample: wall time, user+system CPU time, instructions retired, cycles and
peak memory footprint of the measured processes. Instructions retired is the
most stable of these on a busy machine. Inputs to backend-only cases are
bitcode files produced once by the first toolchain, so every toolchain's llc
sees identical IR. Programs that run are checked against corpus/expect.
"""
import argparse
import ctypes
import datetime
import functools
import json
import os
import pathlib
import random
import re
import shlex
import shutil
import statistics
import subprocess
import sys
import tempfile
import time

import corpus

RUSAGE_INFO_V4 = 4
# struct rusage_info_v4 (<sys/resource.h>): 16-byte uuid, then 64-bit fields; indices of the ones used.
RI_FIELDS, RI_PEAK_FOOTPRINT, RI_INSTRUCTIONS, RI_CYCLES = 35, 28, 29, 30
METRICS = ("wall", "cpu", "instr", "peak")
COMPARED = {"wall": "wall", "instr": "instructions", "peak": "peak memory"}   # metrics of the paired comparison
LLVM_TUS = ["llvm/lib/Support/APInt.cpp", "llvm/lib/Support/CommandLine.cpp", "llvm/lib/IR/Verifier.cpp",
            "llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp"]
LINK_PROGRAMS = ("link", "cxx", "containers")


def sh(cmd, **kw):
    executable = str(cmd[0])
    if executable not in {"xcrun", "sysctl", "sw_vers", "xcodebuild", "git"}:
        cmd = corpus.compiler_argv(cmd)
    return subprocess.run(cmd, check=True, capture_output=True, text=True, **kw).stdout.strip()


@functools.cache
def libproc():
    """macOS only; loaded on first use, so that the rest of this file can be tested anywhere."""
    return ctypes.CDLL("/usr/lib/libproc.dylib", use_errno=True)


def measure(argv, out):
    """Run one process to completion; returns its resource usage and exit status."""
    actions = [(os.POSIX_SPAWN_OPEN, fd, f"{out}.{fd}", os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o644) for fd in (1, 2)]
    info = (ctypes.c_uint64 * (2 + RI_FIELDS))()
    rusage = libproc().proc_pid_rusage
    start = time.perf_counter_ns()
    pid = os.posix_spawn(argv[0], argv, os.environ, file_actions=actions)
    os.waitid(os.P_PID, pid, os.WEXITED | os.WNOWAIT)   # exited but not reaped: usage is still readable
    wall = time.perf_counter_ns() - start
    try:
        if rusage(pid, RUSAGE_INFO_V4, ctypes.byref(info)) != 0:
            raise OSError(ctypes.get_errno(), "proc_pid_rusage failed")
    finally:
        _, status, usage = os.wait4(pid, 0)
    return {"wall": wall / 1e6, "cpu": (usage.ru_utime + usage.ru_stime) * 1e3, "instr": info[2 + RI_INSTRUCTIONS] / 1e6,
            "cycles": info[2 + RI_CYCLES] / 1e6, "peak": info[2 + RI_PEAK_FOOTPRINT] / 2**20, "rc": os.waitstatus_to_exitcode(status)}


class Case:
    """cmds[toolchain] is a list of argv run in sequence; outputs[toolchain] are deleted before each sample."""

    def __init__(self, name, expect=None):
        self.name, self.expect, self.cmds, self.outputs = name, expect, {}, {}

    def add(self, tc, cmds, outputs=()):
        self.cmds[tc.name], self.outputs[tc.name] = [list(map(str, c)) for c in cmds], list(outputs)

    def sample(self, tc_name, scratch):
        for path in self.outputs[tc_name]:
            pathlib.Path(path).unlink(missing_ok=True)
        total = {"wall": 0.0, "cpu": 0.0, "instr": 0.0, "cycles": 0.0, "peak": 0.0}
        for argv in self.cmds[tc_name]:
            got = measure(argv, scratch)
            last = argv is self.cmds[tc_name][-1]
            want_rc = self.expect[0] if self.expect and last else 0
            if got["rc"] != want_rc:
                raise SystemExit(f"error: {self.name} [{tc_name}]: exit {got['rc']}, expected {want_rc}: {shlex.join(argv)}\n"
                                 + pathlib.Path(f"{scratch}.2").read_text()[-2000:])
            if self.expect and last and pathlib.Path(f"{scratch}.1").read_text() != self.expect[1]:
                raise SystemExit(f"error: {self.name} [{tc_name}]: output differs from the blessed expectation")
            for key in ("wall", "cpu", "instr", "cycles"):
                total[key] += got[key]
            total["peak"] = max(total["peak"], got["peak"])
        return total


LLC_FLAGS = ["-disable-verify", "-filetype=obj"]  # a release clang does not run the IR verifier either
PHASES = {"phase-syntax": ["-fsyntax-only"],                                                  # parse and semantic analysis
          "phase-irgen": ["-Xclang", "-emit-llvm-only", "-Xclang", "-disable-llvm-passes"],     # + IR generation
          "phase-iropt": ["-Xclang", "-emit-llvm-only"]}                                        # + IR passes; no code generation


def add_phases(cases, tc, name, compiles):
    """Truncated pipelines of the same compile commands; differences between them isolate one phase each."""
    for phase, extra in PHASES.items():
        case = cases.setdefault(f"{phase}/{name}", Case(f"{phase}/{name}"))
        case.add(tc, [list(cmd) + extra for cmd in compiles])


def linker_argv(tc, prog, objs, exe, lld=False):
    """The linker command the driver would run, so link samples measure the linker process itself."""
    proc = subprocess.run(corpus.link_cmd(tc, prog, objs, exe, lld) + ["-###"], check=True, capture_output=True, text=True, cwd=corpus.CORPUS)
    argv = shlex.split(proc.stderr.strip().splitlines()[-1])
    return validate_linker_argv(argv, tc, exe, lld)


def validate_linker_argv(argv, tc, exe, lld):
    # The driver's -### diagnostic is data, not permission to execute an arbitrary
    # program. Accept only the expected linker and output of this invocation.
    if not argv:
        raise ValueError("missing linker command")
    executable = pathlib.Path(argv[0])
    if not executable.is_absolute() or not os.access(executable, os.X_OK):
        raise ValueError("linker must be an executable absolute path")
    if lld:
        linker = tc.tool("ld64.lld")
        expected = {pathlib.Path(linker).resolve()} if linker else set()
    else:
        expected = {pathlib.Path("/usr/bin/ld").resolve(), pathlib.Path(sh(["xcrun", "--find", "ld"])).resolve()}
    if executable.resolve() not in expected:
        raise ValueError("unexpected linker in clang -### output")
    if argv.count("-o") != 1 or argv.index("-o") + 1 >= len(argv) or argv[argv.index("-o") + 1] != str(exe):
        raise ValueError("unexpected output in clang -### linker command")
    return argv


def text_size(path):
    return sum(int(m) for m in re.findall(r"Section (?:\(__TEXT, )?__text\)?: (\d+)", sh(["xcrun", "size", "-m", str(path)])))


def expectation(prog, scale):
    path = corpus.expect_path(prog, scale)
    if not path.exists():
        raise SystemExit(f"error: {path} is missing; bless it with tools/smoke.py first")
    return prog.get("exit", 0), path.read_text()


def startup_cases(tcs, work):
    empty_c = work / "empty.c"
    empty_c.write_text("")
    empty_bc = work / "empty.bc"
    sh([tcs[0].clang, "-O0", "-emit-llvm", "-c", str(empty_c), "-o", str(empty_bc)])
    cases = {n: Case(f"startup/{n}") for n in ("clang--version", "clang-cc1--version", "clang-empty-O0", "llc--version", "llc-empty-O0", "lld--version")}
    for tc in tcs:
        obj = work / tc.name / "empty.o"
        obj.parent.mkdir(parents=True, exist_ok=True)
        cases["clang--version"].add(tc, [[tc.clang, "--version"]])
        cases["clang-cc1--version"].add(tc, [[tc.clang, "-cc1", "-version"]])
        cases["clang-empty-O0"].add(tc, [[tc.clang, "-O0", "-c", empty_c, "-o", obj]], [obj])
        if tc.tool("llc"):
            cases["llc--version"].add(tc, [[tc.tool("llc"), "--version"]])
            cases["llc-empty-O0"].add(tc, [[tc.tool("llc"), "-O0", *LLC_FLAGS, empty_bc, "-o", obj]], [obj])
        if tc.tool("ld64.lld"):
            cases["lld--version"].add(tc, [[tc.tool("ld64.lld"), "--version"]])
    return list(cases.values())


def program_cases(tcs, progs, work, sizes, run_kernels, phases):
    cases, phase_cases = [], {}
    for prog in progs:
        for config, flags in corpus.CONFIGS.items():
            group = {k: Case(f"{k}/{prog['name']}/{config}") for k in ("compile", "backend", "link-ld", "link-lld")}
            e2e = Case(f"e2e-first-run/{prog['name']}/{config}", expectation(prog, 1))
            run = Case(f"run/{prog['name']}/{config}", expectation(prog, prog["bench"])) if run_kernels and prog["kind"] == "kernel" else None
            for tc in tcs:
                d = work / tc.name / prog["name"] / config
                d.mkdir(parents=True)
                n = range(len(prog["src"]))
                objs, tmp_objs, exe, tmp_exe = [d / f"{i}.o" for i in n], [d / f"t{i}.o" for i in n], d / "exe", d / "texe"
                compiles = [corpus.compile_cmd(tc, prog, src, flags, obj) for src, obj in zip(prog["src"], tmp_objs)]
                for src, obj in zip(prog["src"], objs):
                    sh(corpus.compile_cmd(tc, prog, src, flags, obj), cwd=corpus.CORPUS)
                sh(corpus.link_cmd(tc, prog, objs, exe), cwd=corpus.CORPUS)
                sizes.setdefault(f"{prog['name']}/{config}", {})[tc.name] = sum(map(text_size, objs))
                group["compile"].add(tc, compiles, tmp_objs)
                if phases:
                    add_phases(phase_cases, tc, f"{prog['name']}/{config}", compiles)
                if any(t.tool("llc") for t in tcs):
                    bcs = [work / tcs[0].name / prog["name"] / config / f"{i}.bc" for i in n]
                    if tc is tcs[0]:
                        for src, bc in zip(prog["src"], bcs):
                            sh(corpus.compile_cmd(tc, prog, src, flags, bc, emit_llvm=True), cwd=corpus.CORPUS)
                if tc.tool("llc"):
                    level = "-O0" if config == "O0g" else "-O2"
                    group["backend"].add(tc, [[tc.tool("llc"), level, *LLC_FLAGS, bc, "-o", obj] for bc, obj in zip(bcs, tmp_objs)], tmp_objs)
                link = linker_argv(tc, prog, objs, tmp_exe)
                if prog["name"] in LINK_PROGRAMS:
                    group["link-ld"].add(tc, [link], [tmp_exe])
                    if tc.tool("ld64.lld"):
                        group["link-lld"].add(tc, [linker_argv(tc, prog, objs, tmp_exe, lld=True)], [tmp_exe])
                if config == "O0g":   # the debug loop: compile, link, first run of the fresh binary
                    fresh = dict(zip(map(str, objs), map(str, tmp_objs)))   # link the objects this sample just compiled
                    e2e.add(tc, compiles + [[fresh.get(arg, arg) for arg in link], [tmp_exe, "1"]], tmp_objs + [tmp_exe])
                if run:
                    run.add(tc, [[exe, prog["bench"]]])
            cases += [c for c in (*group.values(), e2e, run) if c and c.cmds]
    return cases + list(phase_cases.values())


def tu_cases(tcs, work, phases):
    """Large C++ files from the pinned LLVM tree, with the flags LLVM's own build uses."""
    database = corpus.llvm_database()
    cases, phase_cases = [], {}
    for rel in LLVM_TUS:
        source = str((corpus.llvm_src() / rel).resolve())
        build_dir = str(corpus.baseline_build().resolve())
        entries = [e for e in database if str(pathlib.Path(e["file"]).resolve()) == source and str(pathlib.Path(e["directory"]).resolve()) == build_dir]
        if len(entries) != 1:
            raise ValueError(f"expected one pinned compile command for {rel}")
        entry = entries[0]
        base = corpus.llvm_tu_flags(entry)
        name = pathlib.Path(rel).stem
        for config, flags in corpus.CONFIGS.items():
            compile_case, backend_case = Case(f"tu-compile/{name}/{config}"), Case(f"tu-backend/{name}/{config}")
            bc = work / f"{name}.{config}.bc"
            sh([tcs[0].clang + "++", *base, *flags, *tcs[0].prefix_map(), "-emit-llvm", "-c", source, "-o", str(bc)], cwd=build_dir)
            for tc in tcs:
                obj = work / tc.name / f"{name}.{config}.o"
                obj.parent.mkdir(parents=True, exist_ok=True)
                compile_case.add(tc, [[tc.clang + "++", *base, *flags, *tc.prefix_map(), "-c", source, "-o", obj]], [obj])
                if phases:
                    add_phases(phase_cases, tc, f"{name}/{config}", compile_case.cmds[tc.name])
                if tc.tool("llc"):
                    backend_case.add(tc, [[tc.tool("llc"), "-O0" if config == "O0g" else "-O2", *LLC_FLAGS, bc, "-o", obj]], [obj])
            cases += [c for c in (compile_case, backend_case) if c.cmds]
    return cases + list(phase_cases.values())


def environment(tcs, args):
    load = os.getloadavg()
    return {
        "started": datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds"),
        "host": {"model": sh(["sysctl", "-n", "hw.model"]), "cpu": sh(["sysctl", "-n", "machdep.cpu.brand_string"]),
                 "cores": os.cpu_count(), "memory_gib": int(sh(["sysctl", "-n", "hw.memsize"])) // 2**30,
                 "os": sh(["sw_vers", "-productVersion"]) + " " + sh(["sw_vers", "-buildVersion"]),
                 "xcode": sh(["xcodebuild", "-version"]).replace("\n", ", "), "sdk": corpus.sdk(), "linker": subprocess.run(["ld", "-v"], capture_output=True, text=True).stderr.splitlines()[0]},
        "repo": {"commit": sh(["git", "-C", str(corpus.ROOT), "rev-parse", "HEAD"]),
                 "dirty": bool(sh(["git", "-C", str(corpus.ROOT), "status", "--porcelain"]))},
        "llvm_pin": corpus.pin(),
        "toolchains": {tc.name: {"bin": str(tc.bin).replace(str(pathlib.Path.home()), "~"), "version": tc.version(),
                                 "sha256": {t: corpus.sha256(tc.tool(t)) for t in ("clang", "llc", "ld64.lld") if tc.tool(t)}} for tc in tcs},
        "protocol": {"rounds": args.rounds, "warmup_rounds": 1, "suites": args.suite, "condition": "process-cold, page-cache-warm",
                     "only": args.only, "case": args.case.pattern if args.case else None},
        "load_start": load,
    }


def run(args):
    tcs = corpus.toolchains(args.tc)
    suites = args.suite.split(",")
    work = pathlib.Path(tempfile.mkdtemp(prefix="zllvm-bench-"))
    try:
        run_in_work(args, tcs, suites, work)
    finally:
        if args.keep_work:
            print(f"work directory kept (bitcode inputs, objects, executables): {work}")
        else:
            shutil.rmtree(work)


def run_in_work(args, tcs, suites, work):
    os.chdir(corpus.CORPUS)   # corpus compile commands use paths relative to the corpus root
    meta, sizes, cases = environment(tcs, args), {}, []
    if "startup" in suites:
        cases += startup_cases(tcs, work)
    if "micro" in suites or "kernels" in suites:
        progs = corpus.programs(kind=None if "micro" in suites else "kernel", only=args.only)
        cases += program_cases(tcs, progs, work, sizes, "kernels" in suites, "phases" in suites)
    if "tu" in suites:
        cases += tu_cases(tcs, work, "phases" in suites)
    if args.case:
        cases = [case for case in cases if args.case.search(case.name)]
        if not cases:
            raise SystemExit(f"error: no case matches {args.case.pattern!r}")
    samples = {case.name: {tc: [] for tc in case.cmds} for case in cases}
    loads = []
    for rnd in range(args.rounds + 1):
        loads.append(os.getloadavg()[0])
        for index, case in enumerate(cases):
            order = [tc.name for tc in tcs if tc.name in case.cmds]
            first = (rnd + index) % len(order)
            for tc_name in order[first:] + order[:first]:
                got = case.sample(tc_name, str(work / "sample"))
                if rnd:   # round 0 is the warm-up
                    samples[case.name][tc_name].append(got)
        print(f"round {rnd}/{args.rounds} done, load {os.getloadavg()[0]:.1f}", file=sys.stderr)
    meta.update(load_end=os.getloadavg(), load_per_round=loads, finished=datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds"))
    out = result_directory(meta["started"], args.label)
    out.mkdir(parents=True)
    columns = {name: {tc: {m: [round(s[m], 4) for s in rows] for m in (*METRICS, "cycles")} for tc, rows in per.items()} for name, per in samples.items()}
    (out / "raw.json").write_text(json.dumps({"meta": meta, "text_bytes": sizes, "samples": columns}, indent=1))
    (out / "report.md").write_text(render(json.loads((out / "raw.json").read_text())))
    print(out / "report.md")


def pct(values, q):
    values = sorted(values)
    pos = (len(values) - 1) * q
    lo = int(pos)
    return values[lo] + (values[min(lo + 1, len(values) - 1)] - values[lo]) * (pos - lo)


def paired_delta(base, cand):
    """Median relative difference of paired samples with a seeded bootstrap 95% interval, in percent."""
    rel = [(c - b) / b * 100 for b, c in zip(base, cand) if b]
    if not rel:
        return None
    rng = random.Random(0)
    meds = sorted(statistics.median(rng.choices(rel, k=len(rel))) for _ in range(2000))
    lo, hi = meds[49], meds[1949]
    return statistics.median(rel), lo, hi, "faster" if hi < 0 else "slower" if lo > 0 else "noise"


def render(data):
    meta, lines = data["meta"], []
    cores, peak_load = meta["host"]["cores"], max([meta["load_start"][0], meta["load_end"][0], *meta["load_per_round"]])
    contended = peak_load > cores / 4
    names = list(meta["toolchains"])
    deltas = {(case, cand, metric): paired_delta(per[names[0]][metric], per[cand][metric]) for case, per in data["samples"].items()
              for cand in names[1:] if names[0] in per and cand in per for metric in COMPARED}
    lines += [f"# Benchmark run {meta['started']}", "",
              f"- Host: {meta['host']['model']}, {meta['host']['cpu']}, {cores} cores, {meta['host']['memory_gib']} GiB, macOS {meta['host']['os']}",
              f"- Xcode: {meta['host']['xcode']}; SDK: `{meta['host']['sdk']}`; system linker: {meta['host']['linker']}",
              f"- Repository commit: `{meta['repo']['commit']}`" + (" (with uncommitted changes)" if meta["repo"]["dirty"] else ""),
              f"- LLVM pin: {meta['llvm_pin']['LLVM_TAG']} `{meta['llvm_pin']['LLVM_SHA']}`"]
    lines += [f"- Toolchain `{n}`: {t['version']} at `{t['bin']}`; {tool} sha256 `{digest[:16]}`"
              for n, t in meta["toolchains"].items() for tool, digest in list(t["sha256"].items())[:1]]
    chosen = "".join(f"; {what}: `{value if isinstance(value, str) else ', '.join(value)}`"
                     for what, value in (("programs", meta["protocol"].get("only")), ("cases matching", meta["protocol"].get("case"))) if value)
    lines += [f"- Protocol: {meta['protocol']['rounds']} measured rounds after 1 warm-up round; {meta['protocol']['condition']}; suites: {meta['protocol']['suites']}{chosen}",
              f"- 1-minute load average: {meta['load_start'][0]:.1f} at start, {meta['load_end'][0]:.1f} at end, peak {peak_load:.1f}", ""]
    if contended:
        lines += [f"> **Contended run.** Load exceeded {cores / 4:.0f} on {cores} cores, so wall-clock and CPU-time figures are inflated and",
                  "> are not a clean baseline. Instructions retired and peak memory are still comparable between runs.", ""]
    lines += ["Units: wall and CPU in milliseconds, instructions in millions, peak memory footprint in MiB. `noise` is the median",
              "absolute deviation of wall time as a percentage of its median.", ""]
    if deltas:
        lines += [f"## Verdicts against `{names[0]}`", "",
                  "Cases by verdict of the paired comparison. A control (`toolchain/control.sh`) is the baseline's code under another",
                  "code signature: what a control shows too is not an effect of a change.", "",
                  "| toolchain | metric | cases | faster | noise | slower |", "|---|---|--:|--:|--:|--:|"]
        for cand in names[1:]:
            for metric, title in COMPARED.items():
                got = [d[3] for (_, tc, m), d in deltas.items() if tc == cand and m == metric and d]
                lines.append(f"| {cand} | {title} | {len(got)} | {got.count('faster')} | {got.count('noise')} | {got.count('slower')} |")
        lines.append("")
    groups = {}
    for case in data["samples"]:
        groups.setdefault(case.split("/")[0], []).append(case)
    for group, members in groups.items():
        lines += [f"## {group}", ""]
        for tc in names:
            rows = [(c, data["samples"][c][tc]) for c in members if tc in data["samples"][c]]
            if not rows:
                continue
            lines += [f"Toolchain `{tc}`:", "", "| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |", "|---|--:|--:|--:|--:|--:|--:|--:|--:|"]
            for case, s in rows:
                med = statistics.median(s["wall"])
                mad = statistics.median(abs(x - med) for x in s["wall"]) / med * 100
                lines.append(f"| {case.split('/', 1)[1]} | {len(s['wall'])} | {med:.2f} | {pct(s['wall'], 0.95):.2f} | {min(s['wall']):.2f} | {mad:.1f}% | "
                             f"{statistics.median(s['cpu']):.2f} | {statistics.median(s['instr']):.2f} | {statistics.median(s['peak']):.1f} |")
            lines.append("")
        for cand in names[1:]:
            rows = [c for c in members if (c, cand, "wall") in deltas]
            if rows:
                lines += [f"Paired `{cand}` against `{names[0]}` (median of per-round differences, bootstrap 95% interval):", "",
                          "| case | " + " | ".join(COMPARED.values()) + " |", "|---|---|---|---|"]
                for case in rows:
                    cells = [f"{d[0]:+.2f}% [{d[1]:+.2f}, {d[2]:+.2f}] {d[3]}" if d else "n/a" for d in (deltas[case, cand, metric] for metric in COMPARED)]
                    lines.append(f"| {case.split('/', 1)[1]} | " + " | ".join(cells) + " |")
                lines.append("")
    for tc in names:
        rows = []
        for case in groups.get("compile", []) + groups.get("tu-compile", []):
            key = case.split("/", 1)[1]
            steps = [data["samples"].get(f"{phase}/{key}", {}).get(tc) for phase in PHASES] + [data["samples"][case].get(tc)]
            if all(steps):
                syntax, irgen, iropt, full = (statistics.median(s["instr"]) for s in steps)
                parts = (syntax, irgen - syntax, iropt - irgen, full - iropt)
                rows.append(f"| {key} | {full:.0f} | " + " | ".join(f"{part:.0f} ({part / full * 100:.0f}%)" for part in parts) + " |")
        if rows:
            lines += [f"## Phase breakdown, toolchain `{tc}`", "",
                      "Instructions retired (millions, p50) by differences between truncated pipelines of the same command.",
                      "Process startup is part of the first column; compare it with `startup/clang-empty-O0`.", "",
                      "| case | total | startup + parse + sema | IR generation | IR passes | code generation + object |", "|---|--:|--:|--:|--:|--:|", *rows, ""]
    if data["text_bytes"]:
        lines += ["## Code size", "", "Bytes of `__text` summed over the program's object files.", "", "| program/config | " + " | ".join(names) + " |", "|---|" + "--:|" * len(names)]
        lines += [f"| {key} | " + " | ".join(str(per.get(n, "n/a")) for n in names) + " |" for key, per in data["text_bytes"].items()]
        lines.append("")
    return "\n".join(lines)


def pattern(text):
    try:
        return re.compile(text)
    except re.error as err:
        raise argparse.ArgumentTypeError(f"not a regular expression: {err}") from None


def result_directory(started, run_label):
    # Use only a validated leaf, never a report path supplied by a caller.
    stamp = datetime.datetime.fromisoformat(started).strftime("%Y%m%dT%H%M%S")
    root = corpus.ROOT.resolve()
    results = (root / "bench/results").resolve()
    if results != root / "bench/results":
        raise ValueError("benchmark results directory must not be a symlink")
    return results / f"{stamp}-{label(run_label)}"


def read_report(path):
    # Reports are generated under bench/results; do not open arbitrary local paths.
    root = (corpus.ROOT.resolve() / "bench/results")
    candidate = path.resolve(strict=True)
    if root.resolve() != root or not candidate.is_relative_to(root) or candidate.name != "raw.json":
        raise ValueError("report must be a raw.json inside bench/results")
    if candidate.stat().st_size > 128 * 1024 * 1024:
        raise ValueError("report exceeds size limit")
    return json.loads(candidate.read_text())


def label(text):
    """A run label becomes part of a directory name under bench/results."""
    if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9._-]{0,63}", text):
        raise argparse.ArgumentTypeError("use letters, digits, '.', '_' and '-' only")
    return text


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="command", required=True)
    r = sub.add_parser("run")
    r.add_argument("--tc", action="append", required=True, metavar="NAME=BINDIR", help="toolchain; the first is the baseline, the others are compared with it")
    r.add_argument("--suite", default="startup,micro,kernels", help="comma list of: startup, micro, kernels, tu; add phases for per-phase cases")
    r.add_argument("--rounds", type=int, default=10)
    r.add_argument("--only", action="append", help="corpus program name; repeatable")
    r.add_argument("--case", type=pattern, metavar="REGEX", help="only the cases whose name matches, e.g. '^backend/blake3/O0g$'")
    r.add_argument("--label", default="baseline", type=label)
    r.add_argument("--keep-work", action="store_true", help="keep the work directory, e.g. to profile llc on the bitcode inputs")
    p = sub.add_parser("report")
    p.add_argument("raw", type=pathlib.Path)
    args = ap.parse_args()
    if args.command == "run":
        if not 1 <= args.rounds <= 10000:
            ap.error("rounds must be between 1 and 10000")
        run(args)
    else:
        print(render(read_report(args.raw)))


if __name__ == "__main__":
    main()

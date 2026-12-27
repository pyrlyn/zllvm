#!/usr/bin/env python3
"""Check that toolchains produce byte-identical object files.

  tools/objdiff.py --tc base=BINDIR --tc cand=BINDIR [--llvm 'llvm/lib/Support/*.cpp' ...] [--config O0g ...] [-j N]

The gate for changes that must only make the compiler faster. Compiles every corpus source at each
configuration and, for each --llvm glob (relative to the pinned LLVM tree), the matching files with the flags of
LLVM's own build. Objects of every toolchain are compared with those of the first; any difference is listed and
the exit status is 1.
"""
import argparse
import concurrent.futures
import fnmatch
import pathlib
import subprocess
import sys
import tempfile

import corpus


def jobs(tcs, globs, configs, tmp):
    """(label, cwd, {toolchain: (argv, object path)}) for every compile."""
    out = []
    for prog in corpus.programs():
        for config, flags in configs.items():
            for src in prog["src"]:
                label = f"{prog['name']}/{config}/{pathlib.Path(src).name}"
                per_tc = {}
                for tc in tcs:
                    obj = tmp / f"{len(out)}.{tc.name}.o"
                    per_tc[tc.name] = (corpus.compile_cmd(tc, prog, src, flags, obj), obj)
                out.append((label, corpus.CORPUS, per_tc))
    if globs:
        prefix = str(corpus.llvm_src()) + "/"
        matched = set()
        for entry in corpus.llvm_database():
            rel = entry["file"].removeprefix(prefix)
            hits = {g for g in globs if fnmatch.fnmatch(rel, g)} if rel != entry["file"] else set()
            if not hits:
                continue
            matched.update(hits)
            base = corpus.llvm_tu_flags(entry)
            driver = "++" if entry["file"].endswith((".cpp", ".cc")) else ""
            for config, flags in configs.items():
                per_tc = {}
                for tc in tcs:
                    obj = tmp / f"{len(out)}.{tc.name}.o"
                    per_tc[tc.name] = ([tc.clang + driver, *base, *flags, *tc.prefix_map(), "-c", entry["file"], "-o", str(obj)], obj)
                out.append((f"{rel}/{config}", entry["directory"], per_tc))
        if set(globs) - matched:
            raise SystemExit(f"error: no LLVM translation unit matched {sorted(set(globs) - matched)}")
    return out


def run(job):
    label, cwd, per_tc = job
    digests = {}
    for name, (argv, obj) in per_tc.items():
        proc = subprocess.run(argv, cwd=cwd, capture_output=True, text=True)
        if proc.returncode:
            return label, f"{name}: compile failed: {proc.stderr.strip().splitlines()[-1] if proc.stderr.strip() else proc.returncode}"
        digests[name] = corpus.sha256(obj)
        obj.unlink()
    first = next(iter(digests))
    differ = [name for name, digest in digests.items() if digest != digests[first]]
    return label, f"differs from {first}: {', '.join(differ)}" if differ else None


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--tc", action="append", required=True, metavar="NAME=BINDIR", help="give at least two; the first is the reference")
    ap.add_argument("--llvm", action="append", default=[], metavar="GLOB", help="files of the pinned LLVM tree, e.g. 'llvm/lib/Support/*.cpp'")
    ap.add_argument("--config", action="append", choices=list(corpus.CONFIGS), help="only these configurations (default: all)")
    ap.add_argument("-j", type=int, default=6)
    args = ap.parse_args()
    tcs = corpus.toolchains(args.tc)
    if len(tcs) < 2:
        ap.error("need at least two --tc")
    if not 1 <= args.j <= 256:
        ap.error("jobs must be between 1 and 256")
    with tempfile.TemporaryDirectory(prefix="zllvm-objdiff-") as tmp:
        configs = {name: flags for name, flags in corpus.CONFIGS.items() if not args.config or name in args.config}
        work = jobs(tcs, args.llvm, configs, pathlib.Path(tmp))
        with concurrent.futures.ThreadPoolExecutor(args.j) as pool:
            results = list(pool.map(run, work))
    bad = [(label, why) for label, why in results if why]
    for label, why in bad:
        print(f"DIFF {label}: {why}")
    print(f"{len(results) - len(bad)}/{len(results)} objects identical across {', '.join(tc.name for tc in tcs)}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""Cost of the first execution of a freshly linked binary, against later executions.

  tools/firstexec.py [--tc NAME=BINDIR] [--rounds N]

Every round compiles and links a tiny C program to a new file and runs it three times. Rows cover the system
linker and ld64.lld, with identical and with different binary content per round, because a host may cache
launch checks by content. Times are wall-clock milliseconds; the first round is discarded as warm-up.
"""
import argparse
import pathlib
import statistics
import subprocess
import tempfile
import time

import corpus


def timed(cmd, cwd):
    start = time.perf_counter()
    subprocess.run(cmd, cwd=cwd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    return (time.perf_counter() - start) * 1e3


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--tc", default=f"base={corpus.baseline_build() / 'bin'}", metavar="NAME=BINDIR")
    ap.add_argument("--rounds", type=int, default=9)
    args = ap.parse_args()
    if not 2 <= args.rounds <= 10000:
        ap.error("rounds must be between 2 and 10000")
    tc = corpus.Toolchain(args.tc)
    linkers = [("ld", [])] + ([("ld64.lld", ["-fuse-ld=lld"])] if tc.tool("ld64.lld") else [])
    print(f"{tc.version()}; {args.rounds - 1} measured rounds per row; wall ms, median (first-run samples in brackets)\n")
    print("| linker | content | compile | link via driver | run 1 | run 2 | run 3 |\n|---|---|--:|--:|--:|--:|--:|")
    with tempfile.TemporaryDirectory(prefix="zllvm-firstexec-") as tmp:
        for linker, link_flags in linkers:
            for content in ("identical", "different"):
                rows = []
                for i in range(args.rounds):
                    value = i if content == "different" else 7
                    pathlib.Path(tmp, "p.c").write_text(f'#include <stdio.h>\nint main(void) {{ printf("%d\\n", {value}); return 0; }}\n')
                    exe = f"p_{linker}_{content}_{i}"
                    compile_ms = timed([tc.clang, "-O0", "-g", "-isysroot", corpus.sdk(), "-c", "p.c", "-o", "p.o"], tmp)
                    link_ms = timed([tc.clang, "p.o", "-isysroot", corpus.sdk(), "-o", exe, *link_flags], tmp)
                    rows.append([compile_ms, link_ms] + [timed([f"./{exe}"], tmp) for _ in range(3)])
                rows = rows[1:]
                med = [statistics.median(col) for col in zip(*rows)]
                first = " ".join(f"{r[2]:.0f}" for r in rows)
                print(f"| {linker} | {content} | {med[0]:.1f} | {med[1]:.1f} | {med[2]:.1f} [{first}] | {med[3]:.1f} | {med[4]:.1f} |")


if __name__ == "__main__":
    main()

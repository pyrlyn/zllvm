#!/usr/bin/env python3
"""Compare the peak memory of two zllvm executables over several code signatures of each.

macOS places heap blocks by the executable's signature, so the same code can differ by 6% in peak memory from one signature
to the next, and repeated runs of one pair of files do not show it. A side is the mean over its signatures of the median run;
the interval resamples signatures.

    mise exec -- python3 tools/peak.py <base> <candidate> <rounds> <input>:<debug|release> ...
"""
import os, random, shutil, statistics, subprocess, sys, tempfile

import zbench

SIGNATURES = 12


def main():
    base, candidate, rounds, *cases = sys.argv[1:]
    random.seed(0)
    print("| case | base, MiB | candidate, MiB | difference, 95% interval | spread of base |\n|---|--:|--:|--:|--:|")
    with tempfile.TemporaryDirectory() as scratch:
        files = {}
        for side, source in enumerate((base, candidate)):
            for number in range(SIGNATURES):
                path = files[side, number] = f"{scratch}/{side}-{number}"
                shutil.copy(source, path)
                subprocess.run(["codesign", "-f", "-s", "-", "-i", f"zllvm-{number}", path], check=True, capture_output=True)
        for case in cases:
            source, mode = case.rsplit(":", 1)
            samples = {key: [] for key in files}
            for count in range(int(rounds) + 1):  # the first round warms up
                for key in random.sample(list(files), len(files)):
                    got = zbench.measure([files[key], mode, source, f"{scratch}/out.o"], f"{scratch}/log")
                    if got["rc"] != 0:
                        raise SystemExit(f"error: {case}: exit {got['rc']}\n" + open(f"{scratch}/log.2").read())
                    os.unlink(f"{scratch}/out.o")
                    if count:
                        samples[key].append(got["peak"])
            old, new = ([statistics.median(samples[side, number]) for number in range(SIGNATURES)] for side in (0, 1))
            change = lambda a, b: (statistics.mean(b) / statistics.mean(a) - 1) * 100
            spread = sorted(change(random.choices(old, k=SIGNATURES), random.choices(new, k=SIGNATURES)) for _ in range(5000))
            print(f"| {os.path.basename(source)} {mode} | {statistics.mean(old):.2f} | {statistics.mean(new):.2f} "
                  f"| {change(old, new):+.2f}% [{spread[125]:+.2f}, {spread[4874]:+.2f}] | {(max(old) / min(old) - 1) * 100:.1f}% |", flush=True)


main()

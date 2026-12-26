#!/usr/bin/env python3
"""Sampling profile of a command, summarized as self and inclusive time per function.

  tools/profile.py [--iterations N] [--rate HZ] [--top K] [--match REGEX] [--keep FILE.json] -- command args...

Uses samply, which runs the command N times and samples on-CPU stacks. Short
commands need many iterations to collect enough samples. The part of process
startup that runs before the sampler attaches (early dyld work) is not seen.
Percentages are of sampled on-CPU time, summed over all iterations and threads.
--match keeps only functions whose name matches; `--match "runOn(Machine)?Function|runOnModule|doFinalization"`
ranks backend passes without the large per-pass timer overhead of `llc -time-passes`.
"""
import argparse
import bisect
import collections
import json
import pathlib
import re
import subprocess
import sys
import tempfile


def summarize(profile, syms, top, match=None):
    names = syms["string_table"]
    tables = {}
    for lib in syms["data"]:
        table = sorted((s["rva"], s["rva"] + s["size"], names[s["symbol"]]) for s in lib["symbol_table"])
        tables[lib["debug_name"]] = ([row[0] for row in table], table)
    self_time, inclusive, total = collections.Counter(), collections.Counter(), 0
    for thread in profile["threads"]:
        frames, funcs, resources, stacks = thread["frameTable"], thread["funcTable"], thread["resourceTable"], thread["stackTable"]
        label = {}
        for frame in range(frames["length"]):
            resource = funcs["resource"][frames["func"][frame]]
            lib = profile["libs"][resources["lib"][resource]]["debugName"] if resource >= 0 and resources["lib"][resource] is not None else "?"
            starts, table = tables.get(lib, ([], []))
            at = bisect.bisect_right(starts, frames["address"][frame]) - 1
            hit = at >= 0 and frames["address"][frame] < table[at][1]
            label[frame] = f"{lib}`{table[at][2]}" if hit else f"{lib}`?"
        for stack, weight in zip(thread["samples"]["stack"], thread["samples"]["weight"] or [1] * thread["samples"]["length"]):
            if stack is None:
                continue
            total += weight
            self_time[label[stacks["frame"][stack]]] += weight
            seen = set()
            while stack is not None:
                seen.add(label[stacks["frame"][stack]])
                stack = stacks["prefix"][stack]
            for name in seen:
                inclusive[name] += weight
    lines = [f"samples: {total} at {1000 / profile['meta']['interval']:.0f} Hz"]
    for title, counter in (("self", self_time), ("inclusive", inclusive)):
        rows = [(name, count) for name, count in counter.most_common() if not match or re.search(match, name)][:top]
        lines += ["", f"top {top} by {title} time:"] + [f"{count / total * 100:6.2f}%  {name[:150]}" for name, count in rows]
    return "\n".join(lines)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--iterations", type=int, default=1)
    ap.add_argument("--rate", type=int, default=4000)
    ap.add_argument("--top", type=int, default=40)
    ap.add_argument("--match", help="only list functions whose name matches this regular expression")
    ap.add_argument("--keep", type=pathlib.Path, help="keep the raw samply profile at this path")
    ap.add_argument("command", nargs="+")
    args = ap.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        out = args.keep or pathlib.Path(tmp) / "profile.json"
        subprocess.run(["samply", "record", "--save-only", "-o", str(out), "--rate", str(args.rate), "--iteration-count", str(args.iterations),
                        "--unstable-presymbolicate", "--", *args.command], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        print(summarize(json.loads(out.read_text()), json.loads(out.with_suffix(".syms.json").read_text()), args.top, args.match))


if __name__ == "__main__":
    sys.exit(main())

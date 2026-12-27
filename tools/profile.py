#!/usr/bin/env python3
"""Sampling profile of a supported LLVM tool, summarized as self and inclusive time per function.

  tools/profile.py [--iterations N] [--rate HZ] [--top K] [--match REGEX] [--keep FILE.json] -- command args...

Uses samply, which runs the supported compiler command N times and samples on-CPU stacks. Short
commands need many iterations to collect enough samples. The part of process
startup that runs before the sampler attaches (early dyld work) is not seen.
Percentages are of sampled on-CPU time, summed over all iterations and threads.
--match keeps only functions whose name matches; `--match "runOn(Machine)?Function|runOnModule|doFinalization"`
ranks backend passes without the large per-pass timer overhead of `llc -time-passes`.
"""
import argparse
import bisect
import collections
import os
import itertools
import json
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

import corpus


MAX_PROFILE_BYTES = 512 * 1024 * 1024
MAX_STACK_DEPTH = 4096


def read_json(path):
    with path.open("rb") as stream:
        size = os.fstat(stream.fileno()).st_size
        if size > MAX_PROFILE_BYTES:
            raise ValueError("profile JSON exceeds the size limit")
        raw = stream.read(size + 1)
    if len(raw) > size:
        raise ValueError("profile JSON changed while being read")
    return json.loads(raw)


def stack_labels(stacks, label, stack):
    """Reject invalid or cyclic stacks, and bound worst-case work per sample."""
    visited = set()
    for _ in range(MAX_STACK_DEPTH):
        if stack is None:
            return
        if type(stack) is not int or not 0 <= stack < len(stacks["frame"]) or stack >= len(stacks["prefix"]):
            raise ValueError("invalid profile stack index")
        if stack in visited:
            raise ValueError("cyclic profile stack")
        visited.add(stack)
        yield label[stacks["frame"][stack]]
        stack = stacks["prefix"][stack]
    if stack is not None:
        raise ValueError("profile stack exceeds maximum depth")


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
        for frame, func in enumerate(frames["func"]):
            resource = funcs["resource"][func]
            lib = profile["libs"][resources["lib"][resource]]["debugName"] if resource >= 0 and resources["lib"][resource] is not None else "?"
            starts, table = tables.get(lib, ([], []))
            at = bisect.bisect_right(starts, frames["address"][frame]) - 1
            hit = at >= 0 and frames["address"][frame] < table[at][1]
            label[frame] = f"{lib}`{table[at][2]}" if hit else f"{lib}`?"
        for stack, weight in zip(thread["samples"]["stack"], thread["samples"]["weight"] or itertools.repeat(1)):
            if stack is None:
                continue
            total += weight
            chain = tuple(stack_labels(stacks, label, stack))
            self_time[chain[0]] += weight
            for name in set(chain):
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
    if not 1 <= args.iterations <= 10000 or not 1 <= args.rate <= 100000 or not 1 <= args.top <= 10000:
        ap.error("iterations, rate and top must be positive and within their limits")
    executable = shutil.which(args.command[0])
    if executable is None:
        ap.error("profile command is not executable")
    try:
        command = corpus.compiler_argv([str(pathlib.Path(executable).absolute()), *args.command[1:]])
    except ValueError as err:
        ap.error(str(err))
    # The CLI is deliberately not a generic shell runner. After validating
    # option meanings, reject unusual control or shell metacharacters in every
    # token passed to samply, admitting ordinary Unicode filenames and spaces.
    if not all(re.fullmatch(r"[\w./+=,: -]+", token) for token in command):
        ap.error("unsupported characters in profiling command")
    with tempfile.TemporaryDirectory() as tmp:
        out = args.keep or pathlib.Path(tmp) / "profile.json"
        subprocess.run(["samply", "record", "--save-only", "-o", str(out), "--rate", str(args.rate), "--iteration-count", str(args.iterations),
                        "--unstable-presymbolicate", "--", *command], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        print(summarize(read_json(out), read_json(out.with_suffix(".syms.json")), args.top, args.match))


if __name__ == "__main__":
    sys.exit(main())

---
title: "D4: input and exit"
status: active
tags: [zllvm, zig, performance, debug, release, memory]
---

# D4: input and exit

Fourth item of the debug queue in [[zig-implementation-plan]], after [[D3-allocation-report]]. Method: [[measurement-protocol]].

| | |
|---|---|
| Target | peak memory and latency of a compile; page cache warm |
| Before | `9eb66f1`, `main` |
| After | `afd0609` |
| Design | rotated paired rounds of before, after and a control (before, signed again) |
| Result | debug: 1.7% fewer instructions and 5% less peak memory on 24 programs, 1.8% and 14% on four LLVM source files; release: 0.5% and 5%, 0.3% and 5%; no confirmed regression; objects identical |

## Cause

Programs of the Zig compiler needed 10 to 15% more memory in ZLLVM than in LLVM's tools, which small programs did not show.
Their bitcode is 3 to 5 MB, and ZLLVM held it more than once: it read the file, then copied it to add a terminator. LLVM's
tools map the file. The finished object was copied as well, while the module was still in memory. After that, freeing the
module took 1 to 2% of a compile, for a process that ends at once.

## Change

- Inputs of four pages or more are mapped (`mapInput`), as LLVM does. Smaller ones and pipes are read.
- Bitcode goes to LLVM as it is. Textual IR is still copied, because it needs the default layout and a terminator.
- `emitObjectForExit` returns LLVM's own buffer and frees nothing. The command-line tool uses it. `emitObject`, for
  programs that go on, frees everything as before.
- The tool ends with `_exit`, after the object is written and closed, so the exit handlers of LLVM do not run.

Two earlier versions were rejected because an empty module got worse. Mapping every input and opening it twice cost 0.9%
more instructions and 1.7% more memory; leaving the module in memory for the exit handlers cost 1% more memory in release.

## Numbers

Geometric mean of after / before, lower is better. In brackets: cases that improved / noise / worse.

| | Instructions | Peak memory |
|---|--:|--:|
| 24 programs, debug | 0.983 (24/0/0) | 0.946 (21/3/0) |
| 24 programs, release | 0.995 (24/0/0) | 0.950 (22/2/0) |
| 4 LLVM source files, debug | 0.982 (3/1/0) | 0.857 (4/0/0) |
| 4 LLVM source files, release | 0.997 (3/1/0) | 0.948 (4/0/0) |
| empty module, debug | 0.984 (1/0/0) | 0.989 (0/1/0) |
| empty module, release | 0.989 (1/0/0) | 0.976 (1/0/0) |

One wall time came out worse, `zig_lang` in release by 2.0%. Fifteen more pairs did not confirm it: -1.4%, 95% interval
-7.5 to 0.3%.

Raw data: `bench/results/20261230T003326-d4-paired` and `20261230T002816-d4-tu`.


## Correctness

- Objects are the same as before and as LLVM's. The full comparison with LLVM's AArch64 and debug-info tests has 0 failures
  and the 5 known differences.
- A test compiles mapped, read and empty inputs in both modes with both functions. The mapped text fills its pages, so
  nothing readable follows it. A named pipe was tried by hand.

## Limitations

- If another program shortens the input while it is being compiled, the process ends with a bus error. LLVM's tools have
  the same limitation.
- The run was contended, so wall and CPU time are only an indication.

## Rollback

Revert the merge. Nothing depends on it.

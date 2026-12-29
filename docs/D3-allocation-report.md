---
title: "D3: allocation"
status: active
tags: [zllvm, zig, performance, debug, release]
---

# D3: allocation

Third item of the debug queue in [[zig-implementation-plan]], after [[D2-emit-report]]. Method: [[measurement-protocol]].

| | |
|---|---|
| Target | process-cold latency of a debug compile; page cache warm |
| Before | `d9cc196`, `main` with [[D2-emit-report]] |
| After | `4c766ff` |
| Design | rotated paired rounds of before, after and a control (before, signed again); then after against LLVM 23.1.8 |
| Result | debug: 2.3% fewer instructions on 21 programs, 3.9% on four LLVM source files; release: 3.7% and 5.5%; no confirmed regression; objects identical |

## Cause

The system's allocator takes 7 to 8% of the time of a debug compile. One `malloc` with its `free` costs 340 to 380
instructions for blocks of up to 256 bytes, measured in a loop on one thread. Calls in one debug compile:

| | `sha256` | `containers` | `Verifier.cpp` |
|---|--:|--:|--:|
| `operator new` | 7410 | 140579 | 1316357 |
| `malloc` called by LLVM directly | 1441 | 30148 | 295608 |

About 89% of the `operator new` calls of the two larger files are for at most 512 bytes.

## Change

`src/operator_new.zig` already replaced C++'s operators with plain `malloc` and `free`. Blocks of up to 128 bytes now come
from 4 KB runs of equal blocks and go back to a free list per size and thread. Everything else is as before.

The system's libc++ uses its own operators, because the executable exports nothing, and blocks cross between the two:
libc++ freed one of our blocks in a debug compile and 48 in a release compile of `cxx`. A simple allocator would have
crashed. Two ways to handle that were measured on a program that does nothing else:

| | Instructions (M) | Peak (MiB) |
|---|--:|--:|
| `malloc` and `free`, as before | 13.0 | 1.3 |
| Export the operators, so that libc++ uses them | 35.7 | 9.3 |
| Register a malloc zone, so that `free` recognizes the blocks | 13.5 | 1.3 |

The zone was chosen. `delete` passes on every block that is not from the allocator.

### Size limit

The first version (`2bea216`) had a limit of 256 bytes. The 21 programs showed no problem, but a release compile of
`Verifier.cpp` then needed **25% more memory** (104 to 132 MiB), so it was rejected. Memory in free lists serves only blocks
of the same size, while `malloc` can use it for others; that this is the reason was not traced. Median difference to the
version before in percent, 4 rounds:

| Case | Metric | 64 | 128 (chosen) | 256 |
|---|---|--:|--:|--:|
| `CommandLine`, debug | instructions | −3.1 | −4.5 | −5.1 |
| `Verifier`, debug | instructions | −2.7 | −4.2 | −5.1 |
| `ScalarEvolution`, debug | instructions | −2.4 | −4.0 | −4.8 |
| `Verifier`, release | instructions | −4.9 | −5.8 | −6.8 |
| | peak | −2.2 | +0.9 | **+23.2** |
| `DAGCombiner`, release | instructions | −3.2 | −4.1 | −4.9 |
| | peak | −0.7 | −0.5 | +0.5 |

256 for debug and none for release was also tried. Release compiles of three of four large
files then took 0.1 to 0.3% more instructions for the check; the fourth went from +0.2% to −1.1% between two builds.

A few peaks of the chosen version looked 1 to 1.5% higher in these short runs. They were repeated with 10 to 12 rounds, with a
control and an inert build, which contains the allocator but never uses it. Median peak in MiB:

| Case | Before | Control | Inert | 128 |
|---|--:|--:|--:|--:|
| `Verifier`, debug | 162.7 | 162.6 | 162.2 | 162.4 |
| `ScalarEvolution`, debug | 213.9 | 214.8 | 214.6 | 214.4 |
| `Verifier`, release | 105.9 | 104.5 | 105.3 | 105.4 |
| `AArch64ISelLowering`, release | 213.5 | 215.3 | 214.9 | 215.2 |

`SLPVectorizer` in release, the largest file (460 MiB): +0.2% peak, −6.0% instructions, 3 rounds. These tables were measured
outside `tools/bench.zig` and only the summaries are kept.

### Upstream

Looked at on 2026-12-29 (`a365eda7911b`), by searching commit messages since July: LLVM avoids single allocations in some
places, for example `60c3ab312c78` in SelectionDAG. Each would be a patch to the pin. Nothing found changes the allocator
for macOS.

## Results

Geometric mean of after / before. "Better" counts cases whose 95% interval excludes zero.

| Cases | Mode | Instructions | Better | Wall | Peak |
|---|---|--:|--:|--:|--:|
| 21 programs, 9 rounds | debug | 0.977 | 21 of 21 | 0.991 | 0.992 |
| | release | 0.963 | 21 of 21 | 0.984 | 0.990 |
| 4 LLVM files, 5 rounds | debug | 0.961 | 4 of 4 | 0.963 | 0.993 |
| | release | 0.945 | 4 of 4 | 0.978 | 1.004 |
| empty module | debug | 1.003 (noise) | | 0.969 (noise) | 0.989 (noise) |

The re-signed control stays within 0.1% on instructions and has mean wall and peak ratios as low as 0.99, so the means for wall
time and peak memory of the 21 programs show no more than that they did not get worse.

Three cases were flagged as worse and repeated:

| Case | Metric | First run | Repeat | Rounds |
|---|---|--:|--:|--:|
| `blake3`, debug | wall | +2.9% [2.4, 5.5] | −0.8% [−1.6, 1.4] | 40 |
| `fp_arith`, debug | peak | +1.3% [0.0, 1.6] | 0.0% [−1.1, 1.6] | 60 |
| `Verifier`, release | peak | +3.1% [1.3, 4.3] | −1.2% [−1.9, 0.4] | 25 |

Against LLVM 23.1.8 (21 programs, 7 rounds):

| Mode | Instructions | Wall | Peak |
|---|--:|--:|--:|
| debug | 0.768 | 0.841 | 1.006 |
| release | 0.708 | 0.783 | 0.935 |

The debug goal of 0.50 is not reached. Peak memory of `cxx` and `containers` in debug is 17% above LLVM's; before this change
it was 16 and 20%.

## Correctness

- Unit tests: alignment and overlap for all sizes, reuse, blocks that cross to and from `malloc`, blocks freed on another
  thread, fork. Without the zone two of them fail.
- Full differential: 0 failures, 5 known differences, 77 of 77 programs run and debug info verified. All outcomes are the same
  as before the change.
- Before and after on LLVM's 2920 AArch64 and debug-info test files in both modes: exit status, messages and object are the
  same in 5840 of 5840 compiles, once printed pointer values are masked. 1610 of them are rejected or end in an LLVM error, the
  same way on both sides.


## Limitations

- Small blocks are invisible to `leaks`, `heap` and Guard Malloc, and a double `delete` of one is not detected. The
  system's allocator catches many of those. To look for such a defect in LLVM, use a build from before this change.
- Memory in free lists is not returned to the system before the process ends, and the lists of a thread that ends are lost.
  The command-line tool uses one thread.
- Only executables that `build.zig` links with LLVM have the allocator. The library module does not replace the operators of
  the program that uses it.

## Evidence

In `bench/results/`: `20261229T175012-d3-paired`, `…175725-d3-tu`, `…175644-d3-vs-llvm`, the repeats
`…180133-d3-repeat-blake3`, `…180223-d3-repeat-fp`, `…180237-d3-repeat-verifier`, and for the rejected first version `…171518-d3-tu`.

```sh
mise run bench -- --base <zllvm of d9cc196> --suite startup,compile,stages --rounds 9 --label d3-paired
mise run bench -- --base <zllvm of d9cc196> --suite tu --rounds 5 --label d3-tu
mise run bench -- --suite startup,compile --rounds 7 --label d3-vs-llvm
mise run bench -- --base <zllvm of d9cc196> --suite tu --case Verifier/release --rounds 25 --label d3-repeat-verifier
mise run differential -- --ir <LLVM>/test/CodeGen/AArch64 --ir <LLVM>/test/DebugInfo/AArch64
```

## Rollback

Revert `4c766ff` and `2bea216`. Nothing depends on them.

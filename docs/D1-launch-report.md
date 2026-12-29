---
title: "D1: launch cost of the zllvm executable"
status: active
tags: [zllvm, zig, performance, debug]
---

# D1: launch cost of the zllvm executable

First item of the debug queue in [[zig-implementation-plan]]. Method: [[measurement-protocol]]. Baseline: [[next-steps]].

| | |
|---|---|
| Target | process-cold latency of a debug compile; page cache warm |
| Before | `7585f60`, linked by Zig 0.17.1 |
| After | `7f991d0` |
| Design | rotated paired rounds of before, after and a control (before, signed again); then after against LLVM 23.1.8 |
| Result | accepted by the measurements: a gain in every compile case and no confirmed regression |

## Cause

An empty debug compile took 133 M instructions, and 128.6 M of them were launch and exit. Zig's linker exports every weak
C++ symbol of LLVM, so the loader has to look each one up at every launch, in case another image defines it too. It also
writes the older format for address fixups, which the loader applies eagerly.

Relinking the same object files with Apple's linker isolates the parts (empty module, debug, medians of 20):

| Linked with | Instructions (M) | Peak (MiB) |
|---|--:|--:|
| Zig | 131.2 | 9.8 |
| Apple's linker, old fixup format | 61.3 | 3.8 |
| Apple's linker, chained fixups | 57.1 | 3.3 |
| … and `-dead_strip` | 47.1 | 2.8 |
| … and `-no_exported_symbols` | 33.8 | 2.8 |
| `llc`, for comparison | 53.4 | 2.8 |

## Change

- `build.zig` links `zllvm` with Apple's linker, drops dead code and exports nothing. It takes the system's libc++. The
  library module is still linked by Zig when tests or other packages use it.
- `src/operator_new.zig` replaces C++'s `operator new` and `delete` with plain `malloc` and `free`. The first version
  (`cfa1418`) did not, and needed 2.6% and 2.1% more peak memory for `cxx` and `containers` in release: the system's
  operators use the typed allocator of macOS, which spreads blocks over more pages. The replacement removes that.
- `tools/stages.zig` is now a program of its own, linked the same way, so that the stage table shows the real launch cost.

Bundling Zig's compiler-rt was tried and rejected: it would replace the system's `memcpy`, `exp` and `log` inside LLVM.

## Against the version before

Geometric mean of after / before, and the number of cases by verdict (faster, noise, slower):

| Cases | Wall | Instructions | Peak memory |
|---|---|---|---|
| empty module, debug | 0.353 (1, 0, 0) | 0.258 (1, 0, 0) | 0.291 (1, 0, 0) |
| empty module, release | 0.385 (1, 0, 0) | 0.279 (1, 0, 0) | 0.335 (1, 0, 0) |
| 21 programs, debug | 0.532 (21, 0, 0) | 0.451 (21, 0, 0) | 0.548 (20, 1, 0) |
| 21 programs, release | 0.755 (20, 1, 0) | 0.704 (21, 0, 0) | 0.719 (18, 3, 0) |
| 4 large C++ files, debug | 0.950 (4, 0, 0) | 0.949 (4, 0, 0) | 0.985 (2, 2, 0) |
| 4 large C++ files, release | 0.996 (0, 2, 2) | 0.987 (4, 0, 0) | 0.982 (2, 2, 0) |

The control stayed within 0.7% for instructions. The gain is a fixed amount per process, about 100 M instructions, so it
matters most for small modules.

The two slower wall times were `APInt` and `Verifier` in release, at three rounds. Repeated with 30 and 15 rounds they are
−2.05% [−3.51, −0.95] and −0.61% [−2.41, 0.24], so neither is a regression.

The executable went from 50.9 MB to 49.3 MB, and builds in two different directories are bit-identical.

## Against LLVM 23.1.8

Geometric mean of ZLLVM / LLVM, lower is better. "Before" is the first baseline, from an earlier run.

| Cases | Wall, before → after | Instructions, before → after | Peak memory, before → after |
|---|---|---|---|
| empty module, debug | 2.19 → 0.77 | 2.50 → 0.64 | 3.48 → 1.01 |
| empty module, release | 1.21 → 0.46 | 1.14 → 0.31 | 2.87 → 0.95 |
| 21 programs, debug | 1.71 → 0.89 | 1.82 → 0.81 | 1.85 → 1.01 |
| 21 programs, release | 1.07 → 0.79 | 1.05 → 0.74 | 1.32 → 0.95 |

The debug goal is 0.50, so it is **not reached**. `cxx` and `containers` still take about 3% more instructions than `llc` in
debug; ZLLVM verifies its input and `llc` does not here. In release the reference is the clang executable, which is much
larger, so part of that gap is its launch cost. Release code is byte-identical to LLVM's: its speed and size did not change.

The host was busy in every run (load 6 to 14 on 16 cores). Instructions and peak memory are the evidence; wall time is an
indication.

## Correctness

At `7f991d0`: 0 failures on the corpus and LLVM's AArch64 tests, with all 5971 outcomes as before the change; 77 of 77
program runs and debug-info verifications pass. In the paired runs all objects are identical before and after.

## Evidence

In `bench/results/`: `20261229T132624-d1-final-paired`, `…132747-d1-final-vs-llvm`, `…132915-d1-final-tu`,
`…133234-d1-final-wall-apint`, `…-d1-final-wall-verifier`. The first version with the memory regression:
`…132008-d1-launch-paired`, `…132117-d1-launch-vs-llvm`.

## Rollback

Revert `7f991d0` and `cfa1418`. Nothing else depends on them.

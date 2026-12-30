---
title: "D5: LLVM optimized with a profile"
status: proposed, needs the owner
tags: [zllvm, performance, debug, release, pgo, lto]
---

# D5: LLVM optimized with a profile

After [[D4-input-and-exit-report]]. Method: [[measurement-protocol]].

> **Not merged.** Two of the 30 cases need more memory than on `main`, confirmed by repeats (see *Cost*), and [[CLAUDE]]
> leaves that decision to the owner.

## Idea

No single pass dominates a compile ([[D2-emit-report]]), so the way to make all of LLVM faster is to compile it better. ZLLVM
links the pinned source, without a patch, built with a recorded profile (PGO) and link-time optimization (ThinLTO).

**What the comparison means.** The reference is stock LLVM in its ordinary release build. LLVM's own tools can be built the
same way and would gain as well. This is a better build of LLVM, not a better algorithm.

## Change

- `mise run pgo` builds the libraries that record, records the profile and builds the optimized libraries. That is about 3500
  compiles and 3 GB in the shared cache. The reference build is separate and is not touched.
- `toolchain/zig-build.sh` links the optimized libraries if a complete build of the pinned commit is there, and says so.
  Otherwise, or with `ZLLVM_PGO=off`, everything is as before. Linking takes a minute; unchanged parts are cached.
- The profile comes from ten files of LLVM and one Zig program (`corpus/training`), in both modes. None of them is an input of a
  benchmark, although the four LLVM files of the `tu` suite share headers with them. Two recordings overlap by 99.96%.
- `malloc` has one caller in the executable (`src/operator_new.zig`). macOS keeps the blocks of different callers apart.
  Inlining multiplied the callers, and small programs needed up to 7% more memory for the same 2229 blocks.

## Numbers

Before is `03e31db`, `main` with [[D4-input-and-exit-report]]; after is `2913ddb`. Geometric means, lower is better.

| | Instructions, after / before | Wall | Peak memory |
|---|--:|--:|--:|
| empty module, debug | 0.947 | 1.02, noise | 1.02 |
| empty module, release | 0.945 | 0.96, noise | 0.99, noise |
| 24 programs, debug | 0.832 | 0.89 | 1.000 |
| 24 programs, release | 0.793 | 0.82 | 1.006 |
| 4 LLVM source files, debug | 0.711 | 0.72 | 1.005 |
| 4 LLVM source files, release | 0.741 | 0.77 | 0.998 |

Instructions fell in every case. Against stock LLVM 23.1.8:

| | Instructions, ZLLVM / LLVM | Wall | Peak memory |
|---|--:|--:|--:|
| empty module, debug | 0.595 | 0.86, noise | 1.03, noise |
| empty module, release | 0.288 | 0.39 | 0.958 |
| 24 programs, debug | 0.648 | 0.76 | 0.977 |
| 24 programs, release | 0.579 | 0.65 | 0.935 |

The goals of 0.25 for debug and 0.50 for release are not reached. The 24 programs include three from Zig, which stand at 0.72 in
debug and 0.71 in release; their release compiles still need 8 to 11% more memory than LLVM. The host was busy, so wall
time is an indication.

Raw data in `bench/results/`: `20261230T005059-d5-paired`, `20261230T005815-d5-tu`, `20261230T010149-d5-vs-llvm`. The repeats
below were run by hand on the same executables' code and are not among them.

## Cost

- An empty module in debug needs 2.3% more memory than on `main` (40 pairs, 95% interval 1.7 to 2.8%; about 64 KB). The memory
  map shows 32 KB of page tables, because the program text is 8% larger, and one page of heap.
- `memory` in release needs 3.6% more (40 pairs, 2.2 to 4.3%; about 0.4 MB). The cause is not known.
- Three other cases looked worse in 7 pairs, and the repeats did not confirm it: `control_flow` release 1.1% (-0.3 to
  2.5%), `threads` debug -0.5%, `zig_lang` debug 0.9% (-2.4 to 2.1%). `Verifier.cpp` in release, 0.7% (0.1 to 1.6%) in 5 pairs,
  was not repeated.
- The executable grows from 49.6 to 53.6 MB.
- The one caller of `malloc` gives up the separation of callers, which hardens a program against use after free.

## Rejected

| Variant | Instructions against D4, `int_arith` release | Why not |
|---|--:|---|
| Profile only, without ThinLTO | -14% | ThinLTO takes off another 14% on larger inputs |
| ThinLTO without imports between files | -15% | the same memory, less speed |
| ThinLTO with fewer hot imports | -21% | the same memory, less speed |

## Correctness

The full comparison with LLVM's AArch64 and debug-info tests has 0 failures and the 5 known differences. All 60 objects of
the corpus equal LLVM's, 86 of 86 programs ran with verified debug info, and the unit tests pass. The unit tests link the
ordinary libraries; the comparison uses the optimized ones.

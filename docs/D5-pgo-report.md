---
title: "D5: LLVM optimized with a profile"
status: accepted by the owner
tags: [zllvm, performance, debug, release, pgo, lto]
---

# D5: LLVM optimized with a profile

After [[D4-input-and-exit-report]]. Method: [[measurement-protocol]].

> **Accepted by the owner on 2026-12-30** with three known costs: an empty debug module needs 1.5% more memory, about 40 KB
> (see *Peak memory*), crash traces and profilers do not show the names of local functions, and `malloc` has one caller
> (see *Cost*). "`main`" in this report is `main` before this change.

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
  Inlining multiplied the callers, and small programs needed 4 to 7% more memory for the same blocks.
- The executables are linked without the names of local functions (`-Wl,-x`), except in a debug build of ZLLVM.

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
debug and 0.71 in release; their release compiles still need about 8 to 11% more memory than LLVM. The host was busy, so wall
time is an indication.

Raw data in `bench/results/`: `20261230T005059-d5-paired`, `20261230T005815-d5-tu`, `20261230T010149-d5-vs-llvm`.

## Peak memory

Measured over 12 signatures of each side ([[measurement-protocol]]), against `main`:

| Case | Difference, 95% interval |
|---|--:|
| empty module, debug | **+1.5%** (0.9 to 1.9%) |
| empty module, release | -0.2%, noise |
| `int_arith`, `threads`, `cxx`, debug | -2.1%, -2.4%, -1.7% |
| `containers`, `zig_lang`, debug | -0.6%, -0.7%, noise |
| `int_arith`, `threads`, `perm`, release | -4.0%, -5.9%, -3.2% |
| `control_flow`, `memory`, release | -2.5%, -1.4% |
| `zig_lang`, release | -0.5%, noise |

The peak memory in the tables above has one signature a side and is only a rough check. It made `memory` in release look
4% worse, which this measurement refutes. Raw data: `bench/results/20261230T114200-d5-peak`.

The empty module pays for the one caller of `malloc`. Without that change it needs as much as on `main`, but eight of the
eleven cases tried need 1 to 3% more, and with it they need 2 to 7% less than without. Calling `malloc_type_malloc`
with one constant type gives the same: 1.3% more for the empty module over 40 signatures.

## Cost

- The names of local functions are missing in LLVM's crash traces and in profilers, which show addresses instead. To get them
  back, remove `-x` in `build.zig`; the machine code stays the same.
- The executable shrinks from 49.6 to 43.9 MB, but only because of the missing names. Its machine code grows by 3.4 MB, see
  *Size of the executable*.
- The one caller of `malloc` gives up the separation of callers, which hardens a program against use after free.

## Size of the executable

In bytes, `main` against this change while it still had the local symbols. Almost all of the growth is machine code; the rest is
the table of local symbols. Without them the file has 43,933,608 bytes, with the same machine code.

| Section | `main` | D5 | Difference |
|---|--:|--:|--:|
| `__TEXT,__text` | 31,975,784 | 35,424,400 | **+3,448,616** |
| `__LINKEDIT`, mostly symbol names | 9,571,288 | 10,126,472 | **+555,184** |
| `__TEXT,__const` | 6,655,356 | 6,631,258 | -24,098 |
| `__TEXT,__cstring` | 725,421 | 729,567 | +4,146 |
| `__TEXT,__unwind_info` | 175,840 | 178,696 | +2,856 |
| `__TEXT,__eh_frame` | 39,856 | 38,920 | -936 |
| `__DATA_CONST,__const` | 390,856 | 390,592 | -264 |
| file | 49,613,784 | 53,593,224 | **+3,979,440** |

**Cause.** The same objects linked step by step, `__text` only:

| Step | `__text` | Change |
|---|--:|--:|
| `main` | 31,975,784 | |
| with the profile, without ThinLTO | 28,924,224 | -3,051,560 |
| with ThinLTO, without imports between files | 29,396,388 | +472,164 |
| with imports between files, as adopted | 35,424,400 | **+6,028,012** |

The profile makes the code smaller, because functions that never ran are optimized for size. Then ThinLTO copies functions from
other files into their hot callers, and that adds twice as much. The names of the copies make the symbol table longer.

Source libraries, `__text`, by growth. A function counts for the library that defines it; one inlined on `main` and separate here
is in the last row.

| Library | `main` | D5 | Difference |
|---|--:|--:|--:|
| Analysis | 2,702,856 | 3,702,020 | +999,164 |
| SelectionDAG | 2,523,016 | 3,037,872 | +514,856 |
| AArch64CodeGen | 2,545,720 | 3,049,128 | +503,408 |
| Core | 1,954,748 | 2,358,160 | +403,412 |
| TransformUtils | 1,483,264 | 1,741,432 | +258,168 |
| InstCombine | 1,112,648 | 1,348,048 | +235,400 |
| GlobalISel | 872,704 | 1,093,964 | +221,260 |
| AsmPrinter | 627,284 | 828,360 | +201,076 |
| ScalarOpts | 2,123,588 | 2,304,688 | +181,100 |
| functions that `main` has only inlined | 0 | 2,150,684 | +2,150,684 |

Largest growth of single functions: `DAGCombiner::combine` 9,932 to 183,388 (+173,456), the constructor of the assembly parser
+93,300, `ScalarEvolution::getRangeRef` +77,168, `SelectionDAGBuilder::visit` +75,180, `Verifier::verifyFunctionAttrs` +74,976,
`AArch64TargetLowering::PerformDAGCombine` +67,372, `SimplifyDemandedBits` +66,984, `SMECallAttrs` +66,460,
`VectorCombine::run` +66,328, `eliminateDeadStores` +62,284 and `EarlyCSE::run` +62,032. They took in the functions they call.

**What can be done.** Compile instructions against `main`, geometric mean of six programs, median of 3 runs. `-x` leaves out the
local symbols (`-Wl,-x`). It changes no code. All 48 inputs tried give the same objects with `-x` and with the smaller imports
of the second row.

| Variant | File | Debug | Release |
|---|--:|--:|--:|
| `main` | 49,613,864 | 1.000 | 1.000 |
| `main` with `-x` | 40,483,056 | same code | same code |
| D5 with local symbols | 53,593,224 | 0.802 | 0.780 |
| **D5 with `-x`, adopted** | 43,933,608 | 0.800 | 0.780 |
| and `-import-instr-limit=1 -import-hot-multiplier=300` | 41,903,320 | 0.806 | 0.786 |
| and `-hot-callsite-threshold=1000` instead | 41,688,008 | 0.816 | 0.800 |
| and `-hot-callsite-threshold=300` instead | 40,548,744 | 0.839 | 0.822 |
| and `-import-instr-limit=1 -import-hot-multiplier=100` instead | 39,872,408 | 0.830 | 0.811 |
| and no imports | 37,808,392 | 0.876 | 0.874 |

- `-x` costs no speed. It costs the names of local functions in LLVM's crash traces and in profilers.
- `-x` with fewer small imports gives back another 2.0 MB for 0.6 to 0.8% of the speed.
- Below that, each further megabyte costs about 1.5 to 3% of the speed.

The owner chose `-x` alone. The variants with fewer imports are not in the change.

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

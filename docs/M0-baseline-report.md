---
title: M0 baseline report
status: published
tags: [zllvm, baseline, benchmark, report]
---

# M0 baseline report

Closes [[ROADMAP]] M0. The baseline compiler is defined in [[toolchain-pin]], what is tested in
[[compatibility-boundary]], how numbers are taken in [[measurement-protocol]], and what follows in [[next-steps]].

This report describes **upstream LLVM 23.1.8 unchanged**. It contains no ZLLVM optimization and makes no claim
about one.

## Summary

- **Correctness baseline.** 21 corpus programs give identical, blessed output at `-O0 -g` and `-O2` with the pinned
  LLVM, Homebrew LLVM 23.1.5 and Apple clang 21, including cross-compiler ABI and link tests. One upstream defect is
  recorded as an expected failure.
- **A small debug compile is mostly fixed cost.** A single-file C program costs a median of 264 M instructions to
  compile at `-O0 -g`. An empty file already costs 131 M, system headers about 100 M, and code generation 24 M.
- **For small programs the compiler is not the largest part of "cold invocation to first useful work".** Compile is
  about 25–39 ms and link 23–36 ms, but the first execution of a freshly linked binary takes about 150 ms on this
  host (4 ms on later runs) because of system and antivirus checks.
- **On large C++ files the front end dominates debug builds.** At `-O0 -g`, parsing and semantic analysis are 56–82%
  of instructions, IR generation 6–17%, code generation 11–27%.
- **One pathological backend case.** A quadratic scan in GlobalISel's `Localizer` takes 76% of `-O0` backend time on
  `blake3_neon.c`, which makes `-O0` code generation of BLAKE3 3.7 times as expensive as `-O2`.
- **At `-O2`**, IR passes are 34–40% and code generation 19–30% on large files; SelectionDAG instruction selection
  is 35% of backend time and the greedy register allocator 10%.
- **Wall-clock figures are from a contended host** and are not a clean baseline. Instruction counts are the primary
  evidence: in the main run their median absolute deviation is 0.2% of the median for the typical case and 0.4% at
  the 95th percentile of cases, against 4.9% and 13.8% for wall time.

## What was measured

| | |
|---|---|
| Compiler | clang, llc, ld64.lld 23.1.8 built from `8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3`, Release, no assertions, no LTO/PGO |
| Host | Mac15,9, Apple M3 Max (12 performance + 4 efficiency cores), 64 GiB, macOS 27.0.1 (26A434), Xcode 27.3 |
| Condition | process-cold, page-cache-warm: fresh process per sample, outputs deleted, one warm-up round discarded, no caches |
| Main run | `bench/results/20261226T213351-m0-baseline/` — 10 rounds, load average 8.0 to 22.4 |
| Large-file run | `bench/results/20261226T214221-m0-baseline-tu/` — 5 rounds, load average 6.2 to 24.6 |
| Harness commit | parent `3f3d375` plus the changes committed together with this report |

Each run directory holds `raw.json` (every sample) and `report.md` (all cases; this note shows a selection).
Units below: instructions in millions (M), wall time in milliseconds, peak memory footprint in MiB. All statistics
are over n samples of one case.

## Correctness baseline

```sh
BASE=~/.cache/zllvm/build/llvmorg-23.1.8-release/bin
tools/smoke.py --cc base=$BASE --cc apple=$(xcrun -f clang) --cc brew=/opt/homebrew/opt/llvm/bin
tools/smoke.py --cc base=$BASE --scale bench
```

Result on the final tree, 2026-12-26: **21 of 21 programs pass on all three toolchains**, and all 11 kernels pass at
benchmark size on the baseline. `control_flow:g-invariant-O2` is an expected failure on all three toolchains (see
[[compatibility-boundary]]). Four variants are skipped and reported as such: Apple clang ships no `llc` or
`ld64.lld`, and Homebrew LLVM ships no `ld64.lld`.

Every program is built at `-O0 -g` and `-O2`, linked, run and compared with `corpus/expect`. Additional checks per
toolchain: two compiles give identical objects, `clang -emit-llvm` followed by `llc` gives a working program, `-g`
does not change `-O2` code, `ld64.lld` links a working program, and DWARF passes `dwarfdump --verify`. `abi` and
`link` are also built with one file from each compiler in every ordered pair. The sources are clean under
AddressSanitizer and UndefinedBehaviorSanitizer.

Not covered: debugger behaviour (Developer mode is off), anything outside `arm64-apple-darwin`, and the other
items listed in [[compatibility-boundary]].

## Performance baseline

### Process startup

| case | n | instr p50 (M) | wall p50 (ms) | wall p95 (ms) | peak (MiB) |
|---|--:|--:|--:|--:|--:|
| clang--version | 10 | 109.5 | 12.14 | 15.28 | 2.5 |
| clang-cc1--version | 10 | 110.7 | 11.75 | 15.94 | 2.5 |
| clang-empty-O0 | 10 | 130.9 | 14.91 | 30.89 | 5.0 |
| llc--version | 10 | 48.3 | 6.55 | 27.44 | 2.4 |
| llc-empty-O0 | 10 | 52.7 | 7.11 | 33.48 | 2.8 |
| lld--version | 10 | 56.5 | 7.04 | 61.02 | 2.4 |

For scale: an empty C program runs in 11 M instructions, so almost all of this is the tool itself.

### Compile, with phase breakdown

The phase columns are differences between truncated runs of the same command, so they add up to the total.
Process startup is inside the first phase column.

Corpus programs:

| case | n | instr p50 (M) | wall p50 (ms) | wall p95 (ms) | peak (MiB) | startup+parse+sema | IR generation | IR passes | code generation |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| int_arith/O0g | 10 | 288 | 38.8 | 109.3 | 9 | 237 (82%) | 11 (4%) | 1 (0%) | 40 (14%) |
| int_arith/O2 | 10 | 620 | 65.0 | 242.8 | 11 | 236 (38%) | 10 (2%) | 202 (33%) | 172 (28%) |
| sha256/O0g | 10 | 264 | 37.5 | 266.2 | 9 | 231 (87%) | 8 (3%) | 0 (0%) | 25 (9%) |
| sha256/O2 | 10 | 516 | 64.0 | 126.8 | 11 | 231 (45%) | 7 (1%) | 184 (36%) | 94 (18%) |
| vec/O0g | 10 | 1237 | 118.1 | 226.5 | 18 | 1101 (89%) | 83 (7%) | 7 (1%) | 46 (4%) |
| vec/O2 | 10 | 1770 | 168.0 | 238.8 | 21 | 1100 (62%) | 83 (5%) | 306 (17%) | 281 (16%) |
| cxx/O0g | 10 | 4861 | 651.6 | 1564.8 | 90 | 3945 (81%) | 401 (8%) | 11 (0%) | 504 (10%) |
| cxx/O2 | 10 | 5989 | 779.4 | 1476.3 | 89 | 3923 (65%) | 337 (6%) | 1288 (22%) | 442 (7%) |
| containers/O0g | 10 | 5054 | 693.4 | 1210.7 | 93 | 4055 (80%) | 448 (9%) | 8 (0%) | 543 (11%) |
| containers/O2 | 10 | 6080 | 792.2 | 1344.7 | 91 | 4022 (66%) | 370 (6%) | 1199 (20%) | 489 (8%) |
| blake3/O0g | 10 | 5906 | 626.0 | 1514.2 | 32 | 1928 (33%) | 98 (2%) | 315 (5%) | 3565 (60%) |
| blake3/O2 | 10 | 4202 | 417.9 | 854.5 | 21 | 1923 (46%) | 90 (2%) | 1220 (29%) | 970 (23%) |

Large files from the LLVM tree (`llvm/lib/Support/APInt.cpp`, `llvm/lib/Support/CommandLine.cpp`,
`llvm/lib/IR/Verifier.cpp`, `llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp`) with the flags of the LLVM build:

| case | n | instr p50 (M) | wall p50 (ms) | wall p95 (ms) | peak (MiB) | startup+parse+sema | IR generation | IR passes | code generation |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 4222 | 551.4 | 569.4 | 74 | 3467 (82%) | 268 (6%) | 4 (0%) | 483 (11%) |
| APInt/O2 | 5 | 10346 | 1227.0 | 1442.1 | 91 | 3430 (33%) | 219 (2%) | 3623 (35%) | 3074 (30%) |
| CommandLine/O0g | 5 | 8366 | 1034.4 | 1068.2 | 136 | 5519 (66%) | 1183 (14%) | 6 (0%) | 1658 (20%) |
| CommandLine/O2 | 5 | 13557 | 1594.8 | 1648.0 | 146 | 5523 (41%) | 876 (6%) | 4550 (34%) | 2608 (19%) |
| Verifier/O0g | 5 | 22691 | 2692.7 | 2744.7 | 340 | 13897 (61%) | 3871 (17%) | 75 (0%) | 4849 (21%) |
| Verifier/O2 | 5 | 37584 | 4195.2 | 4320.4 | 327 | 13929 (37%) | 2509 (7%) | 13496 (36%) | 7649 (20%) |
| DAGCombiner/O0g | 5 | 37585 | 4177.0 | 4306.1 | 526 | 21051 (56%) | 6357 (17%) | 74 (0%) | 10103 (27%) |
| DAGCombiner/O2 | 5 | 73836 | 8305.6 | 8419.5 | 450 | 21065 (29%) | 4318 (6%) | 29182 (40%) | 19272 (26%) |

Over the 15 single-file C programs at `-O0 -g`: compile 247–337 M instructions (median 264 M) and 34–46 ms wall (median 39 ms); through `-fsyntax-only` 228–258 M (median 231 M); code generation 14–61 M (median 24 M); compile, link and first run 637–942 M (median 702 M) and 224–249 ms wall (median 230 ms).

### Backend only (`llc` on pinned bitcode)

This is the instrument for backend A/B comparisons. It includes reading the bitcode, which `clang` does not do, so
it is larger than the "code generation" column above.

| case | n | instr p50 (M) | wall p50 (ms) | wall p95 (ms) | peak (MiB) |
|---|--:|--:|--:|--:|--:|
| int_arith/O0g | 10 | 100 | 12.2 | 25.6 | 5 |
| int_arith/O2 | 10 | 231 | 23.0 | 47.8 | 6 |
| sha256/O0g | 10 | 81 | 10.7 | 70.3 | 5 |
| sha256/O2 | 10 | 150 | 19.5 | 31.3 | 6 |
| vec/O0g | 10 | 114 | 14.4 | 26.5 | 6 |
| vec/O2 | 10 | 343 | 33.5 | 46.2 | 8 |
| cxx/O0g | 10 | 730 | 68.4 | 97.9 | 17 |
| cxx/O2 | 10 | 550 | 60.8 | 82.0 | 11 |
| containers/O0g | 10 | 754 | 70.3 | 79.0 | 17 |
| containers/O2 | 10 | 544 | 61.5 | 82.5 | 11 |
| blake3/O0g | 10 | 4169 | 342.3 | 570.1 | 25 |
| blake3/O2 | 10 | 1255 | 130.2 | 197.1 | 8 |
| APInt/O0g | 5 | 665 | 60.9 | 412.6 | 15 |
| APInt/O2 | 5 | 3224 | 328.4 | 334.9 | 33 |
| CommandLine/O0g | 5 | 2295 | 195.4 | 200.3 | 40 |
| CommandLine/O2 | 5 | 2770 | 283.2 | 293.4 | 38 |
| Verifier/O0g | 5 | 6951 | 576.8 | 588.7 | 123 |
| Verifier/O2 | 5 | 8001 | 745.8 | 758.6 | 81 |
| DAGCombiner/O0g | 5 | 13757 | 1155.8 | 1174.4 | 202 |
| DAGCombiner/O2 | 5 | 20032 | 2066.0 | 2075.6 | 182 |

### Link

The linker process alone, for the three programs that are linked standalone. `ld` is the system linker (ld-27200).

| case | n | ld instr (M) | ld wall p50 | ld wall p95 | ld peak | lld instr (M) | lld wall p50 | lld wall p95 | lld peak |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| link/O0g | 10 | 362 | 34.4 | 82.2 | 23 | 233 | 25.9 | 48.7 | 13 |
| link/O2 | 10 | 361 | 34.2 | 93.8 | 23 | 232 | 23.2 | 56.5 | 12 |
| cxx/O0g | 10 | 408 | 34.3 | 141.8 | 26 | 266 | 25.2 | 67.6 | 14 |
| cxx/O2 | 10 | 398 | 34.5 | 98.7 | 26 | 259 | 24.4 | 57.1 | 13 |
| containers/O0g | 10 | 407 | 36.0 | 136.5 | 26 | 267 | 26.8 | 46.2 | 14 |
| containers/O2 | 10 | 397 | 34.9 | 87.0 | 26 | 258 | 24.3 | 48.5 | 13 |

`ld64.lld` needs 35–36% fewer instructions and 25–32% less wall time than the system linker on these small
links. No large link is measured yet.

### Cold invocation to first useful work

Compile every file, link with the system linker, run the new binary once (small input).

| case | n | instr p50 (M) | wall p50 (ms) | wall p95 (ms) |
|---|--:|--:|--:|--:|
| int_arith/O0g | 10 | 671 | 223.7 | 392.3 |
| fp_arith/O0g | 10 | 675 | 224.9 | 267.6 |
| abi/O0g | 10 | 986 | 270.2 | 393.8 |
| control_flow/O0g | 10 | 672 | 227.3 | 377.5 |
| memory/O0g | 10 | 749 | 237.3 | 455.6 |
| link/O0g | 10 | 874 | 263.9 | 471.5 |
| cxx/O0g | 10 | 5305 | 853.3 | 2018.3 |
| threads/O0g | 10 | 659 | 229.7 | 452.9 |
| vec/O0g | 10 | 1615 | 307.7 | 401.2 |
| errors/O0g | 10 | 637 | 225.9 | 316.1 |
| nbody/O0g | 10 | 702 | 227.9 | 249.8 |
| perm/O0g | 10 | 845 | 243.5 | 379.0 |
| mandel/O0g | 10 | 641 | 224.2 | 289.2 |
| sha256/O0g | 10 | 942 | 239.0 | 295.1 |
| lz/O0g | 10 | 691 | 248.9 | 364.5 |
| interp/O0g | 10 | 709 | 231.5 | 320.6 |
| matmul/O0g | 10 | 709 | 226.9 | 377.9 |
| sort/O0g | 10 | 754 | 239.3 | 383.7 |
| hashmap/O0g | 10 | 841 | 240.0 | 378.1 |
| containers/O0g | 10 | 6233 | 956.6 | 1927.1 |
| blake3/O0g | 10 | 6909 | 925.9 | 1921.0 |

Wall time here is far larger than the instruction count explains. `tools/firstexec.py` shows where it goes
(8 measured fresh links per row, wall ms, median; first-run samples in brackets; load average 5.5):

| linker | content | compile | link via driver | run 1 | run 2 | run 3 |
|---|---|--:|--:|--:|--:|--:|
| ld | identical | 23.8 | 44.0 | 154.3 [158 155 156 151 150 160 150 154] | 3.8 | 3.4 |
| ld | different | 21.7 | 39.5 | 150.9 [151 151 151 150 179 157 150 150] | 3.3 | 3.1 |
| ld64.lld | identical | 23.6 | 34.3 | 152.9 [150 151 160 156 149 151 155 157] | 3.8 | 3.7 |
| ld64.lld | different | 23.8 | 33.8 | 155.1 [155 156 155 159 152 154 159 152] | 3.7 | 3.4 |

The first execution of a new executable file costs about 150 ms regardless of linker or content. In a one-off check
with `ps` over 30 first executions, `syspolicyd` used 16 ms and the third-party antivirus endpoint-security
extension 22 ms of CPU per execution; on repeat executions both were near zero. This is a property of the host's
security configuration, not of the compiler, but it is two thirds of this metric for small programs.

### Runtime and code size

Kernels at benchmark size. `-O2` is the release metric.

| kernel | n | O0g wall p50 (ms) | O0g wall p95 | O0g instr (M) | O2 wall p50 (ms) | O2 wall p95 | O2 instr (M) | O0g `__text` | O2 `__text` |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| nbody | 10 | 81.5 | 90.4 | 1157 | 19.8 | 23.8 | 274 | 2344 | 1436 |
| perm | 10 | 250.1 | 291.1 | 2684 | 165.6 | 205.2 | 1159 | 1040 | 884 |
| mandel | 10 | 203.8 | 423.7 | 1467 | 89.7 | 119.8 | 472 | 948 | 388 |
| sha256 | 10 | 599.7 | 863.0 | 11784 | 128.1 | 217.4 | 1979 | 2824 | 2152 |
| lz | 10 | 264.7 | 331.5 | 2240 | 155.4 | 180.7 | 873 | 2424 | 1448 |
| interp | 10 | 503.7 | 620.8 | 6527 | 340.2 | 438.4 | 3006 | 1512 | 736 |
| matmul | 10 | 343.3 | 622.0 | 8362 | 122.5 | 192.1 | 2308 | 1720 | 1164 |
| sort | 10 | 303.2 | 353.5 | 2067 | 159.0 | 183.4 | 939 | 3316 | 1964 |
| hashmap | 10 | 565.6 | 825.1 | 4271 | 524.0 | 610.1 | 3460 | 2756 | 1744 |
| containers | 10 | 693.9 | 803.1 | 8086 | 90.2 | 115.0 | 614 | 62768 | 14368 |
| blake3 | 10 | 3407.1 | 4653.2 | 17340 | 129.8 | 146.9 | 1143 | 159824 | 19320 |

Runtime wall time is the figure most affected by contention: `hashmap` at `-O2`, which is bound by memory access,
measured 387 ms in a run 20 minutes earlier and 524 ms here with the same instruction count. Release runtime
comparisons must be paired and should wait for a quiet host.

## Where the time goes

Percentages in this section are shares of sampled on-CPU time from `tools/profile.py`.

### `clang` on an empty file (`-O0 -g -c`, 28 202 samples over 150 runs)

| rank | item | share |
|--:|---|--:|
| 1 | Static initializers run by `dyld` before `main` (447 initializer functions; `cl::opt` registration is 2.7%) | 13.0% |
| 2 | `clang::Builtin::Context::initializeBuiltins` | 11.8% |
| 3 | `rename` of the temporary output file to its final name (kernel time) | 9.9% |
| 4 | `AArch64Subtarget` construction (`AArch64LegalizerInfo` is 2.9%) | 6.7% |
| 5 | Driver `BuildCompilation` | 4.9% |
| 6 | `addPassesToEmitFile` (building the code generation pipeline) | 4.8% |
| 7 | Machine function passes on the single function | 4.7% |
| 8 | `Parser::Initialize` | 3.8% |
| 9 | `CompilerInvocation::CreateFromArgs` | 3.7% |
| 10 | `CommandLineParser::ResetAllOptionOccurrences` | 2.3% |

For `clang --version` and `llc --version`, which do little else, static initializers are about 60% of samples and
option registration (`cl::Option::addArgument` and the `DenseMap` growth under it) 12.5% and 15.2%.

### `-O0 -g` backend on a large file (`llc -O0` on `DAGCombiner.cpp`, 49 958 samples)

| rank | item | share of `llc` time |
|--:|---|--:|
| 1 | Reading bitcode (`llc` only; 8.8% of it is debug-info verification in the reader) | 23.5% |
| 2 | Object emission: `AArch64AsmPrinter` per function 9.7%, DWARF and object finalization 5.1%, setup 1.3% | 16.2% |
| 3 | `IRTranslator` | 9.8% |
| 4 | `InstructionSelect` | 7.9% |
| 5 | `LiveDebugValues` | 5.7% |
| 6 | `Legalizer` | 4.9% |
| 7 | Prologue/epilogue insertion | 4.4% |
| 8 | Fast register allocator | 3.4% |
| 9 | `RegBankSelect` | 3.0% |
| 10 | `AArch64O0PreLegalizerCombiner` | 2.6% |
| 11 | `Localizer` | 1.9% |
| 12 | Two-address pass | 1.5% |

`malloc` and `free` are 5.8% of self time across all of these. The same ranking holds for `APInt.cpp`
(`IRTranslator` 10.1%, `AArch64AsmPrinter` 9.6%, `InstructionSelect` 8.9%).

### `-O0 -g` backend on BLAKE3

`llc -O0` costs 2 547 M instructions for `blake3_neon.c` and 1 259 M for `blake3_portable.c`, against 233 M for
`blake3.c`. `llvm::Localizer::localizeIntraBlock` is 75.6% of self time on the first and 45.1% on the second. For
every localized constant it scans forward from the constant to its first user, so very large basic blocks with many
constants cost instructions × distance. Upstream `main` had the same loop on 2026-12-26.

### `-O2` backend on a large file (`llc -O2` on `DAGCombiner.cpp`, 48 975 samples)

| rank | item | share of `llc` time |
|--:|---|--:|
| 1 | SelectionDAG instruction selection: DAG combining 12.3%, DAG building 6.3%, matching 4.4%, scheduling and emission 2.2%, legalization 3.1% | 34.6% |
| 2 | Greedy register allocator | 9.7% |
| 3 | Machine instruction scheduler | 5.8% |
| 4 | IR loop passes in the backend (loop strength reduction 2.4%) | 3.6% |
| 5 | Live variable analysis | 2.9% |
| 6 | Register coalescer | 2.8% |
| 7 | Reading bitcode (`llc` only) | 2.5% |
| 8 | AArch64 load/store optimization | 2.5% |
| 9 | CodeGenPrepare | 2.1% |
| 10 | Live interval analysis | 2.1% |
| 11 | Machine code sinking | 2.0% |

`malloc` and `free` are 4.8% of self time.

## Ranked bottlenecks

Ranked by share of the metric they belong to. "Reach" says how much of that cost a compiler change can touch.

### Debug path, small program: cold invocation to first useful work (about 230 ms)

| rank | bottleneck | size | reach |
|--:|---|---|---|
| 1 | First execution of a new binary | about 150 ms of 230 ms | Host security checks. Outside the compiler unless the program is run without writing a new executable. |
| 2 | Link | 23–36 ms; 232–408 M instructions | Linker choice (`ld64.lld` is a third cheaper here) and driver overhead (10 ms of the 35–46 ms through the driver). |
| 3 | Compiler fixed cost | 131 M of 264 M instructions | Static initializers, builtin registration, subtarget and pipeline construction, output rename. |
| 4 | System headers | about 100 M of 264 M instructions | Front end; out of scope for a backend, reachable only with precompiled headers or modules. |
| 5 | Code generation | 14–61 M, median 24 M | Small in absolute terms; mostly per-module setup. |

### Debug path, large file (`-O0 -g`)

| rank | bottleneck | size | reach |
|--:|---|---|---|
| 1 | Parsing and semantic analysis | 56–82% of instructions | Front end. |
| 2 | Code generation | 11–27% | Spread over many passes; no single pass above 14% of it, except the `Localizer` case. |
| 3 | IR generation | 6–17% | Front end (clang CodeGen). |
| 4 | `Localizer` quadratic scan | up to 76% of the backend on large blocks | One function; an algorithmic fix that should not change output. |

### Release path compile time (`-O2`)

| rank | bottleneck | size |
|--:|---|---|
| 1 | IR optimization passes | 34–40% of instructions on large files |
| 2 | Parsing and semantic analysis | 29–41% |
| 3 | Code generation | 19–30%, a third of it SelectionDAG |

### Release path generated code

Not analysed yet. This report records runtimes and code size only; profiling generated code is [[ROADMAP]] M3.
One known item: adding `-g` changes `-O2` code for `loops()` in `control_flow.c` (shrink-wrapping is lost).

### What this means for the roadmap

- A separate backend would address at most the code generation share: under a tenth of a small debug compile and
  11–27% of a large one. The fixed process cost and the link/first-run handoff are larger and are reachable with
  targeted changes to the pinned LLVM. This is the input for the strategy decision in [[ROADMAP]] M1.
- The first concrete candidates, in order, are in [[next-steps]].

## Limits of this baseline

- **Contention.** Other jobs kept the load average between 6 and 25 on 16 cores during the final runs (60 to 80
  earlier in the day). Wall and CPU times are inflated and p95 values are dominated by preemption. Instruction counts
  and peak memory are not affected.
- **No disk-cold numbers.** Purging the page cache needs administrator rights and would disturb other work.
- **Peak memory** is the peak memory footprint reported by the kernel for the measured process, not resident set
  size.
- **Workloads.** Self-written kernels, BLAKE3 and four files from the LLVM tree. No external application, no large
  link, no C++ application at benchmark size.
- **Baseline build.** Neither LTO nor PGO. A distribution compiler built with both starts faster (Apple clang
  `--version` is 40 M instructions against 110 M here), so candidates must always be compared with this same build
  configuration.
- **`llc -time-passes` is not used** for ranking; see [[measurement-protocol]].
- **Sampling profiles** miss the earliest part of process launch and report time, not instructions.

## Reproduce

```sh
toolchain/build-llvm.sh
BASE=~/.cache/zllvm/build/llvmorg-23.1.8-release/bin
tools/zbench.py run --tc base=$BASE --suite startup,micro,kernels,phases --rounds 10 --label m0-baseline
tools/zbench.py run --tc base=$BASE --suite tu,phases --rounds 5 --label m0-baseline-tu --keep-work
tools/firstexec.py

# profiles; <work> is the directory printed by --keep-work
tools/profile.py --iterations 150 --rate 20000 --top 400 -- $BASE/clang -O0 -g -c empty.c -o empty.o
tools/profile.py --iterations 6 --top 600 -- $BASE/llc -O0 -disable-verify -filetype=obj <work>/DAGCombiner.O0g.bc -o /dev/null
tools/profile.py --iterations 4 --top 500 -- $BASE/llc -O2 -disable-verify -filetype=obj <work>/DAGCombiner.O2.bc -o /dev/null
```

The BLAKE3 bitcode comes from the corpus compile command with `-emit-llvm` (`tools/corpus.py`, `compile_cmd`).

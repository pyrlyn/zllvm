# Benchmark run 2026-12-26T21:42:21+00:00

- Host: Mac15,9, Apple M3 Max, 16 cores, 64 GiB, macOS 27.0.1 26A434
- Xcode: Xcode 27.3, Build version 27C47; SDK: `/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX27.3.sdk`; system linker: @(#)PROGRAM:ld PROJECT:ld-27200
- Repository commit: `3f3d375cc677c7eaca80eea6247a060944851b82` (with uncommitted changes)
- LLVM pin: llvmorg-23.1.8 `8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3`
- Toolchain `base`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-release/bin`; clang sha256 `f53d56c7b4edda8d`
- Protocol: 5 measured rounds after 1 warm-up round; process-cold, page-cache-warm; suites: tu,phases
- 1-minute load average: 22.4 at start, 6.2 at end, peak 24.6

> **Contended run.** Load exceeded 4 on 16 cores, so wall-clock and CPU-time figures are inflated and
> are not a clean baseline. Instructions retired and peak memory are still comparable between runs.

Units: wall and CPU in milliseconds, instructions in millions, peak memory footprint in MiB. `noise` is the median
absolute deviation of wall time as a percentage of its median.

## tu-compile

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 551.35 | 569.39 | 530.94 | 2.7% | 501.08 | 4221.73 | 74.2 |
| APInt/O2 | 5 | 1227.02 | 1442.15 | 1174.20 | 2.4% | 1161.96 | 10345.51 | 91.4 |
| CommandLine/O0g | 5 | 1034.45 | 1068.19 | 990.79 | 1.6% | 960.14 | 8365.59 | 136.4 |
| CommandLine/O2 | 5 | 1594.83 | 1648.03 | 1578.72 | 0.5% | 1548.22 | 13556.74 | 145.6 |
| Verifier/O0g | 5 | 2692.68 | 2744.72 | 2647.81 | 1.6% | 2548.29 | 22691.00 | 339.5 |
| Verifier/O2 | 5 | 4195.20 | 4320.37 | 4095.77 | 0.2% | 4117.80 | 37584.33 | 326.5 |
| DAGCombiner/O0g | 5 | 4177.01 | 4306.11 | 4131.48 | 0.9% | 4081.12 | 37585.27 | 526.0 |
| DAGCombiner/O2 | 5 | 8305.61 | 8419.46 | 8152.81 | 1.5% | 8181.97 | 73836.18 | 450.2 |

## tu-backend

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 60.88 | 412.64 | 58.68 | 1.9% | 57.99 | 664.67 | 14.8 |
| APInt/O2 | 5 | 328.36 | 334.93 | 317.97 | 1.3% | 325.02 | 3223.75 | 33.1 |
| CommandLine/O0g | 5 | 195.38 | 200.32 | 184.36 | 2.7% | 192.28 | 2294.80 | 39.5 |
| CommandLine/O2 | 5 | 283.19 | 293.42 | 271.89 | 2.2% | 278.79 | 2770.05 | 38.1 |
| Verifier/O0g | 5 | 576.75 | 588.74 | 559.95 | 0.9% | 568.41 | 6950.94 | 123.2 |
| Verifier/O2 | 5 | 745.78 | 758.60 | 734.53 | 1.0% | 740.64 | 8001.06 | 81.0 |
| DAGCombiner/O0g | 5 | 1155.77 | 1174.43 | 1105.02 | 1.0% | 1142.46 | 13756.80 | 201.6 |
| DAGCombiner/O2 | 5 | 2066.00 | 2075.62 | 1997.20 | 0.5% | 2061.36 | 20031.76 | 182.2 |

## phase-syntax

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 460.56 | 476.69 | 434.92 | 4.0% | 401.48 | 3466.53 | 64.2 |
| APInt/O2 | 5 | 447.80 | 470.11 | 418.93 | 5.1% | 411.45 | 3429.67 | 64.3 |
| CommandLine/O0g | 5 | 725.38 | 751.92 | 703.29 | 0.7% | 677.04 | 5518.86 | 101.7 |
| CommandLine/O2 | 5 | 708.93 | 726.93 | 692.51 | 2.2% | 664.75 | 5523.33 | 102.0 |
| Verifier/O0g | 5 | 1765.58 | 1859.36 | 1683.98 | 1.2% | 1712.73 | 13897.30 | 238.3 |
| Verifier/O2 | 5 | 1741.31 | 1935.76 | 1731.98 | 0.5% | 1684.78 | 13929.41 | 237.5 |
| DAGCombiner/O0g | 5 | 2543.04 | 2580.46 | 2497.14 | 1.4% | 2441.88 | 21051.42 | 344.1 |
| DAGCombiner/O2 | 5 | 2554.05 | 2587.83 | 2485.97 | 1.4% | 2476.22 | 21064.83 | 344.9 |

## phase-irgen

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 500.88 | 525.52 | 477.57 | 2.1% | 451.64 | 3734.60 | 71.5 |
| APInt/O2 | 5 | 489.18 | 505.10 | 487.13 | 0.4% | 432.42 | 3648.81 | 68.1 |
| CommandLine/O0g | 5 | 853.95 | 883.35 | 816.33 | 2.2% | 814.30 | 6701.65 | 128.0 |
| CommandLine/O2 | 5 | 835.72 | 895.16 | 790.99 | 1.7% | 786.85 | 6398.83 | 114.8 |
| Verifier/O0g | 5 | 2194.48 | 2457.90 | 2169.69 | 1.1% | 2109.03 | 17767.82 | 327.4 |
| Verifier/O2 | 5 | 2031.67 | 2171.68 | 1932.26 | 2.4% | 1954.03 | 16438.71 | 276.4 |
| DAGCombiner/O0g | 5 | 3238.53 | 3574.40 | 3177.04 | 1.9% | 3192.24 | 27408.21 | 501.8 |
| DAGCombiner/O2 | 5 | 2989.81 | 3050.32 | 2914.11 | 2.0% | 2883.80 | 25382.88 | 411.4 |

## phase-iropt

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 514.42 | 520.90 | 498.74 | 0.7% | 462.71 | 3738.31 | 71.8 |
| APInt/O2 | 5 | 904.05 | 923.48 | 874.03 | 1.9% | 847.87 | 7271.66 | 74.2 |
| CommandLine/O0g | 5 | 881.37 | 889.80 | 829.50 | 1.1% | 807.41 | 6707.81 | 129.1 |
| CommandLine/O2 | 5 | 1279.27 | 1391.92 | 1266.76 | 1.0% | 1267.14 | 10949.04 | 124.9 |
| Verifier/O0g | 5 | 2217.61 | 2625.78 | 2171.13 | 2.1% | 2167.59 | 17842.44 | 326.7 |
| Verifier/O2 | 5 | 3475.02 | 3553.73 | 3393.22 | 1.5% | 3415.18 | 29935.03 | 282.5 |
| DAGCombiner/O0g | 5 | 3280.86 | 3329.80 | 3151.82 | 1.3% | 3203.75 | 27482.16 | 505.1 |
| DAGCombiner/O2 | 5 | 6213.27 | 6420.63 | 6129.25 | 1.4% | 6129.93 | 54564.41 | 448.7 |

## Phase breakdown, toolchain `base`

Instructions retired (millions, p50) by differences between truncated pipelines of the same command.
Process startup is part of the first column; compare it with `startup/clang-empty-O0`.

| case | total | startup + parse + sema | IR generation | IR passes | code generation + object |
|---|--:|--:|--:|--:|--:|
| APInt/O0g | 4222 | 3467 (82%) | 268 (6%) | 4 (0%) | 483 (11%) |
| APInt/O2 | 10346 | 3430 (33%) | 219 (2%) | 3623 (35%) | 3074 (30%) |
| CommandLine/O0g | 8366 | 5519 (66%) | 1183 (14%) | 6 (0%) | 1658 (20%) |
| CommandLine/O2 | 13557 | 5523 (41%) | 876 (6%) | 4550 (34%) | 2608 (19%) |
| Verifier/O0g | 22691 | 13897 (61%) | 3871 (17%) | 75 (0%) | 4849 (21%) |
| Verifier/O2 | 37584 | 13929 (37%) | 2509 (7%) | 13496 (36%) | 7649 (20%) |
| DAGCombiner/O0g | 37585 | 21051 (56%) | 6357 (17%) | 74 (0%) | 10103 (27%) |
| DAGCombiner/O2 | 73836 | 21065 (29%) | 4318 (6%) | 29182 (40%) | 19272 (26%) |

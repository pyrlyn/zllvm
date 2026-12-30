# Benchmark run 20261230T144250

`tools/bench.zig`, 5 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: startup,compile; cases containing debug.
Commit `7580f25b88baedeabf9bdf2d23e03440c3966a2a`; hashes, host and samples are in `raw.json`. Load 43.0 at the start, 43.0 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `llvm`

Geometric mean over the cases of (median of the side / median of `llvm`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| startup debug | zllvm | wall | 0.825 | 1 | 0 | 0 |
| startup debug | zllvm | instructions | 0.637 | 1 | 0 | 0 |
| startup debug | zllvm | peak memory | 0.995 | 0 | 1 | 0 |
| compile debug | zllvm | wall | 0.864 | 17 | 7 | 0 |
| compile debug | zllvm | instructions | 0.711 | 24 | 0 | 0 |
| compile debug | zllvm | peak memory | 1.000 | 13 | 6 | 5 |

## startup

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| empty/debug | llvm | 8.62 | 18.04 | 54.62 | 2.9 | | | |
| empty/debug | zllvm | 7.11 | 14.17 | 34.78 | 2.8 | -13.81% [-22.41, -8.16] faster | -36.86% [-37.18, -35.19] faster | -1.08% [-2.15, 1.67] noise |

## compile

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| int_arith/debug | llvm | 13.60 | 23.09 | 102.14 | 5.1 | | | |
| int_arith/debug | zllvm | 13.50 | 19.37 | 75.12 | 5.2 | -12.72% [-20.74, -0.76] faster | -26.13% [-26.69, -25.75] faster | 2.45% [-2.65, 6.81] noise |
| fp_arith/debug | llvm | 13.09 | 17.94 | 95.46 | 5.0 | | | |
| fp_arith/debug | zllvm | 11.00 | 15.86 | 66.26 | 4.9 | -15.97% [-22.35, -2.56] faster | -30.76% [-31.35, -30.23] faster | -4.70% [-5.42, -0.64] faster |
| abi/debug | llvm | 29.55 | 39.39 | 220.96 | 5.7 | | | |
| abi/debug | zllvm | 30.12 | 40.37 | 176.83 | 5.5 | 1.92% [-14.50, 3.59] noise | -20.10% [-20.52, -19.64] faster | -3.01% [-6.20, -1.93] faster |
| control_flow/debug | llvm | 14.46 | 23.27 | 102.25 | 5.1 | | | |
| control_flow/debug | zllvm | 11.71 | 19.94 | 70.86 | 5.1 | -19.08% [-32.61, -10.66] faster | -30.70% [-30.93, -30.28] faster | -0.93% [-5.26, 0.31] noise |
| memory/debug | llvm | 17.60 | 37.05 | 131.66 | 6.3 | | | |
| memory/debug | zllvm | 14.90 | 24.31 | 95.42 | 6.1 | -20.48% [-37.97, -10.39] faster | -27.61% [-28.23, -26.98] faster | -2.96% [-5.87, 0.75] noise |
| link/debug | llvm | 22.82 | 34.70 | 139.76 | 4.6 | | | |
| link/debug | zllvm | 18.85 | 37.18 | 93.88 | 4.5 | -17.40% [-20.03, 11.82] noise | -32.73% [-33.06, -31.99] faster | -2.73% [-4.67, -1.36] faster |
| cxx/debug | llvm | 76.34 | 96.79 | 732.78 | 17.0 | | | |
| cxx/debug | zllvm | 67.42 | 85.11 | 602.55 | 17.8 | -11.68% [-19.83, -4.18] faster | -17.76% [-18.15, -17.71] faster | 4.50% [1.54, 6.38] slower |
| threads/debug | llvm | 11.75 | 22.79 | 74.86 | 4.6 | | | |
| threads/debug | zllvm | 10.40 | 15.26 | 51.60 | 4.5 | -11.54% [-39.79, -2.97] faster | -31.28% [-31.92, -30.87] faster | -2.09% [-4.30, 0.00] noise |
| vec/debug | llvm | 15.85 | 25.84 | 114.93 | 5.6 | | | |
| vec/debug | zllvm | 17.45 | 28.48 | 94.89 | 5.7 | -5.06% [-17.19, 79.76] noise | -17.44% [-17.77, -17.12] faster | 0.00% [-2.22, 2.77] noise |
| errors/debug | llvm | 11.53 | 15.57 | 77.82 | 4.6 | | | |
| errors/debug | zllvm | 11.06 | 12.16 | 52.78 | 4.5 | -20.77% [-25.69, -4.07] faster | -32.09% [-32.50, -29.89] faster | -2.36% [-3.01, -1.04] faster |
| nbody/debug | llvm | 11.91 | 17.48 | 79.66 | 4.8 | | | |
| nbody/debug | zllvm | 9.53 | 12.28 | 53.23 | 4.5 | -18.35% [-39.06, -16.06] faster | -33.39% [-33.44, -32.63] faster | -4.97% [-5.90, -3.90] faster |
| perm/debug | llvm | 10.13 | 13.51 | 68.09 | 4.5 | | | |
| perm/debug | zllvm | 9.20 | 10.61 | 44.94 | 4.4 | -15.23% [-30.85, -4.78] faster | -34.06% [-34.61, -33.24] faster | -2.51% [-7.17, -1.76] faster |
| mandel/debug | llvm | 9.99 | 15.25 | 68.23 | 4.5 | | | |
| mandel/debug | zllvm | 8.31 | 10.67 | 45.19 | 4.2 | -15.73% [-36.43, -14.39] faster | -33.86% [-34.37, -33.48] faster | -6.32% [-7.90, -4.56] faster |
| sha256/debug | llvm | 11.31 | 12.92 | 82.97 | 4.9 | | | |
| sha256/debug | zllvm | 9.47 | 10.00 | 55.17 | 4.7 | -15.20% [-24.86, -11.76] faster | -32.91% [-34.03, -32.11] faster | -3.51% [-5.79, -1.64] faster |
| lz/debug | llvm | 11.34 | 22.78 | 80.79 | 4.8 | | | |
| lz/debug | zllvm | 9.45 | 14.03 | 54.36 | 4.6 | -19.51% [-40.31, -13.19] faster | -33.13% [-33.34, -32.03] faster | -3.57% [-5.88, -2.33] faster |
| interp/debug | llvm | 11.11 | 16.98 | 73.98 | 4.7 | | | |
| interp/debug | zllvm | 9.23 | 10.79 | 49.41 | 4.5 | -16.33% [-40.00, -13.72] faster | -32.80% [-33.45, -32.54] faster | -4.32% [-7.84, -0.68] faster |
| matmul/debug | llvm | 11.05 | 13.59 | 73.88 | 4.5 | | | |
| matmul/debug | zllvm | 9.97 | 13.58 | 49.46 | 4.4 | -4.76% [-19.54, 1.71] noise | -33.19% [-33.74, -33.01] faster | -3.02% [-3.45, -0.70] faster |
| sort/debug | llvm | 12.22 | 19.43 | 86.75 | 4.8 | | | |
| sort/debug | zllvm | 9.74 | 13.24 | 57.61 | 4.7 | -25.18% [-34.31, -10.65] faster | -33.41% [-34.06, -33.25] faster | -2.61% [-3.90, -2.00] faster |
| hashmap/debug | llvm | 11.93 | 15.21 | 82.49 | 4.8 | | | |
| hashmap/debug | zllvm | 9.76 | 12.07 | 55.82 | 4.5 | -16.77% [-22.40, -12.03] faster | -33.08% [-33.29, -31.91] faster | -5.21% [-7.37, -1.31] faster |
| containers/debug | llvm | 77.81 | 92.13 | 756.50 | 17.4 | | | |
| containers/debug | zllvm | 67.78 | 79.46 | 627.05 | 18.0 | -12.81% [-14.04, -11.82] faster | -17.22% [-17.33, -16.93] faster | 3.77% [1.70, 7.64] slower |
| blake3/debug | llvm | 397.43 | 560.11 | 4180.35 | 25.0 | | | |
| blake3/debug | zllvm | 174.47 | 222.29 | 1560.91 | 34.7 | -57.57% [-60.81, -54.94] faster | -62.65% [-62.79, -62.60] faster | 38.75% [34.94, 54.07] slower |
| zig_lang/debug | llvm | 866.23 | 1254.69 | 8958.61 | 128.0 | | | |
| zig_lang/debug | zllvm | 880.67 | 1045.94 | 8321.59 | 131.0 | 0.75% [-17.99, 3.56] noise | -7.21% [-7.30, -6.88] faster | 3.21% [-1.21, 4.02] noise |
| zig_collections/debug | llvm | 875.80 | 1054.58 | 8987.11 | 128.0 | | | |
| zig_collections/debug | zllvm | 874.54 | 1068.06 | 8366.77 | 132.9 | -0.14% [-5.81, 1.94] noise | -6.89% [-6.95, -6.71] faster | 4.53% [2.94, 6.47] slower |
| zig_parser/debug | llvm | 1002.79 | 1091.17 | 10029.17 | 140.7 | | | |
| zig_parser/debug | zllvm | 935.78 | 1183.01 | 9231.69 | 147.6 | -4.55% [-6.68, 11.41] noise | -7.88% [-8.20, -7.82] faster | 5.15% [3.38, 6.22] slower |

## Sizes in bytes

All sides wrote identical objects for 24 of 48 programs and modes. Text is `__text`.

| program | side | object files | object text | executable | linked text |
|---|---|--:|--:|--:|--:|
| int_arith/debug | llvm | 17024 | 5472 | 35096 | 5472 |
| int_arith/debug | zllvm | 16648 | 5132 | 35096 | 5132 |
| int_arith/release | all | 6104 | 4040 | 33736 | 4040 |
| fp_arith/debug | llvm | 15296 | 4540 | 34968 | 4540 |
| fp_arith/debug | zllvm | 16048 | 4284 | 34968 | 4284 |
| fp_arith/release | all | 5184 | 3260 | 33640 | 3260 |
| abi/debug | llvm | 39184 | 10920 | 38560 | 10920 |
| abi/debug | zllvm | 38392 | 10272 | 38592 | 10272 |
| abi/release | all | 16112 | 10048 | 34856 | 10048 |
| control_flow/debug | llvm | 19008 | 5712 | 36504 | 5712 |
| control_flow/debug | zllvm | 18712 | 5480 | 36512 | 5480 |
| control_flow/release | all | 8056 | 4748 | 34224 | 4748 |
| memory/debug | llvm | 28904 | 9800 | 53192 | 9800 |
| memory/debug | zllvm | 29616 | 9996 | 53144 | 9996 |
| memory/release | all | 14784 | 9348 | 51128 | 9348 |
| link/debug | llvm | 17648 | 1912 | 53488 | 1944 |
| link/debug | zllvm | 17808 | 1976 | 53496 | 2008 |
| link/release | all | 6728 | 1240 | 51064 | 1256 |
| cxx/debug | llvm | 634464 | 60676 | 278576 | 60840 |
| cxx/debug | zllvm | 632680 | 59140 | 262112 | 59308 |
| cxx/release | all | 31384 | 15672 | 75256 | 15720 |
| threads/debug | llvm | 11344 | 1732 | 51768 | 1732 |
| threads/debug | zllvm | 11360 | 1700 | 51768 | 1700 |
| threads/release | all | 4520 | 1592 | 50696 | 1592 |
| vec/debug | llvm | 20456 | 6584 | 35120 | 6584 |
| vec/debug | zllvm | 19568 | 5740 | 35120 | 5740 |
| vec/release | all | 11528 | 7728 | 33720 | 7728 |
| errors/debug | llvm | 12312 | 1808 | 35544 | 1808 |
| errors/debug | zllvm | 12312 | 1776 | 35576 | 1776 |
| errors/release | all | 4160 | 1368 | 34296 | 1368 |
| nbody/debug | llvm | 9352 | 2344 | 34568 | 2344 |
| nbody/debug | zllvm | 9360 | 2236 | 34568 | 2236 |
| nbody/release | all | 4416 | 2100 | 33704 | 2100 |
| perm/debug | llvm | 5576 | 1040 | 34048 | 1040 |
| perm/debug | zllvm | 5448 | 960 | 34056 | 960 |
| perm/release | all | 2112 | 884 | 33704 | 884 |
| mandel/debug | llvm | 5728 | 948 | 34216 | 948 |
| mandel/debug | zllvm | 5640 | 880 | 34216 | 880 |
| mandel/release | all | 1392 | 388 | 33512 | 388 |
| sha256/debug | llvm | 11328 | 2824 | 34808 | 2824 |
| sha256/debug | zllvm | 11328 | 2768 | 34840 | 2768 |
| sha256/release | all | 4552 | 2456 | 33768 | 2456 |
| lz/debug | llvm | 11616 | 2424 | 34704 | 2424 |
| lz/debug | zllvm | 11520 | 2352 | 34720 | 2352 |
| lz/release | all | 3992 | 1460 | 33824 | 1460 |
| interp/debug | llvm | 8328 | 1512 | 34488 | 1512 |
| interp/debug | zllvm | 8264 | 1464 | 34440 | 1464 |
| interp/release | all | 2608 | 736 | 33784 | 736 |
| matmul/debug | llvm | 8624 | 1720 | 34520 | 1720 |
| matmul/debug | zllvm | 8728 | 1620 | 34520 | 1620 |
| matmul/release | all | 2744 | 1164 | 33624 | 1164 |
| sort/debug | llvm | 11696 | 3316 | 35024 | 3316 |
| sort/debug | zllvm | 11408 | 3108 | 35032 | 3108 |
| sort/release | all | 3448 | 2016 | 33768 | 2016 |
| hashmap/debug | llvm | 10952 | 2756 | 35096 | 2756 |
| hashmap/debug | zllvm | 10840 | 2644 | 35096 | 2644 |
| hashmap/release | all | 3944 | 1804 | 33944 | 1804 |
| containers/debug | llvm | 675728 | 62768 | 275240 | 62768 |
| containers/debug | zllvm | 673544 | 60924 | 275288 | 60924 |
| containers/release | all | 26656 | 14880 | 57464 | 14880 |
| blake3/debug | llvm | 405672 | 159824 | 203496 | 159824 |
| blake3/debug | zllvm | 406848 | 161384 | 203496 | 161384 |
| blake3/release | all | 27064 | 19316 | 51512 | 19316 |
| zig_lang/debug | llvm | 3790112 | 1287920 | 2269880 | 1422460 |
| zig_lang/debug | zllvm | 3788920 | 1292916 | 2269960 | 1427456 |
| zig_lang/release | all | 2283784 | 261136 | 729720 | 396132 |
| zig_collections/debug | llvm | 3771080 | 1297364 | 2252784 | 1431904 |
| zig_collections/debug | zllvm | 3772400 | 1304380 | 2252848 | 1438920 |
| zig_collections/release | all | 2319128 | 260868 | 710704 | 395864 |
| zig_parser/debug | llvm | 4158408 | 1471620 | 2477704 | 1606160 |
| zig_parser/debug | zllvm | 4161784 | 1480664 | 2494280 | 1615204 |
| zig_parser/release | all | 2776792 | 304676 | 769032 | 439736 |

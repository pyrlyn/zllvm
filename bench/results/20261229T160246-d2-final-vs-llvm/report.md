# Benchmark run 20261229T160246

`tools/bench.zig`, 7 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: startup,compile; cases containing debug.
Commit `83fdc0733c5fed1bb520fb07d8bb16d65076a784`; hashes, host and samples are in `raw.json`. Load 68.7 at the start, 68.7 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `llvm`

Geometric mean over the cases of (median of the side / median of `llvm`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| startup debug | zllvm | wall | 0.677 | 0 | 1 | 0 |
| startup debug | zllvm | instructions | 0.642 | 1 | 0 | 0 |
| startup debug | zllvm | peak memory | 1.005 | 0 | 1 | 0 |
| compile debug | zllvm | wall | 0.948 | 5 | 16 | 0 |
| compile debug | zllvm | instructions | 0.789 | 21 | 0 | 0 |
| compile debug | zllvm | peak memory | 1.009 | 5 | 14 | 2 |

## startup

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| empty/debug | llvm | 22.38 | 41.96 | 54.36 | 2.9 | | | |
| empty/debug | zllvm | 15.15 | 67.46 | 34.93 | 2.9 | -11.55% [-22.91, 17.23] noise | -35.83% [-36.99, -35.05] faster | -0.55% [-4.28, 1.65] noise |

## compile

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| int_arith/debug | llvm | 23.11 | 62.28 | 101.48 | 5.2 | | | |
| int_arith/debug | zllvm | 21.27 | 95.76 | 81.55 | 5.1 | 4.10% [-13.89, 15.82] noise | -19.64% [-19.92, -19.57] faster | -1.81% [-4.96, -0.90] faster |
| fp_arith/debug | llvm | 24.99 | 196.32 | 95.77 | 5.2 | | | |
| fp_arith/debug | zllvm | 22.08 | 58.68 | 75.61 | 5.0 | -24.27% [-32.83, -8.95] faster | -21.27% [-21.31, -20.51] faster | -3.13% [-4.78, 0.30] noise |
| abi/debug | llvm | 73.91 | 115.56 | 222.51 | 5.7 | | | |
| abi/debug | zllvm | 59.33 | 127.61 | 182.19 | 5.8 | -10.28% [-19.73, 23.05] noise | -18.14% [-18.50, -17.88] faster | 1.91% [-1.10, 5.08] noise |
| control_flow/debug | llvm | 29.12 | 52.36 | 102.99 | 5.2 | | | |
| control_flow/debug | zllvm | 41.19 | 51.60 | 82.70 | 5.1 | 1.93% [-19.56, 58.01] noise | -19.64% [-20.44, -19.61] faster | -1.23% [-1.53, 2.46] noise |
| memory/debug | llvm | 46.33 | 68.76 | 132.54 | 6.4 | | | |
| memory/debug | zllvm | 32.84 | 39.62 | 111.88 | 6.3 | -25.08% [-46.54, -12.91] faster | -15.56% [-15.89, -15.53] faster | -0.98% [-1.21, 0.98] noise |
| link/debug | llvm | 50.88 | 101.72 | 139.69 | 4.6 | | | |
| link/debug | zllvm | 60.27 | 149.58 | 100.28 | 4.5 | -18.24% [-30.67, 100.63] noise | -28.63% [-28.75, -27.87] faster | -2.37% [-4.41, -0.34] faster |
| cxx/debug | llvm | 106.07 | 165.88 | 738.67 | 17.3 | | | |
| cxx/debug | zllvm | 91.34 | 146.08 | 707.40 | 20.1 | -12.00% [-15.91, -2.45] faster | -4.28% [-4.36, -4.10] faster | 16.03% [15.68, 18.12] slower |
| threads/debug | llvm | 22.59 | 50.54 | 74.68 | 4.6 | | | |
| threads/debug | zllvm | 23.89 | 74.72 | 54.63 | 4.6 | 6.12% [-22.59, 36.81] noise | -26.59% [-27.37, -25.99] faster | 0.34% [-3.32, 1.37] noise |
| vec/debug | llvm | 33.09 | 52.21 | 115.68 | 5.6 | | | |
| vec/debug | zllvm | 30.47 | 123.31 | 95.16 | 5.6 | -14.29% [-21.32, -2.95] faster | -17.27% [-17.89, -17.18] faster | -0.28% [-1.40, 1.97] noise |
| errors/debug | llvm | 28.36 | 63.65 | 77.57 | 4.6 | | | |
| errors/debug | zllvm | 35.33 | 67.28 | 57.91 | 4.6 | 7.75% [-20.71, 50.25] noise | -25.24% [-25.38, -24.47] faster | 1.65% [-2.98, 4.48] noise |
| nbody/debug | llvm | 26.00 | 54.15 | 79.18 | 4.9 | | | |
| nbody/debug | zllvm | 21.40 | 77.02 | 59.35 | 4.8 | -15.08% [-23.81, 34.87] noise | -25.28% [-25.50, -24.61] faster | -2.24% [-4.92, 0.32] noise |
| perm/debug | llvm | 25.62 | 42.66 | 68.03 | 4.5 | | | |
| perm/debug | zllvm | 22.40 | 57.63 | 48.45 | 4.4 | -14.05% [-30.79, 27.36] noise | -28.25% [-28.97, -27.54] faster | -0.00% [-2.11, 0.69] noise |
| mandel/debug | llvm | 26.22 | 69.10 | 68.79 | 4.4 | | | |
| mandel/debug | zllvm | 28.88 | 56.57 | 48.96 | 4.3 | -19.97% [-26.53, 4.44] noise | -28.93% [-29.27, -28.50] faster | -1.07% [-5.36, -0.36] faster |
| sha256/debug | llvm | 18.98 | 83.51 | 82.62 | 4.9 | | | |
| sha256/debug | zllvm | 25.63 | 47.56 | 63.09 | 5.0 | -24.31% [-36.73, -5.07] faster | -23.60% [-24.55, -23.23] faster | -1.89% [-2.43, 4.60] noise |
| lz/debug | llvm | 20.42 | 41.25 | 81.64 | 4.8 | | | |
| lz/debug | zllvm | 17.58 | 39.26 | 61.40 | 4.8 | -7.97% [-11.46, 18.53] noise | -24.43% [-25.33, -24.16] faster | -0.95% [-1.64, 1.33] noise |
| interp/debug | llvm | 23.10 | 39.77 | 73.64 | 4.7 | | | |
| interp/debug | zllvm | 18.45 | 26.72 | 54.06 | 4.8 | -20.11% [-38.74, 5.08] noise | -26.73% [-26.92, -26.43] faster | -0.00% [-2.97, 2.68] noise |
| matmul/debug | llvm | 22.04 | 35.47 | 73.88 | 4.8 | | | |
| matmul/debug | zllvm | 18.64 | 58.77 | 54.34 | 4.6 | -11.29% [-19.19, 15.46] noise | -26.53% [-27.05, -25.69] faster | -2.41% [-3.68, -0.98] faster |
| sort/debug | llvm | 25.17 | 67.23 | 86.66 | 4.9 | | | |
| sort/debug | zllvm | 23.36 | 58.72 | 66.84 | 4.8 | -7.19% [-20.37, 15.40] noise | -23.03% [-23.27, -22.63] faster | -2.24% [-3.53, 2.32] noise |
| hashmap/debug | llvm | 27.93 | 40.14 | 82.23 | 4.9 | | | |
| hashmap/debug | zllvm | 22.71 | 54.92 | 62.07 | 4.7 | -19.41% [-22.09, 22.87] noise | -24.24% [-24.61, -24.06] faster | -3.57% [-5.32, -3.15] faster |
| containers/debug | llvm | 99.54 | 121.03 | 763.45 | 17.3 | | | |
| containers/debug | zllvm | 97.26 | 151.20 | 732.38 | 20.7 | -3.08% [-9.94, 27.51] noise | -4.38% [-4.45, -3.98] faster | 19.75% [17.69, 21.43] slower |
| blake3/debug | llvm | 565.87 | 1245.65 | 4190.92 | 24.7 | | | |
| blake3/debug | zllvm | 494.01 | 608.58 | 4081.13 | 25.3 | -16.40% [-21.54, 9.42] noise | -2.60% [-2.66, -2.56] faster | 3.57% [-0.93, 6.05] noise |

## Sizes in bytes

All sides wrote identical objects for 42 of 42 programs and modes. Text is `__text`.

| program | side | object files | object text | executable | linked text |
|---|---|--:|--:|--:|--:|
| int_arith/debug | all | 17024 | 5472 | 35096 | 5472 |
| int_arith/release | all | 6104 | 4040 | 33736 | 4040 |
| fp_arith/debug | all | 15296 | 4540 | 34984 | 4540 |
| fp_arith/release | all | 5184 | 3260 | 33640 | 3260 |
| abi/debug | all | 39184 | 10920 | 38560 | 10920 |
| abi/release | all | 16112 | 10048 | 34856 | 10048 |
| control_flow/debug | all | 19008 | 5712 | 36504 | 5712 |
| control_flow/release | all | 8056 | 4748 | 34224 | 4748 |
| memory/debug | all | 28904 | 9800 | 53192 | 9800 |
| memory/release | all | 14784 | 9348 | 51128 | 9348 |
| link/debug | all | 17648 | 1912 | 53488 | 1944 |
| link/release | all | 6728 | 1240 | 51064 | 1256 |
| cxx/debug | all | 634464 | 60676 | 278576 | 60840 |
| cxx/release | all | 31384 | 15672 | 75256 | 15720 |
| threads/debug | all | 11344 | 1732 | 51784 | 1732 |
| threads/release | all | 4520 | 1592 | 50696 | 1592 |
| vec/debug | all | 20456 | 6584 | 35120 | 6584 |
| vec/release | all | 11528 | 7728 | 33720 | 7728 |
| errors/debug | all | 12312 | 1808 | 35544 | 1808 |
| errors/release | all | 4160 | 1368 | 34296 | 1368 |
| nbody/debug | all | 9352 | 2344 | 34568 | 2344 |
| nbody/release | all | 4416 | 2100 | 33704 | 2100 |
| perm/debug | all | 5576 | 1040 | 34048 | 1040 |
| perm/release | all | 2112 | 884 | 33704 | 884 |
| mandel/debug | all | 5728 | 948 | 34232 | 948 |
| mandel/release | all | 1392 | 388 | 33512 | 388 |
| sha256/debug | all | 11328 | 2824 | 34808 | 2824 |
| sha256/release | all | 4552 | 2456 | 33768 | 2456 |
| lz/debug | all | 11616 | 2424 | 34720 | 2424 |
| lz/release | all | 3992 | 1460 | 33824 | 1460 |
| interp/debug | all | 8328 | 1512 | 34488 | 1512 |
| interp/release | all | 2608 | 736 | 33784 | 736 |
| matmul/debug | all | 8624 | 1720 | 34520 | 1720 |
| matmul/release | all | 2744 | 1164 | 33624 | 1164 |
| sort/debug | all | 11696 | 3316 | 35024 | 3316 |
| sort/release | all | 3448 | 2016 | 33768 | 2016 |
| hashmap/debug | all | 10952 | 2756 | 35096 | 2756 |
| hashmap/release | all | 3944 | 1804 | 33944 | 1804 |
| containers/debug | all | 675728 | 62768 | 275240 | 62768 |
| containers/release | all | 26656 | 14880 | 57464 | 14880 |
| blake3/debug | all | 405672 | 159824 | 203512 | 159824 |
| blake3/release | all | 27064 | 19316 | 51512 | 19316 |

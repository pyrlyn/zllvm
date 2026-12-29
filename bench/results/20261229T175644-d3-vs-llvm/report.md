# Benchmark run 20261229T175644

`tools/bench.zig`, 7 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: startup,compile.
Commit `4c766ff39ea218cc9949e3972cc9ea5dd57a4635`; hashes, host and samples are in `raw.json`. Load 3.9 at the start, 3.9 at most, on 16 cores.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `llvm`

Geometric mean over the cases of (median of the side / median of `llvm`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| startup debug | zllvm | wall | 0.780 | 1 | 0 | 0 |
| startup debug | zllvm | instructions | 0.637 | 1 | 0 | 0 |
| startup debug | zllvm | peak memory | 0.989 | 0 | 1 | 0 |
| startup release | zllvm | wall | 0.436 | 1 | 0 | 0 |
| startup release | zllvm | instructions | 0.310 | 1 | 0 | 0 |
| startup release | zllvm | peak memory | 0.945 | 1 | 0 | 0 |
| compile debug | zllvm | wall | 0.841 | 20 | 1 | 0 |
| compile debug | zllvm | instructions | 0.768 | 21 | 0 | 0 |
| compile debug | zllvm | peak memory | 1.006 | 5 | 12 | 4 |
| compile release | zllvm | wall | 0.783 | 21 | 0 | 0 |
| compile release | zllvm | instructions | 0.708 | 21 | 0 | 0 |
| compile release | zllvm | peak memory | 0.935 | 18 | 3 | 0 |

## startup

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| empty/debug | llvm | 6.52 | 7.03 | 53.29 | 2.9 | | | |
| empty/debug | zllvm | 5.09 | 5.47 | 33.97 | 2.8 | -22.87% [-27.70, -18.38] faster | -36.32% [-36.42, -36.26] faster | -0.56% [-1.63, 0.55] noise |
| empty/release | llvm | 11.58 | 11.92 | 120.62 | 3.4 | | | |
| empty/release | zllvm | 5.05 | 5.30 | 37.38 | 3.2 | -55.40% [-56.35, -54.44] faster | -69.01% [-69.18, -68.88] faster | -5.94% [-6.36, -5.05] faster |

## compile

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| int_arith/debug | llvm | 10.34 | 11.85 | 100.52 | 5.2 | | | |
| int_arith/debug | zllvm | 8.76 | 10.22 | 78.68 | 5.2 | -15.92% [-17.83, -13.19] faster | -21.79% [-21.84, -21.71] faster | -1.20% [-2.45, 0.30] noise |
| int_arith/release | llvm | 44.85 | 47.69 | 531.09 | 7.2 | | | |
| int_arith/release | zllvm | 38.35 | 40.50 | 413.60 | 6.6 | -16.17% [-18.49, -14.19] faster | -22.14% [-22.16, -22.11] faster | -8.26% [-11.55, -4.30] faster |
| fp_arith/debug | llvm | 11.25 | 12.01 | 94.69 | 5.0 | | | |
| fp_arith/debug | zllvm | 8.68 | 10.72 | 72.73 | 5.0 | -16.47% [-19.93, -12.84] faster | -22.95% [-23.47, -22.74] faster | -0.31% [-2.15, 1.24] noise |
| fp_arith/release | llvm | 35.46 | 40.51 | 381.49 | 7.0 | | | |
| fp_arith/release | zllvm | 28.53 | 32.58 | 291.27 | 6.5 | -21.04% [-23.25, -15.46] faster | -23.72% [-23.80, -23.62] faster | -7.69% [-7.85, -4.33] faster |
| abi/debug | llvm | 23.92 | 25.46 | 220.36 | 5.7 | | | |
| abi/debug | zllvm | 20.60 | 21.38 | 174.63 | 5.6 | -13.88% [-15.75, -10.99] faster | -20.60% [-20.78, -20.54] faster | -1.37% [-1.64, 1.96] noise |
| abi/release | llvm | 101.85 | 108.22 | 1210.22 | 8.3 | | | |
| abi/release | zllvm | 85.21 | 95.99 | 1013.40 | 7.8 | -14.71% [-16.14, -8.51] faster | -16.23% [-16.36, -16.17] faster | -4.56% [-7.55, -4.14] faster |
| control_flow/debug | llvm | 11.36 | 11.66 | 101.86 | 5.0 | | | |
| control_flow/debug | zllvm | 9.33 | 10.01 | 79.78 | 5.2 | -15.69% [-18.05, -13.02] faster | -21.73% [-21.81, -21.48] faster | 1.84% [-2.77, 2.48] noise |
| control_flow/release | llvm | 45.81 | 49.64 | 465.06 | 8.3 | | | |
| control_flow/release | zllvm | 40.14 | 42.48 | 367.04 | 7.6 | -14.10% [-16.32, -12.98] faster | -21.11% [-21.16, -21.01] faster | -8.51% [-10.46, -6.57] faster |
| memory/debug | llvm | 13.71 | 14.48 | 131.05 | 6.3 | | | |
| memory/debug | zllvm | 12.16 | 13.06 | 108.08 | 6.3 | -12.64% [-13.00, -10.09] faster | -17.50% [-17.76, -17.45] faster | -0.49% [-2.24, 4.87] noise |
| memory/release | llvm | 108.28 | 113.35 | 1325.06 | 11.4 | | | |
| memory/release | zllvm | 97.35 | 104.62 | 1219.44 | 10.8 | -10.08% [-11.67, -9.13] faster | -7.97% [-8.25, -7.76] faster | -6.69% [-7.59, -4.16] faster |
| link/debug | llvm | 16.92 | 17.90 | 137.80 | 4.6 | | | |
| link/debug | zllvm | 14.04 | 15.10 | 95.96 | 4.3 | -16.42% [-19.89, -13.11] faster | -30.33% [-30.38, -30.03] faster | -3.46% [-6.51, -3.14] faster |
| link/release | llvm | 38.55 | 41.85 | 353.59 | 6.3 | | | |
| link/release | zllvm | 23.82 | 26.97 | 180.60 | 5.6 | -36.75% [-38.21, -35.79] faster | -48.93% [-48.98, -48.92] faster | -9.60% [-13.25, -7.84] faster |
| cxx/debug | llvm | 60.02 | 63.38 | 734.81 | 16.8 | | | |
| cxx/debug | zllvm | 55.99 | 59.86 | 675.76 | 19.7 | -7.63% [-8.80, -5.90] faster | -8.02% [-8.06, -7.95] faster | 17.32% [16.76, 18.80] slower |
| cxx/release | llvm | 197.80 | 209.04 | 2055.08 | 17.7 | | | |
| cxx/release | zllvm | 188.17 | 196.77 | 1831.67 | 17.8 | -6.67% [-9.82, -0.36] faster | -10.85% [-10.90, -10.81] faster | 0.09% [-2.64, 1.06] noise |
| threads/debug | llvm | 8.93 | 9.24 | 73.59 | 4.5 | | | |
| threads/debug | zllvm | 7.44 | 8.01 | 52.79 | 4.5 | -16.69% [-19.30, -12.48] faster | -28.22% [-28.77, -28.10] faster | 0.34% [-3.75, 0.35] noise |
| threads/release | llvm | 24.22 | 24.45 | 218.33 | 6.3 | | | |
| threads/release | zllvm | 16.41 | 17.40 | 131.37 | 5.8 | -31.19% [-31.83, -29.90] faster | -39.83% [-39.96, -39.71] faster | -7.98% [-11.41, -6.98] faster |
| vec/debug | llvm | 12.16 | 12.31 | 114.19 | 5.5 | | | |
| vec/debug | zllvm | 10.21 | 10.80 | 91.80 | 5.6 | -13.63% [-14.74, -12.64] faster | -19.57% [-19.73, -19.52] faster | -0.56% [-3.68, 1.98] noise |
| vec/release | llvm | 71.24 | 74.31 | 844.95 | 10.0 | | | |
| vec/release | zllvm | 63.55 | 65.25 | 738.50 | 9.5 | -11.54% [-12.77, -10.66] faster | -12.59% [-12.71, -12.52] faster | -5.44% [-6.92, -2.57] faster |
| errors/debug | llvm | 9.45 | 10.24 | 76.65 | 4.5 | | | |
| errors/debug | zllvm | 7.43 | 8.76 | 55.35 | 4.6 | -19.11% [-21.98, -16.40] faster | -27.89% [-27.95, -27.37] faster | 1.37% [0.34, 2.45] slower |
| errors/release | llvm | 23.47 | 24.37 | 212.51 | 6.2 | | | |
| errors/release | zllvm | 16.59 | 17.95 | 125.06 | 5.7 | -29.00% [-31.80, -25.99] faster | -41.14% [-41.18, -41.13] faster | -8.48% [-11.19, -6.57] faster |
| nbody/debug | llvm | 9.14 | 9.46 | 78.37 | 4.8 | | | |
| nbody/debug | zllvm | 7.70 | 8.22 | 57.40 | 4.6 | -17.01% [-18.75, -15.71] faster | -26.75% [-27.21, -26.71] faster | -3.27% [-7.00, 1.69] noise |
| nbody/release | llvm | 33.10 | 35.98 | 356.57 | 7.3 | | | |
| nbody/release | zllvm | 25.96 | 27.30 | 267.13 | 6.5 | -23.78% [-25.11, -18.10] faster | -25.07% [-25.10, -25.02] faster | -10.04% [-12.42, -8.40] faster |
| perm/debug | llvm | 7.94 | 9.88 | 67.36 | 4.5 | | | |
| perm/debug | zllvm | 6.75 | 7.61 | 46.71 | 4.4 | -18.54% [-21.44, -16.44] faster | -30.65% [-30.92, -30.43] faster | -2.09% [-5.17, -1.06] faster |
| perm/release | llvm | 25.88 | 26.80 | 227.83 | 6.5 | | | |
| perm/release | zllvm | 18.69 | 19.58 | 138.35 | 5.9 | -27.78% [-31.05, -25.45] faster | -39.24% [-39.30, -39.18] faster | -8.94% [-10.82, -8.47] faster |
| mandel/debug | llvm | 8.59 | 8.82 | 67.56 | 4.4 | | | |
| mandel/debug | zllvm | 6.97 | 7.27 | 46.86 | 4.3 | -20.78% [-24.53, -16.85] faster | -30.59% [-30.83, -30.44] faster | -3.53% [-4.59, -1.42] faster |
| mandel/release | llvm | 18.35 | 19.70 | 164.14 | 5.6 | | | |
| mandel/release | zllvm | 11.44 | 11.70 | 79.16 | 5.2 | -37.41% [-41.52, -36.47] faster | -51.77% [-51.94, -51.71] faster | -7.26% [-9.07, -5.26] faster |
| sha256/debug | llvm | 9.40 | 9.94 | 81.89 | 4.8 | | | |
| sha256/debug | zllvm | 7.64 | 9.34 | 60.62 | 4.7 | -19.47% [-20.03, -16.14] faster | -25.98% [-26.21, -25.90] faster | -2.62% [-3.86, -1.30] faster |
| sha256/release | llvm | 39.94 | 42.24 | 429.53 | 7.5 | | | |
| sha256/release | zllvm | 33.49 | 36.52 | 336.00 | 7.1 | -16.56% [-20.52, -12.55] faster | -21.80% [-21.83, -21.77] faster | -5.26% [-8.09, 0.00] noise |
| lz/debug | llvm | 9.36 | 10.67 | 80.19 | 4.8 | | | |
| lz/debug | zllvm | 7.50 | 8.47 | 58.81 | 4.7 | -18.06% [-21.14, -16.80] faster | -26.59% [-26.77, -26.40] faster | -1.32% [-4.23, 0.00] noise |
| lz/release | llvm | 29.72 | 31.50 | 261.92 | 6.9 | | | |
| lz/release | zllvm | 22.39 | 22.91 | 172.41 | 6.5 | -24.67% [-27.52, -23.07] faster | -34.19% [-34.21, -34.14] faster | -5.48% [-8.37, -4.12] faster |
| interp/debug | llvm | 8.86 | 10.94 | 72.86 | 4.6 | | | |
| interp/debug | zllvm | 7.11 | 7.53 | 52.01 | 4.6 | -19.76% [-22.41, -19.03] faster | -28.45% [-28.88, -28.42] faster | -3.63% [-4.28, 0.68] noise |
| interp/release | llvm | 18.74 | 20.29 | 177.14 | 6.1 | | | |
| interp/release | zllvm | 12.20 | 14.44 | 91.63 | 5.7 | -36.67% [-38.69, -31.70] faster | -48.26% [-48.37, -48.22] faster | -7.69% [-8.84, -6.90] faster |
| matmul/debug | llvm | 8.18 | 8.94 | 73.10 | 4.6 | | | |
| matmul/debug | zllvm | 6.85 | 7.44 | 52.14 | 4.5 | -16.19% [-18.73, -15.95] faster | -28.91% [-28.92, -28.61] faster | -1.35% [-4.33, 0.69] noise |
| matmul/release | llvm | 24.51 | 25.41 | 238.71 | 6.6 | | | |
| matmul/release | zllvm | 17.86 | 18.89 | 150.51 | 6.0 | -27.90% [-28.97, -25.43] faster | -36.97% [-37.05, -36.92] faster | -8.94% [-11.89, -7.82] faster |
| sort/debug | llvm | 9.62 | 10.05 | 85.74 | 4.8 | | | |
| sort/debug | zllvm | 7.76 | 8.71 | 64.34 | 4.7 | -17.45% [-19.31, -14.79] faster | -25.03% [-25.13, -24.78] faster | -1.31% [-3.24, 0.65] noise |
| sort/release | llvm | 37.42 | 39.46 | 351.64 | 7.1 | | | |
| sort/release | zllvm | 30.06 | 33.29 | 255.13 | 6.7 | -19.32% [-19.69, -18.55] faster | -27.44% [-27.51, -27.37] faster | -6.15% [-7.96, -4.88] faster |
| hashmap/debug | llvm | 9.46 | 10.49 | 81.33 | 4.8 | | | |
| hashmap/debug | zllvm | 7.83 | 8.37 | 60.14 | 4.7 | -17.27% [-18.19, -15.60] faster | -26.08% [-26.18, -25.90] faster | -2.26% [-4.79, -1.68] faster |
| hashmap/release | llvm | 33.21 | 34.21 | 297.64 | 7.2 | | | |
| hashmap/release | zllvm | 25.65 | 28.73 | 207.67 | 6.8 | -22.18% [-22.78, -19.83] faster | -30.23% [-30.25, -30.18] faster | -6.06% [-9.77, -4.20] faster |
| containers/debug | llvm | 62.76 | 68.09 | 758.16 | 16.9 | | | |
| containers/debug | zllvm | 58.01 | 62.83 | 698.11 | 19.8 | -7.79% [-9.80, -6.60] faster | -7.92% [-7.99, -7.88] faster | 16.82% [15.53, 18.14] slower |
| containers/release | llvm | 193.86 | 204.40 | 1968.79 | 17.8 | | | |
| containers/release | zllvm | 181.25 | 196.91 | 1762.36 | 17.8 | -5.26% [-7.89, -2.20] faster | -10.49% [-10.53, -10.43] faster | -0.18% [-2.80, 1.69] noise |
| blake3/debug | llvm | 328.48 | 343.61 | 4172.69 | 23.5 | | | |
| blake3/debug | zllvm | 317.42 | 322.70 | 4020.46 | 23.9 | -2.20% [-9.13, 0.80] noise | -3.64% [-3.66, -3.63] faster | 1.46% [0.60, 2.21] slower |
| blake3/release | llvm | 241.09 | 250.09 | 2825.34 | 9.8 | | | |
| blake3/release | zllvm | 204.28 | 211.91 | 2363.65 | 9.5 | -15.22% [-15.87, -11.93] faster | -16.33% [-16.38, -16.32] faster | -4.87% [-8.16, -2.41] faster |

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
| cxx/debug | all | 634464 | 60676 | 278592 | 60840 |
| cxx/release | all | 31384 | 15672 | 75256 | 15720 |
| threads/debug | all | 11344 | 1732 | 51784 | 1732 |
| threads/release | all | 4520 | 1592 | 50696 | 1592 |
| vec/debug | all | 20456 | 6584 | 35136 | 6584 |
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
| matmul/debug | all | 8624 | 1720 | 34536 | 1720 |
| matmul/release | all | 2744 | 1164 | 33624 | 1164 |
| sort/debug | all | 11696 | 3316 | 35024 | 3316 |
| sort/release | all | 3448 | 2016 | 33768 | 2016 |
| hashmap/debug | all | 10952 | 2756 | 35096 | 2756 |
| hashmap/release | all | 3944 | 1804 | 33944 | 1804 |
| containers/debug | all | 675728 | 62768 | 275240 | 62768 |
| containers/release | all | 26656 | 14880 | 57464 | 14880 |
| blake3/debug | all | 405672 | 159824 | 203528 | 159824 |
| blake3/release | all | 27064 | 19316 | 51512 | 19316 |

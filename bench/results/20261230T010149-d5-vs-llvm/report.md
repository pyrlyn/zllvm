# Benchmark run 20261230T010149

`tools/bench.zig`, 5 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: startup,compile.
Commit `2913ddb881495013f3c0a555bfdf5823a35ffbc9`; hashes, host and samples are in `raw.json`. Load 29.2 at the start, 29.2 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `llvm`

Geometric mean over the cases of (median of the side / median of `llvm`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| startup debug | zllvm | wall | 0.862 | 0 | 1 | 0 |
| startup debug | zllvm | instructions | 0.595 | 1 | 0 | 0 |
| startup debug | zllvm | peak memory | 1.034 | 0 | 1 | 0 |
| startup release | zllvm | wall | 0.387 | 1 | 0 | 0 |
| startup release | zllvm | instructions | 0.288 | 1 | 0 | 0 |
| startup release | zllvm | peak memory | 0.958 | 1 | 0 | 0 |
| compile debug | zllvm | wall | 0.756 | 24 | 0 | 0 |
| compile debug | zllvm | instructions | 0.648 | 24 | 0 | 0 |
| compile debug | zllvm | peak memory | 0.977 | 16 | 5 | 3 |
| compile release | zllvm | wall | 0.653 | 24 | 0 | 0 |
| compile release | zllvm | instructions | 0.579 | 24 | 0 | 0 |
| compile release | zllvm | peak memory | 0.935 | 20 | 3 | 1 |

## startup

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| empty/debug | llvm | 6.01 | 6.63 | 53.63 | 2.8 | | | |
| empty/debug | zllvm | 5.18 | 5.69 | 31.90 | 2.9 | -13.31% [-29.03, 1.11] noise | -40.42% [-40.95, -38.63] faster | 1.09% [-3.80, 4.49] noise |
| empty/release | llvm | 12.11 | 13.13 | 120.81 | 3.4 | | | |
| empty/release | zllvm | 4.68 | 4.80 | 34.75 | 3.2 | -61.02% [-63.67, -60.01] faster | -71.21% [-71.41, -71.18] faster | -4.61% [-8.80, -2.36] faster |

## compile

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| int_arith/debug | llvm | 10.19 | 10.53 | 100.48 | 5.1 | | | |
| int_arith/debug | zllvm | 7.71 | 7.99 | 65.05 | 5.0 | -24.50% [-26.58, -22.64] faster | -35.30% [-35.36, -34.97] faster | -1.23% [-3.07, -0.61] faster |
| int_arith/release | llvm | 43.43 | 45.16 | 531.15 | 7.2 | | | |
| int_arith/release | zllvm | 26.52 | 26.94 | 313.35 | 6.4 | -39.03% [-40.53, -38.27] faster | -41.03% [-41.04, -40.93] faster | -11.45% [-14.60, -6.70] faster |
| fp_arith/debug | llvm | 10.19 | 10.75 | 94.80 | 5.0 | | | |
| fp_arith/debug | zllvm | 7.96 | 8.50 | 61.04 | 4.8 | -20.58% [-23.72, -19.17] faster | -35.61% [-36.06, -35.33] faster | -4.37% [-6.40, -2.52] faster |
| fp_arith/release | llvm | 35.17 | 36.25 | 381.54 | 6.9 | | | |
| fp_arith/release | zllvm | 22.20 | 23.38 | 225.22 | 6.2 | -36.32% [-38.57, -35.33] faster | -40.96% [-41.05, -40.93] faster | -8.94% [-12.16, -8.13] faster |
| abi/debug | llvm | 22.71 | 23.42 | 219.69 | 5.6 | | | |
| abi/debug | zllvm | 17.48 | 17.52 | 143.09 | 5.4 | -24.72% [-25.28, -22.45] faster | -35.03% [-35.11, -34.63] faster | -3.90% [-6.72, -2.54] faster |
| abi/release | llvm | 102.83 | 106.41 | 1210.72 | 8.4 | | | |
| abi/release | zllvm | 67.46 | 72.34 | 787.48 | 7.6 | -33.63% [-34.40, -31.92] faster | -34.94% [-35.00, -34.84] faster | -8.78% [-10.38, -7.92] faster |
| control_flow/debug | llvm | 11.19 | 11.42 | 101.69 | 5.0 | | | |
| control_flow/debug | zllvm | 8.48 | 8.57 | 65.77 | 5.0 | -23.89% [-25.24, -22.00] faster | -35.21% [-35.51, -34.96] faster | -2.17% [-4.52, 0.63] noise |
| control_flow/release | llvm | 49.13 | 50.84 | 465.04 | 8.3 | | | |
| control_flow/release | zllvm | 31.82 | 34.91 | 282.88 | 7.7 | -33.26% [-35.23, -29.21] faster | -39.16% [-39.23, -39.09] faster | -7.53% [-12.81, -5.87] faster |
| memory/debug | llvm | 13.61 | 14.27 | 130.80 | 6.2 | | | |
| memory/debug | zllvm | 10.37 | 10.38 | 86.46 | 6.0 | -23.76% [-27.70, -20.27] faster | -33.79% [-34.12, -33.67] faster | -4.05% [-5.54, -0.77] faster |
| memory/release | llvm | 106.76 | 106.95 | 1323.19 | 11.2 | | | |
| memory/release | zllvm | 72.49 | 76.95 | 926.39 | 10.8 | -30.09% [-32.24, -27.43] faster | -30.13% [-30.18, -29.87] faster | -5.70% [-7.80, -3.21] faster |
| link/debug | llvm | 15.61 | 16.24 | 138.25 | 4.5 | | | |
| link/debug | zllvm | 12.11 | 13.26 | 85.50 | 4.4 | -23.42% [-27.80, -10.82] faster | -38.17% [-38.32, -38.06] faster | -2.42% [-3.77, -1.76] faster |
| link/release | llvm | 38.27 | 39.51 | 354.03 | 6.3 | | | |
| link/release | zllvm | 20.78 | 21.68 | 153.42 | 5.5 | -45.79% [-47.60, -42.78] faster | -56.70% [-56.84, -56.59] faster | -11.49% [-16.54, -10.13] faster |
| cxx/debug | llvm | 58.90 | 63.81 | 728.88 | 16.8 | | | |
| cxx/debug | zllvm | 39.88 | 43.27 | 476.49 | 17.3 | -32.27% [-32.46, -31.34] faster | -34.70% [-34.76, -34.55] faster | 2.88% [2.06, 3.72] slower |
| cxx/release | llvm | 199.00 | 211.12 | 2053.97 | 17.7 | | | |
| cxx/release | zllvm | 142.03 | 151.28 | 1379.77 | 16.8 | -28.21% [-32.71, -24.14] faster | -32.83% [-32.91, -32.74] faster | -4.80% [-8.20, -2.50] faster |
| threads/debug | llvm | 9.19 | 9.49 | 73.92 | 4.6 | | | |
| threads/debug | zllvm | 6.75 | 6.83 | 46.14 | 4.4 | -25.58% [-29.77, -16.71] faster | -37.70% [-37.72, -36.44] faster | -3.75% [-6.08, -3.04] faster |
| threads/release | llvm | 23.76 | 24.28 | 218.59 | 6.3 | | | |
| threads/release | zllvm | 14.10 | 14.84 | 108.31 | 5.5 | -41.05% [-42.03, -38.16] faster | -50.45% [-50.55, -50.27] faster | -12.97% [-16.00, -11.53] faster |
| vec/debug | llvm | 12.06 | 13.01 | 114.25 | 5.5 | | | |
| vec/debug | zllvm | 9.19 | 9.28 | 75.62 | 5.3 | -24.29% [-29.50, -21.30] faster | -33.78% [-33.93, -33.59] faster | -2.95% [-4.58, -1.16] faster |
| vec/release | llvm | 68.18 | 72.83 | 845.08 | 10.0 | | | |
| vec/release | zllvm | 46.07 | 49.22 | 556.88 | 9.4 | -32.65% [-33.87, -30.93] faster | -34.10% [-34.12, -34.08] faster | -6.09% [-6.24, -5.02] faster |
| errors/debug | llvm | 8.88 | 9.57 | 76.78 | 4.6 | | | |
| errors/debug | zllvm | 6.84 | 7.10 | 47.97 | 4.5 | -24.41% [-28.95, -18.16] faster | -37.49% [-37.71, -37.49] faster | -3.07% [-4.97, -1.38] faster |
| errors/release | llvm | 23.51 | 29.23 | 212.81 | 6.3 | | | |
| errors/release | zllvm | 13.94 | 14.61 | 103.36 | 5.6 | -40.73% [-53.51, -39.07] faster | -51.42% [-51.56, -51.37] faster | -11.00% [-15.71, -10.33] faster |
| nbody/debug | llvm | 8.77 | 9.33 | 78.78 | 4.7 | | | |
| nbody/debug | zllvm | 6.64 | 7.06 | 50.07 | 4.5 | -25.71% [-27.56, -18.89] faster | -36.50% [-36.96, -36.16] faster | -5.84% [-9.60, -3.00] faster |
| nbody/release | llvm | 32.91 | 33.98 | 356.59 | 7.1 | | | |
| nbody/release | zllvm | 21.13 | 22.21 | 219.40 | 6.3 | -35.44% [-36.34, -32.51] faster | -38.48% [-38.56, -38.39] faster | -11.01% [-15.69, -7.40] faster |
| perm/debug | llvm | 8.10 | 10.37 | 67.47 | 4.4 | | | |
| perm/debug | zllvm | 6.27 | 7.46 | 41.67 | 4.4 | -22.03% [-28.76, -17.76] faster | -38.26% [-38.77, -37.80] faster | -1.75% [-6.78, 0.00] noise |
| perm/release | llvm | 25.75 | 35.36 | 227.91 | 6.4 | | | |
| perm/release | zllvm | 16.15 | 27.07 | 114.16 | 5.7 | -34.60% [-40.86, -20.91] faster | -49.94% [-50.04, -49.87] faster | -10.17% [-14.67, -10.07] faster |
| mandel/debug | llvm | 7.87 | 9.26 | 67.57 | 4.4 | | | |
| mandel/debug | zllvm | 6.24 | 7.38 | 41.94 | 4.0 | -22.86% [-25.51, -10.65] faster | -38.21% [-38.74, -37.77] faster | -7.55% [-9.82, -4.22] faster |
| mandel/release | llvm | 18.11 | 18.95 | 164.22 | 5.6 | | | |
| mandel/release | zllvm | 10.47 | 10.75 | 69.88 | 5.0 | -43.44% [-45.47, -41.47] faster | -57.46% [-57.57, -57.43] faster | -10.56% [-14.04, -9.27] faster |
| sha256/debug | llvm | 9.31 | 9.85 | 81.91 | 4.8 | | | |
| sha256/debug | zllvm | 7.02 | 7.44 | 51.94 | 4.6 | -25.18% [-29.12, -19.10] faster | -36.59% [-36.74, -36.50] faster | -2.00% [-6.67, -1.66] faster |
| sha256/release | llvm | 40.21 | 42.72 | 429.25 | 7.5 | | | |
| sha256/release | zllvm | 27.58 | 28.62 | 262.27 | 7.1 | -32.87% [-33.93, -30.56] faster | -38.93% [-38.96, -38.86] faster | -5.82% [-6.03, -4.44] faster |
| lz/debug | llvm | 9.12 | 9.33 | 80.36 | 4.8 | | | |
| lz/debug | zllvm | 6.95 | 7.69 | 50.75 | 4.7 | -22.34% [-27.51, -17.10] faster | -36.94% [-37.23, -36.70] faster | -3.87% [-5.13, -2.27] faster |
| lz/release | llvm | 29.71 | 30.65 | 262.13 | 6.8 | | | |
| lz/release | zllvm | 20.15 | 20.76 | 136.79 | 6.3 | -34.43% [-38.52, -29.59] faster | -47.87% [-47.96, -47.67] faster | -7.82% [-12.16, -6.90] faster |
| interp/debug | llvm | 8.44 | 9.41 | 73.17 | 4.6 | | | |
| interp/debug | zllvm | 6.48 | 7.46 | 45.84 | 4.5 | -23.26% [-26.02, -20.28] faster | -37.37% [-37.55, -37.24] faster | -2.39% [-8.84, -0.34] faster |
| interp/release | llvm | 19.29 | 19.66 | 177.34 | 6.1 | | | |
| interp/release | zllvm | 11.31 | 11.73 | 77.23 | 5.5 | -41.38% [-45.27, -40.14] faster | -56.45% [-56.58, -56.11] faster | -11.00% [-14.47, -10.18] faster |
| matmul/debug | llvm | 8.56 | 8.62 | 73.18 | 4.6 | | | |
| matmul/debug | zllvm | 6.51 | 6.75 | 45.93 | 4.2 | -24.59% [-25.29, -20.81] faster | -37.18% [-37.99, -36.93] faster | -9.18% [-10.17, 0.70] noise |
| matmul/release | llvm | 25.38 | 25.70 | 238.84 | 6.5 | | | |
| matmul/release | zllvm | 15.32 | 16.21 | 121.78 | 5.9 | -39.11% [-40.28, -36.17] faster | -48.99% [-49.11, -48.96] faster | -9.13% [-14.66, -8.37] faster |
| sort/debug | llvm | 9.40 | 9.69 | 85.86 | 4.8 | | | |
| sort/debug | zllvm | 7.19 | 7.54 | 54.59 | 4.6 | -22.98% [-27.82, -19.44] faster | -36.45% [-36.77, -36.19] faster | -2.90% [-5.47, -0.68] faster |
| sort/release | llvm | 37.82 | 38.55 | 351.86 | 7.1 | | | |
| sort/release | zllvm | 25.22 | 26.91 | 199.89 | 6.5 | -32.63% [-34.21, -29.61] faster | -43.15% [-43.23, -42.90] faster | -10.11% [-12.17, -6.43] faster |
| hashmap/debug | llvm | 9.76 | 10.05 | 81.64 | 4.8 | | | |
| hashmap/debug | zllvm | 7.17 | 7.82 | 51.61 | 4.7 | -24.72% [-27.48, -21.62] faster | -36.82% [-37.33, -36.56] faster | -2.63% [-10.93, -1.00] faster |
| hashmap/release | llvm | 33.61 | 34.11 | 297.76 | 7.1 | | | |
| hashmap/release | zllvm | 21.51 | 22.62 | 167.13 | 6.5 | -35.63% [-36.23, -31.67] faster | -43.85% [-44.00, -43.60] faster | -9.17% [-13.73, -8.37] faster |
| containers/debug | llvm | 61.49 | 66.59 | 753.38 | 17.0 | | | |
| containers/debug | zllvm | 41.52 | 43.62 | 490.43 | 17.6 | -31.81% [-35.12, -31.49] faster | -34.87% [-34.94, -34.81] faster | 3.96% [2.85, 4.83] slower |
| containers/release | llvm | 191.85 | 208.01 | 1968.33 | 17.7 | | | |
| containers/release | zllvm | 140.78 | 143.24 | 1309.07 | 17.0 | -28.34% [-31.80, -25.35] faster | -33.49% [-33.52, -33.43] faster | -3.71% [-5.82, -2.33] faster |
| blake3/debug | llvm | 315.41 | 345.19 | 4169.01 | 23.5 | | | |
| blake3/debug | zllvm | 279.27 | 306.11 | 2720.57 | 23.2 | -10.14% [-19.17, -7.12] faster | -34.74% [-34.76, -34.69] faster | -1.59% [-8.23, -0.14] faster |
| blake3/release | llvm | 230.62 | 250.48 | 2823.99 | 9.7 | | | |
| blake3/release | zllvm | 153.16 | 165.50 | 1851.95 | 9.2 | -33.61% [-37.93, -29.97] faster | -34.45% [-34.51, -34.40] faster | -5.92% [-8.24, 0.96] noise |
| zig_lang/debug | llvm | 726.26 | 737.61 | 8920.49 | 125.3 | | | |
| zig_lang/debug | zllvm | 525.49 | 542.80 | 6415.96 | 128.4 | -27.75% [-29.19, -22.26] faster | -28.05% [-28.10, -28.00] faster | 2.39% [-0.27, 5.28] noise |
| zig_lang/release | llvm | 4109.99 | 4136.38 | 43089.83 | 171.3 | | | |
| zig_lang/release | zllvm | 3148.63 | 3158.69 | 30460.69 | 185.3 | -23.88% [-24.19, -22.44] faster | -29.31% [-29.31, -29.30] faster | 7.78% [-6.74, 11.36] noise |
| zig_collections/debug | llvm | 725.36 | 729.38 | 8958.64 | 125.1 | | | |
| zig_collections/debug | zllvm | 532.28 | 539.21 | 6450.54 | 128.1 | -26.74% [-27.48, -23.78] faster | -27.97% [-28.06, -27.94] faster | 2.46% [2.12, 7.75] slower |
| zig_collections/release | llvm | 4214.90 | 4238.56 | 44599.97 | 175.8 | | | |
| zig_collections/release | zllvm | 3255.22 | 3268.25 | 31611.61 | 194.9 | -22.91% [-23.33, -22.39] faster | -29.11% [-29.17, -29.09] faster | 7.30% [-1.12, 11.59] noise |
| zig_parser/debug | llvm | 808.73 | 825.03 | 9999.68 | 137.6 | | | |
| zig_parser/debug | zllvm | 591.22 | 594.65 | 7206.78 | 138.3 | -26.90% [-29.03, -26.11] faster | -27.93% [-27.94, -27.83] faster | 0.72% [-0.43, 2.13] noise |
| zig_parser/release | llvm | 4782.25 | 4894.12 | 48115.35 | 199.3 | | | |
| zig_parser/release | zllvm | 3567.54 | 3589.97 | 34100.32 | 221.2 | -24.86% [-27.60, -22.88] faster | -29.12% [-29.16, -29.11] faster | 10.13% [8.13, 13.35] slower |

## Sizes in bytes

All sides wrote identical objects for 48 of 48 programs and modes. Text is `__text`.

| program | side | object files | object text | executable | linked text |
|---|---|--:|--:|--:|--:|
| int_arith/debug | all | 17024 | 5472 | 35096 | 5472 |
| int_arith/release | all | 6104 | 4040 | 33736 | 4040 |
| fp_arith/debug | all | 15296 | 4540 | 34968 | 4540 |
| fp_arith/release | all | 5184 | 3260 | 33640 | 3260 |
| abi/debug | all | 39184 | 10920 | 38544 | 10920 |
| abi/release | all | 16112 | 10048 | 34856 | 10048 |
| control_flow/debug | all | 19008 | 5712 | 36504 | 5712 |
| control_flow/release | all | 8056 | 4748 | 34224 | 4748 |
| memory/debug | all | 28904 | 9800 | 53176 | 9800 |
| memory/release | all | 14784 | 9348 | 51128 | 9348 |
| link/debug | all | 17648 | 1912 | 53472 | 1944 |
| link/release | all | 6728 | 1240 | 51064 | 1256 |
| cxx/debug | all | 634464 | 60676 | 278576 | 60840 |
| cxx/release | all | 31384 | 15672 | 75256 | 15720 |
| threads/debug | all | 11344 | 1732 | 51768 | 1732 |
| threads/release | all | 4520 | 1592 | 50696 | 1592 |
| vec/debug | all | 20456 | 6584 | 35120 | 6584 |
| vec/release | all | 11528 | 7728 | 33720 | 7728 |
| errors/debug | all | 12312 | 1808 | 35528 | 1808 |
| errors/release | all | 4160 | 1368 | 34296 | 1368 |
| nbody/debug | all | 9352 | 2344 | 34568 | 2344 |
| nbody/release | all | 4416 | 2100 | 33704 | 2100 |
| perm/debug | all | 5576 | 1040 | 34032 | 1040 |
| perm/release | all | 2112 | 884 | 33704 | 884 |
| mandel/debug | all | 5728 | 948 | 34216 | 948 |
| mandel/release | all | 1392 | 388 | 33512 | 388 |
| sha256/debug | all | 11328 | 2824 | 34792 | 2824 |
| sha256/release | all | 4552 | 2456 | 33768 | 2456 |
| lz/debug | all | 11616 | 2424 | 34704 | 2424 |
| lz/release | all | 3992 | 1460 | 33824 | 1460 |
| interp/debug | all | 8328 | 1512 | 34488 | 1512 |
| interp/release | all | 2608 | 736 | 33784 | 736 |
| matmul/debug | all | 8624 | 1720 | 34520 | 1720 |
| matmul/release | all | 2744 | 1164 | 33624 | 1164 |
| sort/debug | all | 11696 | 3316 | 35024 | 3316 |
| sort/release | all | 3448 | 2016 | 33768 | 2016 |
| hashmap/debug | all | 10952 | 2756 | 35080 | 2756 |
| hashmap/release | all | 3944 | 1804 | 33944 | 1804 |
| containers/debug | all | 675728 | 62768 | 275240 | 62768 |
| containers/release | all | 26656 | 14880 | 57464 | 14880 |
| blake3/debug | all | 405672 | 159824 | 203480 | 159824 |
| blake3/release | all | 27064 | 19316 | 51512 | 19316 |
| zig_lang/debug | all | 3790096 | 1287920 | 2269864 | 1422460 |
| zig_lang/release | all | 2283776 | 261136 | 729704 | 396132 |
| zig_collections/debug | all | 3771072 | 1297364 | 2252768 | 1431904 |
| zig_collections/release | all | 2319120 | 260868 | 710672 | 395864 |
| zig_parser/debug | all | 4158400 | 1471620 | 2477688 | 1606160 |
| zig_parser/release | all | 2776776 | 304676 | 769016 | 439736 |

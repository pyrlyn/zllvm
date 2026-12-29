# Benchmark run 20261229T131058

`tools/bench.zig`, 7 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: startup,compile,stages.
Commit `7585f6078fdeaef6f882a801353943f858ea1bc6`; hashes, host and samples are in `raw.json`. Load 9.6 at the start, 9.6 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `llvm`

Geometric mean over the cases of (median of the side / median of `llvm`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| startup debug | zllvm | wall | 2.190 | 0 | 0 | 1 |
| startup debug | zllvm | instructions | 2.497 | 0 | 0 | 1 |
| startup debug | zllvm | peak memory | 3.477 | 0 | 0 | 1 |
| startup release | zllvm | wall | 1.214 | 0 | 0 | 1 |
| startup release | zllvm | instructions | 1.136 | 0 | 0 | 1 |
| startup release | zllvm | peak memory | 2.871 | 0 | 0 | 1 |
| compile debug | zllvm | wall | 1.709 | 0 | 0 | 21 |
| compile debug | zllvm | instructions | 1.824 | 0 | 0 | 21 |
| compile debug | zllvm | peak memory | 1.854 | 0 | 0 | 21 |
| compile release | zllvm | wall | 1.066 | 0 | 5 | 16 |
| compile release | zllvm | instructions | 1.051 | 0 | 0 | 21 |
| compile release | zllvm | peak memory | 1.323 | 0 | 2 | 19 |

## startup

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| empty/debug | llvm | 6.86 | 7.05 | 53.62 | 2.8 | | | |
| empty/debug | zllvm | 15.02 | 48.14 | 133.88 | 9.8 | 117.15% [112.34, 125.45] slower | 149.71% [149.42, 150.70] slower | 247.74% [238.89, 249.69] slower |
| empty/release | llvm | 12.49 | 13.05 | 120.69 | 3.4 | | | |
| empty/release | zllvm | 15.17 | 15.88 | 137.15 | 9.8 | 21.39% [14.28, 27.38] slower | 13.64% [13.56, 13.84] slower | 187.13% [187.13, 188.92] slower |

## compile

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| int_arith/debug | llvm | 10.79 | 12.17 | 100.64 | 5.1 | | | |
| int_arith/debug | zllvm | 19.21 | 22.87 | 183.51 | 9.8 | 72.56% [69.26, 78.81] slower | 82.33% [82.15, 82.65] slower | 92.02% [87.42, 92.61] slower |
| int_arith/release | llvm | 46.25 | 52.45 | 531.37 | 7.0 | | | |
| int_arith/release | zllvm | 47.00 | 51.81 | 548.29 | 9.8 | 1.61% [-0.08, 4.30] noise | 3.15% [3.13, 3.27] slower | 38.80% [35.79, 42.27] slower |
| fp_arith/debug | llvm | 10.84 | 11.51 | 94.63 | 5.0 | | | |
| fp_arith/debug | zllvm | 19.42 | 23.94 | 177.16 | 9.8 | 76.94% [69.82, 83.48] slower | 87.17% [86.56, 87.35] slower | 95.01% [91.43, 96.85] slower |
| fp_arith/release | llvm | 36.98 | 57.33 | 381.79 | 6.9 | | | |
| fp_arith/release | zllvm | 38.81 | 47.35 | 398.86 | 9.8 | 5.13% [1.71, 8.09] slower | 4.41% [4.37, 4.52] slower | 41.31% [40.67, 42.27] slower |
| abi/debug | llvm | 24.27 | 37.50 | 219.89 | 5.5 | | | |
| abi/debug | zllvm | 41.95 | 44.11 | 387.21 | 9.8 | 64.14% [59.14, 77.83] slower | 75.91% [75.75, 76.26] slower | 76.33% [71.97, 77.33] slower |
| abi/release | llvm | 105.49 | 113.52 | 1210.81 | 8.3 | | | |
| abi/release | zllvm | 109.60 | 117.52 | 1245.39 | 9.8 | 3.68% [1.15, 5.26] slower | 2.86% [2.83, 2.89] slower | 18.34% [17.01, 19.01] slower |
| control_flow/debug | llvm | 11.20 | 12.33 | 101.82 | 5.2 | | | |
| control_flow/debug | zllvm | 19.03 | 20.75 | 184.22 | 9.8 | 66.40% [65.37, 74.65] slower | 81.07% [80.65, 81.28] slower | 88.55% [87.42, 92.61] slower |
| control_flow/release | llvm | 48.45 | 49.81 | 465.34 | 8.3 | | | |
| control_flow/release | zllvm | 50.19 | 52.84 | 483.16 | 9.8 | 3.47% [1.48, 5.93] slower | 3.83% [3.82, 3.94] slower | 17.23% [17.01, 18.34] slower |
| memory/debug | llvm | 14.21 | 20.23 | 130.62 | 6.1 | | | |
| memory/debug | zllvm | 22.16 | 24.09 | 215.61 | 9.8 | 54.85% [51.57, 64.39] slower | 65.05% [64.92, 65.18] slower | 59.28% [56.11, 60.51] slower |
| memory/release | llvm | 109.56 | 131.50 | 1323.80 | 11.3 | | | |
| memory/release | zllvm | 116.77 | 132.46 | 1343.06 | 11.8 | 3.40% [0.91, 4.05] slower | 1.48% [1.04, 1.58] slower | 5.00% [2.30, 5.87] slower |
| link/debug | llvm | 17.17 | 19.04 | 137.91 | 4.6 | | | |
| link/debug | zllvm | 34.72 | 41.30 | 299.39 | 9.8 | 99.24% [88.33, 102.23] slower | 117.06% [116.45, 117.25] slower | 114.37% [112.19, 115.11] slower |
| link/release | llvm | 39.66 | 41.52 | 353.91 | 6.3 | | | |
| link/release | zllvm | 46.76 | 72.53 | 387.01 | 9.8 | 14.21% [9.61, 17.69] slower | 9.34% [9.29, 9.47] slower | 56.50% [54.18, 56.89] slower |
| cxx/debug | llvm | 62.38 | 67.44 | 729.18 | 16.9 | | | |
| cxx/debug | zllvm | 77.87 | 79.56 | 852.41 | 20.5 | 20.04% [18.57, 20.47] slower | 16.91% [16.86, 17.01] slower | 21.67% [21.07, 22.43] slower |
| cxx/release | llvm | 216.09 | 230.93 | 2055.61 | 18.1 | | | |
| cxx/release | zllvm | 208.69 | 232.05 | 2080.33 | 18.6 | 1.26% [-5.45, 5.31] noise | 1.24% [1.21, 1.26] slower | 2.50% [1.35, 6.96] slower |
| threads/debug | llvm | 9.65 | 13.23 | 74.02 | 4.5 | | | |
| threads/debug | zllvm | 18.06 | 23.02 | 154.95 | 9.8 | 87.35% [72.04, 91.26] slower | 109.56% [108.96, 110.01] slower | 118.11% [111.48, 118.87] slower |
| threads/release | llvm | 24.74 | 38.08 | 218.53 | 6.3 | | | |
| threads/release | zllvm | 27.83 | 28.08 | 234.95 | 9.8 | 9.27% [7.61, 11.16] slower | 7.54% [7.46, 7.63] slower | 55.33% [53.80, 56.50] slower |
| vec/debug | llvm | 12.65 | 13.41 | 114.24 | 5.6 | | | |
| vec/debug | zllvm | 21.25 | 21.61 | 197.18 | 9.8 | 64.69% [59.86, 71.93] slower | 72.74% [72.25, 72.91] slower | 74.86% [74.37, 81.44] slower |
| vec/release | llvm | 76.09 | 85.49 | 845.22 | 10.1 | | | |
| vec/release | zllvm | 74.79 | 81.36 | 862.54 | 10.0 | 2.87% [-5.68, 4.92] noise | 2.05% [1.99, 2.09] slower | 1.39% [-1.99, 4.95] noise |
| errors/debug | llvm | 9.57 | 9.96 | 76.84 | 4.6 | | | |
| errors/debug | zllvm | 17.90 | 19.83 | 157.98 | 9.8 | 86.95% [83.68, 93.12] slower | 105.10% [103.65, 106.16] slower | 111.48% [111.48, 112.19] slower |
| errors/release | llvm | 24.21 | 28.46 | 212.77 | 6.2 | | | |
| errors/release | zllvm | 27.20 | 29.54 | 229.68 | 9.8 | 12.36% [7.61, 15.60] slower | 7.83% [7.68, 8.01] slower | 57.68% [55.72, 58.48] slower |
| nbody/debug | llvm | 9.51 | 10.57 | 78.81 | 4.8 | | | |
| nbody/debug | zllvm | 17.64 | 18.86 | 159.88 | 9.8 | 82.70% [79.26, 89.71] slower | 103.02% [102.72, 103.61] slower | 105.57% [103.24, 108.66] slower |
| nbody/release | llvm | 35.84 | 49.35 | 356.62 | 7.0 | | | |
| nbody/release | zllvm | 37.38 | 39.97 | 373.22 | 9.8 | 8.04% [1.79, 9.84] slower | 4.65% [4.55, 4.72] slower | 39.11% [36.38, 39.73] slower |
| perm/debug | llvm | 8.66 | 8.83 | 67.24 | 4.4 | | | |
| perm/debug | zllvm | 16.83 | 18.08 | 147.93 | 9.8 | 95.70% [93.12, 100.61] slower | 119.78% [119.22, 120.91] slower | 124.36% [121.19, 125.17] slower |
| perm/release | llvm | 26.44 | 28.98 | 227.79 | 6.4 | | | |
| perm/release | zllvm | 29.82 | 32.09 | 244.45 | 9.8 | 11.99% [9.90, 15.37] slower | 7.34% [7.24, 7.37] slower | 51.94% [47.64, 53.05] slower |
| mandel/debug | llvm | 8.68 | 11.23 | 67.65 | 4.4 | | | |
| mandel/debug | zllvm | 16.73 | 17.64 | 148.10 | 9.8 | 95.77% [81.94, 98.81] slower | 118.88% [118.24, 118.98] slower | 120.41% [119.64, 127.62] slower |
| mandel/release | llvm | 19.25 | 19.89 | 164.24 | 5.6 | | | |
| mandel/release | zllvm | 22.14 | 22.50 | 180.91 | 9.8 | 14.27% [11.25, 15.95] slower | 10.23% [10.03, 10.34] slower | 74.37% [71.97, 75.84] slower |
| sha256/debug | llvm | 9.60 | 9.87 | 82.06 | 4.8 | | | |
| sha256/debug | zllvm | 17.72 | 18.51 | 163.69 | 9.8 | 84.45% [77.10, 87.15] slower | 99.53% [99.11, 100.32] slower | 105.57% [99.99, 107.96] slower |
| sha256/release | llvm | 41.40 | 43.19 | 429.58 | 7.6 | | | |
| sha256/release | zllvm | 43.49 | 47.45 | 446.65 | 9.8 | 5.38% [4.49, 7.45] slower | 3.96% [3.91, 4.02] slower | 29.07% [28.28, 30.14] slower |
| lz/debug | llvm | 10.19 | 10.60 | 80.45 | 4.8 | | | |
| lz/debug | zllvm | 17.78 | 19.11 | 162.01 | 9.8 | 75.17% [67.28, 84.45] slower | 101.41% [101.21, 101.47] slower | 105.24% [102.58, 109.36] slower |
| lz/release | llvm | 30.81 | 32.09 | 262.08 | 6.9 | | | |
| lz/release | zllvm | 32.54 | 36.81 | 279.14 | 9.8 | 9.35% [4.69, 10.14] slower | 6.48% [6.43, 6.62] slower | 42.27% [40.58, 44.24] slower |
| interp/debug | llvm | 9.20 | 9.39 | 73.02 | 4.6 | | | |
| interp/debug | zllvm | 17.38 | 19.64 | 153.89 | 9.8 | 92.26% [85.83, 94.69] slower | 110.75% [110.35, 112.29] slower | 113.26% [108.66, 113.64] slower |
| interp/release | llvm | 19.84 | 23.07 | 177.37 | 6.1 | | | |
| interp/release | zllvm | 22.82 | 24.82 | 193.80 | 9.8 | 14.01% [9.10, 15.44] slower | 9.36% [9.21, 9.51] slower | 59.69% [58.73, 60.10] slower |
| matmul/debug | llvm | 9.04 | 9.48 | 73.18 | 4.6 | | | |
| matmul/debug | zllvm | 17.01 | 17.71 | 153.98 | 9.8 | 87.28% [85.97, 92.11] slower | 110.44% [109.93, 110.49] slower | 110.77% [109.36, 112.19] slower |
| matmul/release | llvm | 26.02 | 27.20 | 238.76 | 6.6 | | | |
| matmul/release | zllvm | 29.05 | 31.08 | 256.95 | 9.8 | 8.43% [6.24, 15.67] slower | 7.62% [7.55, 7.71] slower | 49.04% [45.92, 50.00] slower |
| sort/debug | llvm | 10.67 | 12.27 | 85.81 | 4.8 | | | |
| sort/debug | zllvm | 18.59 | 46.09 | 167.98 | 9.8 | 82.50% [71.21, 89.50] slower | 95.84% [95.20, 96.26] slower | 104.57% [98.72, 105.91] slower |
| sort/release | llvm | 39.19 | 41.81 | 351.96 | 7.2 | | | |
| sort/release | zllvm | 43.07 | 45.07 | 369.34 | 9.8 | 6.93% [4.87, 11.73] slower | 4.93% [4.87, 5.02] slower | 36.08% [35.20, 36.98] slower |
| hashmap/debug | llvm | 9.68 | 10.18 | 81.60 | 4.8 | | | |
| hashmap/debug | zllvm | 18.05 | 18.60 | 163.30 | 9.8 | 83.54% [80.69, 86.48] slower | 100.04% [99.86, 100.52] slower | 105.24% [99.99, 106.59] slower |
| hashmap/release | llvm | 35.54 | 36.72 | 297.79 | 7.2 | | | |
| hashmap/release | zllvm | 36.32 | 39.82 | 314.74 | 9.8 | 4.00% [-0.35, 6.62] noise | 5.72% [5.63, 5.79] slower | 36.08% [35.50, 38.49] slower |
| containers/debug | llvm | 63.39 | 69.67 | 752.39 | 16.9 | | | |
| containers/debug | zllvm | 74.94 | 81.19 | 878.34 | 20.5 | 17.88% [15.14, 21.03] slower | 16.70% [16.67, 16.77] slower | 21.75% [21.35, 24.53] slower |
| containers/release | llvm | 203.86 | 218.11 | 1968.52 | 17.8 | | | |
| containers/release | zllvm | 202.44 | 222.66 | 1992.96 | 18.3 | 1.22% [-0.70, 2.33] noise | 1.23% [1.22, 1.29] slower | 1.77% [0.51, 4.49] slower |
| blake3/debug | llvm | 329.25 | 343.04 | 4169.51 | 23.5 | | | |
| blake3/debug | zllvm | 382.08 | 482.02 | 4663.22 | 24.5 | 13.14% [11.54, 26.31] slower | 11.85% [11.80, 11.86] slower | 4.80% [4.45, 7.29] slower |
| blake3/release | llvm | 245.93 | 267.56 | 2825.79 | 9.8 | | | |
| blake3/release | zllvm | 253.66 | 271.11 | 2911.05 | 10.0 | 4.50% [1.77, 6.12] slower | 3.01% [2.99, 3.03] slower | 1.13% [-0.62, 4.65] noise |

## Stages of this build, instr

Millions of instructions retired, p50. `process` is launch, dynamic linking and exit; `emit` is code generation and object writing.

| case | read | parse | verify | target | optimize | emit | cleanup | write | process |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| empty/debug | 0.31 | 0.95 | 0.02 | 0.54 | 0.01 | 2.09 | 0.07 | 0.70 | 128.62 |
| empty/release | 0.31 | 0.96 | 0.02 | 0.54 | 0.77 | 4.80 | 0.07 | 0.71 | 128.73 |
| int_arith/debug | 0.34 | 11.74 | 3.42 | 0.51 | 0.01 | 37.19 | 1.16 | 0.77 | 128.75 |
| int_arith/release | 0.34 | 6.70 | 2.66 | 0.52 | 227.70 | 180.84 | 0.77 | 0.75 | 128.73 |
| fp_arith/debug | 0.32 | 10.11 | 2.85 | 0.51 | 0.01 | 32.91 | 1.01 | 0.84 | 128.68 |
| fp_arith/release | 0.32 | 5.93 | 2.26 | 0.51 | 140.20 | 119.97 | 0.67 | 0.75 | 128.58 |
| abi/debug | 0.64 | 26.93 | 7.89 | 1.02 | 0.01 | 90.02 | 2.54 | 1.55 | 257.48 |
| abi/release | 0.63 | 14.39 | 6.52 | 1.03 | 466.89 | 499.12 | 2.02 | 1.72 | 257.34 |
| control_flow/debug | 0.32 | 11.18 | 3.16 | 0.50 | 0.01 | 39.07 | 1.17 | 0.74 | 128.66 |
| control_flow/release | 0.34 | 6.23 | 2.45 | 0.51 | 198.79 | 147.49 | 0.89 | 0.75 | 128.76 |
| memory/debug | 0.33 | 19.33 | 5.75 | 0.52 | 0.01 | 59.35 | 1.86 | 0.82 | 128.71 |
| memory/release | 0.34 | 10.99 | 4.97 | 0.51 | 836.58 | 369.18 | 1.57 | 0.82 | 128.76 |
| link/debug | 0.65 | 8.20 | 1.59 | 1.01 | 0.02 | 27.59 | 0.94 | 1.72 | 257.75 |
| link/release | 0.63 | 5.08 | 1.45 | 1.02 | 59.46 | 60.49 | 0.70 | 1.47 | 257.18 |
| cxx/debug | 0.87 | 175.16 | 51.14 | 0.51 | 0.01 | 502.52 | 15.45 | 1.17 | 128.92 |
| cxx/release | 0.53 | 70.78 | 42.86 | 0.53 | 1333.20 | 516.54 | 3.00 | 0.81 | 129.07 |
| threads/debug | 0.33 | 5.52 | 1.23 | 0.52 | 0.01 | 16.89 | 0.63 | 0.88 | 128.77 |
| threads/release | 0.33 | 3.30 | 1.13 | 0.52 | 47.76 | 52.29 | 0.46 | 0.74 | 128.65 |
| vec/debug | 0.32 | 13.57 | 3.63 | 0.51 | 0.01 | 48.68 | 1.42 | 0.79 | 128.72 |
| vec/release | 0.32 | 9.66 | 4.26 | 0.51 | 333.93 | 385.87 | 1.50 | 0.93 | 128.80 |
| errors/debug | 0.34 | 6.56 | 1.48 | 0.51 | 0.01 | 18.74 | 0.68 | 0.81 | 128.74 |
| errors/release | 0.32 | 3.80 | 1.31 | 0.51 | 43.63 | 50.42 | 0.44 | 0.74 | 128.65 |
| nbody/debug | 0.32 | 6.51 | 1.61 | 0.51 | 0.01 | 20.69 | 0.70 | 0.88 | 128.66 |
| nbody/release | 0.31 | 4.17 | 1.43 | 0.51 | 133.44 | 104.62 | 0.60 | 0.75 | 128.66 |
| perm/debug | 0.31 | 3.66 | 0.76 | 0.51 | 0.01 | 12.56 | 0.48 | 0.73 | 128.74 |
| perm/release | 0.31 | 2.55 | 0.76 | 0.52 | 50.58 | 60.58 | 0.46 | 0.72 | 128.64 |
| mandel/debug | 0.33 | 3.74 | 0.72 | 0.51 | 0.01 | 12.79 | 0.45 | 0.73 | 128.80 |
| mandel/release | 0.32 | 2.59 | 0.74 | 0.51 | 21.17 | 25.68 | 0.30 | 0.70 | 128.75 |
| sha256/debug | 0.32 | 7.71 | 1.95 | 0.51 | 0.01 | 22.83 | 0.81 | 0.90 | 128.71 |
| sha256/release | 0.31 | 4.65 | 1.67 | 0.52 | 207.94 | 102.16 | 0.76 | 0.74 | 128.69 |
| lz/debug | 0.32 | 7.62 | 1.88 | 0.51 | 0.01 | 21.17 | 0.80 | 0.88 | 128.67 |
| lz/release | 0.31 | 4.54 | 1.70 | 0.53 | 83.37 | 59.43 | 0.55 | 0.73 | 128.57 |
| interp/debug | 0.31 | 5.34 | 1.21 | 0.52 | 0.01 | 16.26 | 0.60 | 0.91 | 128.62 |
| interp/release | 0.31 | 3.48 | 1.09 | 0.52 | 29.90 | 28.84 | 0.40 | 0.72 | 128.71 |
| matmul/debug | 0.31 | 4.95 | 1.14 | 0.51 | 0.01 | 16.84 | 0.58 | 0.90 | 128.88 |
| matmul/release | 0.32 | 3.17 | 1.03 | 0.52 | 62.04 | 60.55 | 0.46 | 0.71 | 128.75 |
| sort/debug | 0.34 | 8.40 | 2.33 | 0.51 | 0.01 | 26.03 | 0.88 | 0.91 | 128.63 |
| sort/release | 0.31 | 5.01 | 2.08 | 0.51 | 120.14 | 113.37 | 0.66 | 0.74 | 128.73 |
| hashmap/debug | 0.34 | 7.64 | 2.02 | 0.50 | 0.01 | 22.41 | 0.77 | 0.95 | 128.64 |
| hashmap/release | 0.31 | 4.68 | 1.79 | 0.51 | 101.53 | 76.59 | 0.55 | 0.71 | 128.76 |
| containers/debug | 0.87 | 181.59 | 53.62 | 0.51 | 0.01 | 519.42 | 16.05 | 1.24 | 128.91 |
| containers/release | 0.56 | 72.07 | 44.33 | 0.52 | 1262.49 | 498.25 | 3.15 | 0.80 | 128.81 |
| blake3/debug | 2.05 | 328.78 | 104.67 | 2.57 | 0.03 | 3558.94 | 35.71 | 4.34 | 644.66 |
| blake3/release | 1.62 | 29.64 | 13.09 | 2.60 | 1256.09 | 970.98 | 3.78 | 4.15 | 643.88 |

## Stages of this build, wall

Milliseconds, p50. `process` is launch, dynamic linking and exit; `emit` is code generation and object writing.

| case | read | parse | verify | target | optimize | emit | cleanup | write | process |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| empty/debug | 0.10 | 0.14 | 0.00 | 0.08 | 0.00 | 0.30 | 0.02 | 0.16 | 13.58 |
| empty/release | 0.11 | 0.15 | 0.00 | 0.09 | 0.15 | 0.63 | 0.02 | 0.17 | 13.60 |
| int_arith/debug | 0.12 | 1.04 | 0.25 | 0.09 | 0.00 | 3.74 | 0.13 | 0.20 | 14.00 |
| int_arith/release | 0.10 | 0.61 | 0.25 | 0.08 | 18.85 | 14.65 | 0.12 | 0.25 | 14.43 |
| fp_arith/debug | 0.10 | 0.97 | 0.22 | 0.09 | 0.00 | 3.28 | 0.12 | 0.21 | 14.34 |
| fp_arith/release | 0.11 | 0.55 | 0.21 | 0.08 | 13.74 | 10.76 | 0.11 | 0.23 | 13.69 |
| abi/debug | 0.22 | 2.45 | 0.59 | 0.17 | 0.00 | 9.16 | 0.29 | 0.41 | 27.69 |
| abi/release | 0.24 | 1.35 | 0.58 | 0.16 | 39.47 | 39.37 | 0.31 | 0.51 | 27.55 |
| control_flow/debug | 0.12 | 1.01 | 0.24 | 0.08 | 0.00 | 3.88 | 0.14 | 0.19 | 13.59 |
| control_flow/release | 0.13 | 0.59 | 0.24 | 0.08 | 21.13 | 14.99 | 0.15 | 0.28 | 14.28 |
| memory/debug | 0.12 | 1.70 | 0.45 | 0.09 | 0.00 | 5.81 | 0.21 | 0.22 | 13.90 |
| memory/release | 0.11 | 0.95 | 0.46 | 0.09 | 68.63 | 30.25 | 0.25 | 0.26 | 14.04 |
| link/debug | 0.22 | 0.98 | 0.14 | 0.16 | 0.00 | 3.47 | 0.17 | 0.37 | 27.61 |
| link/release | 0.21 | 0.65 | 0.19 | 0.16 | 7.71 | 7.28 | 0.14 | 0.42 | 27.63 |
| cxx/debug | 0.20 | 13.39 | 4.24 | 0.11 | 0.00 | 39.97 | 1.57 | 0.32 | 14.76 |
| cxx/release | 0.15 | 5.43 | 3.32 | 0.10 | 137.04 | 50.66 | 0.47 | 0.29 | 15.46 |
| threads/debug | 0.10 | 0.65 | 0.10 | 0.09 | 0.00 | 2.09 | 0.10 | 0.22 | 13.88 |
| threads/release | 0.09 | 0.39 | 0.14 | 0.08 | 6.03 | 6.12 | 0.09 | 0.24 | 14.21 |
| vec/debug | 0.10 | 1.25 | 0.27 | 0.09 | 0.00 | 4.73 | 0.16 | 0.22 | 13.91 |
| vec/release | 0.10 | 0.85 | 0.39 | 0.08 | 29.80 | 29.90 | 0.25 | 0.27 | 14.51 |
| errors/debug | 0.09 | 0.72 | 0.12 | 0.09 | 0.00 | 2.31 | 0.11 | 0.20 | 13.91 |
| errors/release | 0.10 | 0.45 | 0.16 | 0.09 | 5.95 | 6.20 | 0.09 | 0.22 | 14.52 |
| nbody/debug | 0.09 | 0.72 | 0.13 | 0.08 | 0.00 | 2.35 | 0.10 | 0.22 | 13.69 |
| nbody/release | 0.09 | 0.47 | 0.15 | 0.08 | 13.29 | 9.74 | 0.11 | 0.25 | 14.85 |
| perm/debug | 0.10 | 0.46 | 0.07 | 0.09 | 0.00 | 1.67 | 0.07 | 0.18 | 13.80 |
| perm/release | 0.11 | 0.31 | 0.10 | 0.08 | 6.98 | 6.79 | 0.09 | 0.24 | 14.49 |
| mandel/debug | 0.10 | 0.47 | 0.06 | 0.08 | 0.00 | 1.68 | 0.07 | 0.16 | 14.14 |
| mandel/release | 0.11 | 0.31 | 0.09 | 0.08 | 3.22 | 3.30 | 0.07 | 0.21 | 13.96 |
| sha256/debug | 0.11 | 0.80 | 0.15 | 0.08 | 0.00 | 2.55 | 0.11 | 0.22 | 13.87 |
| sha256/release | 0.10 | 0.48 | 0.18 | 0.09 | 18.47 | 9.85 | 0.12 | 0.24 | 14.03 |
| lz/debug | 0.11 | 0.81 | 0.15 | 0.08 | 0.00 | 2.50 | 0.10 | 0.21 | 13.85 |
| lz/release | 0.11 | 0.46 | 0.18 | 0.08 | 10.67 | 6.73 | 0.10 | 0.26 | 14.18 |
| interp/debug | 0.11 | 0.60 | 0.09 | 0.08 | 0.00 | 1.95 | 0.08 | 0.20 | 13.82 |
| interp/release | 0.11 | 0.39 | 0.12 | 0.08 | 3.90 | 3.64 | 0.08 | 0.23 | 14.54 |
| matmul/debug | 0.10 | 0.56 | 0.09 | 0.08 | 0.00 | 1.97 | 0.08 | 0.19 | 13.58 |
| matmul/release | 0.09 | 0.37 | 0.12 | 0.08 | 7.29 | 6.59 | 0.09 | 0.24 | 14.20 |
| sort/debug | 0.12 | 0.84 | 0.18 | 0.08 | 0.00 | 2.79 | 0.11 | 0.21 | 13.96 |
| sort/release | 0.13 | 0.48 | 0.21 | 0.08 | 14.38 | 11.60 | 0.12 | 0.24 | 14.27 |
| hashmap/debug | 0.11 | 0.78 | 0.16 | 0.08 | 0.00 | 2.56 | 0.11 | 0.22 | 13.78 |
| hashmap/release | 0.12 | 0.49 | 0.18 | 0.08 | 12.53 | 8.60 | 0.11 | 0.20 | 14.42 |
| containers/debug | 0.19 | 13.98 | 4.46 | 0.11 | 0.00 | 42.15 | 1.61 | 0.33 | 14.36 |
| containers/release | 0.16 | 5.26 | 3.39 | 0.09 | 132.19 | 50.49 | 0.45 | 0.28 | 14.17 |
| blake3/debug | 0.57 | 25.11 | 8.72 | 0.48 | 0.01 | 267.28 | 3.69 | 1.37 | 69.88 |
| blake3/release | 0.54 | 2.82 | 1.22 | 0.39 | 103.49 | 79.74 | 0.67 | 1.31 | 69.86 |

## Sizes in bytes

All sides wrote identical objects for 42 of 42 programs and modes. Text is `__text`.

| program | side | object files | object text | executable | linked text |
|---|---|--:|--:|--:|--:|
| int_arith/debug | all | 17024 | 5472 | 35112 | 5472 |
| int_arith/release | all | 6104 | 4040 | 33736 | 4040 |
| fp_arith/debug | all | 15296 | 4540 | 34984 | 4540 |
| fp_arith/release | all | 5184 | 3260 | 33640 | 3260 |
| abi/debug | all | 39184 | 10920 | 38576 | 10920 |
| abi/release | all | 16112 | 10048 | 34856 | 10048 |
| control_flow/debug | all | 19008 | 5712 | 36520 | 5712 |
| control_flow/release | all | 8056 | 4748 | 34224 | 4748 |
| memory/debug | all | 28904 | 9800 | 53192 | 9800 |
| memory/release | all | 14784 | 9348 | 51128 | 9348 |
| link/debug | all | 17648 | 1912 | 53504 | 1944 |
| link/release | all | 6728 | 1240 | 51064 | 1256 |
| cxx/debug | all | 634464 | 60676 | 278592 | 60840 |
| cxx/release | all | 31384 | 15672 | 75256 | 15720 |
| threads/debug | all | 11344 | 1732 | 51784 | 1732 |
| threads/release | all | 4520 | 1592 | 50696 | 1592 |
| vec/debug | all | 20456 | 6584 | 35136 | 6584 |
| vec/release | all | 11528 | 7728 | 33720 | 7728 |
| errors/debug | all | 12312 | 1808 | 35544 | 1808 |
| errors/release | all | 4160 | 1368 | 34296 | 1368 |
| nbody/debug | all | 9352 | 2344 | 34584 | 2344 |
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
| sort/debug | all | 11696 | 3316 | 35040 | 3316 |
| sort/release | all | 3448 | 2016 | 33768 | 2016 |
| hashmap/debug | all | 10952 | 2756 | 35096 | 2756 |
| hashmap/release | all | 3944 | 1804 | 33944 | 1804 |
| containers/debug | all | 675728 | 62768 | 275240 | 62768 |
| containers/release | all | 26656 | 14880 | 57464 | 14880 |
| blake3/debug | all | 405672 | 159824 | 203544 | 159824 |
| blake3/release | all | 27064 | 19316 | 51512 | 19316 |

# Benchmark run 20261229T130833

`tools/bench.zig`, 10 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: compile; cases containing /debug.
Commit `439ff986b9b2ec3c9ac921855016d1e48b51ea26`; hashes, host and samples are in `raw.json`. Load 11.5 at the start, 11.5 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `llvm`

Geometric mean over the cases of (median of the side / median of `llvm`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| compile debug | zllvm | wall | 1.709 | 0 | 0 | 21 |
| compile debug | zllvm | instructions | 1.825 | 0 | 0 | 21 |
| compile debug | zllvm | peak memory | 1.860 | 0 | 0 | 21 |

## compile

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| int_arith/debug | llvm | 11.35 | 11.90 | 100.52 | 5.1 | | | |
| int_arith/debug | zllvm | 19.42 | 20.45 | 183.61 | 9.8 | 70.46% [65.88, 74.51] slower | 82.66% [82.44, 83.00] slower | 92.91% [90.28, 94.41] slower |
| fp_arith/debug | llvm | 10.61 | 11.27 | 94.59 | 4.9 | | | |
| fp_arith/debug | zllvm | 18.77 | 20.65 | 177.04 | 9.8 | 80.03% [73.50, 87.09] slower | 87.41% [86.90, 87.65] slower | 98.09% [93.80, 101.28] slower |
| abi/debug | llvm | 24.67 | 27.18 | 219.70 | 5.6 | | | |
| abi/debug | zllvm | 42.17 | 72.13 | 386.70 | 9.8 | 70.99% [62.48, 80.88] slower | 76.03% [75.83, 76.25] slower | 73.17% [71.74, 75.63] slower |
| control_flow/debug | llvm | 11.40 | 12.75 | 101.80 | 5.1 | | | |
| control_flow/debug | zllvm | 19.39 | 21.61 | 184.30 | 9.8 | 70.23% [64.71, 74.18] slower | 81.28% [80.80, 81.44] slower | 91.72% [87.42, 93.20] slower |
| memory/debug | llvm | 13.88 | 17.82 | 130.64 | 6.2 | | | |
| memory/debug | zllvm | 22.16 | 24.04 | 215.75 | 9.8 | 58.55% [57.53, 62.49] slower | 65.14% [65.04, 65.33] slower | 58.88% [58.08, 61.55] slower |
| link/debug | llvm | 16.84 | 19.69 | 137.93 | 4.5 | | | |
| link/debug | zllvm | 32.85 | 39.40 | 299.00 | 9.8 | 96.05% [86.03, 112.14] slower | 116.68% [116.30, 117.79] slower | 115.28% [113.28, 119.64] slower |
| cxx/debug | llvm | 60.84 | 74.99 | 729.11 | 16.8 | | | |
| cxx/debug | zllvm | 72.90 | 100.92 | 852.49 | 20.5 | 17.92% [15.53, 19.20] slower | 16.89% [16.80, 16.95] slower | 22.11% [20.42, 22.63] slower |
| threads/debug | llvm | 9.11 | 10.35 | 73.67 | 4.6 | | | |
| threads/debug | zllvm | 17.29 | 19.52 | 154.54 | 9.8 | 89.95% [81.22, 95.47] slower | 109.91% [109.62, 110.46] slower | 114.38% [112.20, 115.85] slower |
| vec/debug | llvm | 12.34 | 14.00 | 114.17 | 5.5 | | | |
| vec/debug | zllvm | 20.28 | 33.06 | 197.40 | 9.8 | 64.41% [57.80, 71.67] slower | 72.63% [72.15, 73.02] slower | 79.00% [75.63, 80.92] slower |
| errors/debug | llvm | 9.03 | 10.86 | 76.68 | 4.5 | | | |
| errors/debug | zllvm | 17.35 | 19.27 | 157.78 | 9.8 | 91.98% [79.52, 98.20] slower | 105.68% [105.56, 105.86] slower | 115.48% [112.19, 116.60] slower |
| nbody/debug | llvm | 8.98 | 15.50 | 78.51 | 4.7 | | | |
| nbody/debug | zllvm | 16.77 | 18.73 | 159.67 | 9.8 | 88.16% [80.39, 94.50] slower | 103.38% [102.85, 103.74] slower | 108.66% [104.58, 109.36] slower |
| perm/debug | llvm | 8.34 | 9.59 | 67.30 | 4.4 | | | |
| perm/debug | zllvm | 16.25 | 24.05 | 147.97 | 9.8 | 103.31% [87.57, 108.93] slower | 120.19% [119.72, 120.68] slower | 120.80% [118.87, 123.56] slower |
| mandel/debug | llvm | 8.12 | 8.92 | 67.65 | 4.4 | | | |
| mandel/debug | zllvm | 16.15 | 17.15 | 148.06 | 9.8 | 97.01% [90.42, 102.20] slower | 118.75% [118.41, 119.47] slower | 123.56% [120.41, 126.80] slower |
| sha256/debug | llvm | 9.73 | 13.71 | 81.73 | 4.8 | | | |
| sha256/debug | zllvm | 17.62 | 20.93 | 163.56 | 9.8 | 80.21% [76.26, 88.25] slower | 100.09% [99.64, 100.35] slower | 103.57% [100.96, 105.24] slower |
| lz/debug | llvm | 9.36 | 10.54 | 80.16 | 4.8 | | | |
| lz/debug | zllvm | 17.19 | 20.92 | 161.68 | 9.8 | 87.28% [76.69, 99.86] slower | 101.66% [101.51, 101.98] slower | 105.91% [101.94, 109.36] slower |
| interp/debug | llvm | 8.80 | 9.72 | 72.68 | 4.6 | | | |
| interp/debug | zllvm | 16.98 | 17.86 | 153.84 | 9.8 | 88.08% [79.56, 105.88] slower | 111.55% [110.91, 111.91] slower | 110.77% [108.31, 112.92] slower |
| matmul/debug | llvm | 8.86 | 9.60 | 73.08 | 4.6 | | | |
| matmul/debug | zllvm | 16.31 | 18.49 | 153.80 | 9.8 | 91.59% [83.38, 95.92] slower | 110.49% [110.07, 110.88] slower | 112.19% [110.06, 114.02] slower |
| sort/debug | llvm | 9.67 | 10.09 | 85.80 | 4.8 | | | |
| sort/debug | zllvm | 17.92 | 18.89 | 167.69 | 9.8 | 87.03% [79.42, 91.84] slower | 95.72% [95.31, 96.21] slower | 105.24% [103.24, 108.66] slower |
| hashmap/debug | llvm | 9.71 | 11.01 | 81.36 | 4.8 | | | |
| hashmap/debug | zllvm | 17.74 | 20.09 | 162.91 | 9.8 | 83.22% [77.21, 95.69] slower | 100.44% [99.94, 100.64] slower | 102.91% [100.64, 106.59] slower |
| containers/debug | llvm | 63.18 | 68.72 | 753.10 | 17.0 | | | |
| containers/debug | zllvm | 74.04 | 79.37 | 878.65 | 20.9 | 18.22% [14.50, 20.66] slower | 16.67% [16.46, 16.79] slower | 22.43% [20.55, 22.89] slower |
| blake3/debug | llvm | 321.40 | 357.65 | 4168.48 | 23.5 | | | |
| blake3/debug | zllvm | 372.00 | 386.02 | 4661.94 | 24.8 | 12.12% [10.42, 16.53] slower | 11.83% [11.76, 11.85] slower | 5.38% [1.95, 7.11] slower |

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

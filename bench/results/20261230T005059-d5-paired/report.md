# Benchmark run 20261230T005059

`tools/bench.zig`, 7 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: startup,compile.
Commit `2913ddb881495013f3c0a555bfdf5823a35ffbc9`; hashes, host and samples are in `raw.json`. Load 22.4 at the start, 22.4 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `base`

Geometric mean over the cases of (median of the side / median of `base`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| startup debug | zllvm | wall | 1.023 | 0 | 1 | 0 |
| startup debug | zllvm | instructions | 0.947 | 1 | 0 | 0 |
| startup debug | zllvm | peak memory | 1.034 | 0 | 1 | 0 |
| startup debug | control | wall | 0.993 | 0 | 1 | 0 |
| startup debug | control | instructions | 1.009 | 0 | 0 | 1 |
| startup debug | control | peak memory | 1.039 | 0 | 0 | 1 |
| startup release | zllvm | wall | 0.960 | 0 | 1 | 0 |
| startup release | zllvm | instructions | 0.945 | 1 | 0 | 0 |
| startup release | zllvm | peak memory | 0.990 | 0 | 1 | 0 |
| startup release | control | wall | 0.975 | 0 | 1 | 0 |
| startup release | control | instructions | 1.002 | 0 | 1 | 0 |
| startup release | control | peak memory | 0.985 | 0 | 1 | 0 |
| compile debug | zllvm | wall | 0.891 | 17 | 7 | 0 |
| compile debug | zllvm | instructions | 0.832 | 24 | 0 | 0 |
| compile debug | zllvm | peak memory | 1.000 | 3 | 19 | 2 |
| compile debug | control | wall | 0.994 | 4 | 20 | 0 |
| compile debug | control | instructions | 0.999 | 2 | 20 | 2 |
| compile debug | control | peak memory | 1.005 | 0 | 22 | 2 |
| compile release | zllvm | wall | 0.820 | 24 | 0 | 0 |
| compile release | zllvm | instructions | 0.793 | 24 | 0 | 0 |
| compile release | zllvm | peak memory | 1.006 | 1 | 21 | 2 |
| compile release | control | wall | 0.994 | 2 | 22 | 0 |
| compile release | control | instructions | 1.000 | 1 | 21 | 2 |
| compile release | control | peak memory | 1.020 | 0 | 17 | 7 |

## startup

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| empty/debug | base | 4.98 | 5.36 | 33.53 | 2.8 | | | |
| empty/debug | zllvm | 5.09 | 5.62 | 31.77 | 2.9 | -6.19% [-6.78, 19.97] noise | -5.43% [-5.58, -3.58] faster | 3.37% [-2.21, 4.52] noise |
| empty/debug | control | 4.94 | 5.97 | 33.83 | 2.9 | 5.74% [-7.99, 14.20] noise | 0.88% [0.54, 1.21] slower | 3.93% [2.76, 4.57] slower |
| empty/release | base | 5.02 | 5.26 | 36.78 | 3.2 | | | |
| empty/release | zllvm | 4.82 | 5.33 | 34.77 | 3.2 | -0.80% [-7.10, 2.27] noise | -5.36% [-6.06, -5.15] faster | -0.96% [-1.92, 0.99] noise |
| empty/release | control | 4.90 | 5.30 | 36.84 | 3.2 | -3.95% [-6.73, 3.98] noise | 0.18% [-0.34, 0.30] noise | 0.00% [-2.44, 0.50] noise |

## compile

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| int_arith/debug | base | 8.53 | 9.55 | 77.18 | 4.9 | | | |
| int_arith/debug | zllvm | 7.62 | 8.65 | 65.16 | 5.0 | -10.22% [-12.18, -9.31] faster | -15.58% [-16.04, -15.33] faster | 0.63% [-1.29, 3.24] noise |
| int_arith/debug | control | 8.48 | 8.88 | 77.14 | 4.7 | -0.06% [-1.38, 2.82] noise | 0.02% [-0.44, 0.11] noise | -2.26% [-4.44, 2.59] noise |
| int_arith/release | base | 35.89 | 38.20 | 412.34 | 6.4 | | | |
| int_arith/release | zllvm | 26.79 | 30.69 | 313.47 | 6.4 | -25.32% [-27.09, -23.56] faster | -24.02% [-24.07, -23.95] faster | 0.24% [-7.51, 2.19] noise |
| int_arith/release | control | 35.35 | 38.68 | 412.64 | 6.8 | -1.07% [-2.08, 0.34] noise | 0.05% [0.02, 0.12] slower | 6.34% [1.64, 8.72] slower |
| fp_arith/debug | base | 8.59 | 9.40 | 71.55 | 4.8 | | | |
| fp_arith/debug | zllvm | 7.92 | 8.34 | 61.13 | 4.8 | -7.66% [-9.07, -6.85] faster | -14.58% [-14.67, -14.46] faster | 0.66% [-0.96, 1.95] noise |
| fp_arith/debug | control | 8.51 | 9.65 | 71.69 | 4.9 | 1.93% [-2.02, 5.21] noise | 0.18% [-0.17, 0.46] noise | 0.97% [-0.66, 1.97] noise |
| fp_arith/release | base | 28.02 | 29.39 | 289.93 | 6.3 | | | |
| fp_arith/release | zllvm | 22.21 | 22.94 | 225.05 | 6.3 | -19.07% [-22.68, -18.57] faster | -22.33% [-22.46, -22.29] faster | 0.99% [-0.74, 1.75] noise |
| fp_arith/release | control | 27.71 | 29.63 | 289.79 | 6.4 | 0.94% [-1.78, 2.19] noise | -0.02% [-0.13, 0.19] noise | 2.25% [0.50, 6.28] slower |
| abi/debug | base | 19.38 | 20.87 | 171.58 | 5.6 | | | |
| abi/debug | zllvm | 17.61 | 20.97 | 142.96 | 5.4 | -6.94% [-10.77, 0.71] noise | -16.67% [-17.22, -16.54] faster | -3.37% [-4.77, -1.13] faster |
| abi/debug | control | 19.43 | 20.92 | 171.72 | 5.5 | 0.34% [-0.56, 2.31] noise | 0.01% [-0.18, 0.09] noise | -1.12% [-2.53, 0.57] noise |
| abi/release | base | 85.30 | 92.79 | 1012.04 | 7.5 | | | |
| abi/release | zllvm | 67.99 | 74.49 | 789.24 | 7.6 | -20.29% [-21.31, -18.45] faster | -22.07% [-22.16, -21.95] faster | -0.60% [-1.81, 2.49] noise |
| abi/release | control | 88.62 | 92.03 | 1012.37 | 7.9 | 0.66% [-1.96, 2.16] noise | 0.01% [-0.03, 0.04] noise | 4.78% [1.61, 5.22] slower |
| control_flow/debug | base | 9.41 | 9.78 | 78.36 | 5.0 | | | |
| control_flow/debug | zllvm | 8.21 | 9.23 | 65.67 | 5.0 | -12.14% [-16.18, -4.84] faster | -16.20% [-16.34, -15.91] faster | -0.00% [-3.46, 0.63] noise |
| control_flow/debug | control | 9.26 | 10.42 | 78.38 | 5.0 | -2.85% [-3.86, 9.97] noise | -0.04% [-0.26, 0.24] noise | -0.31% [-1.53, 1.59] noise |
| control_flow/release | base | 38.44 | 41.12 | 365.89 | 7.4 | | | |
| control_flow/release | zllvm | 31.49 | 33.69 | 283.29 | 7.7 | -18.68% [-19.10, -17.66] faster | -22.60% [-22.63, -22.55] faster | 3.98% [2.52, 5.08] slower |
| control_flow/release | control | 38.50 | 40.23 | 366.06 | 7.8 | 0.19% [-2.60, 1.57] noise | 0.05% [-0.04, 0.11] noise | 5.06% [1.67, 5.74] slower |
| memory/debug | base | 11.43 | 12.01 | 106.00 | 6.1 | | | |
| memory/debug | zllvm | 10.24 | 10.62 | 86.59 | 6.1 | -9.57% [-15.51, -7.21] faster | -18.34% [-18.39, -18.22] faster | -0.25% [-3.61, 2.09] noise |
| memory/debug | control | 11.68 | 14.19 | 106.00 | 6.1 | 3.34% [-3.74, 13.35] noise | -0.08% [-0.29, 0.14] noise | 0.77% [-4.50, 1.05] noise |
| memory/release | base | 94.23 | 100.11 | 1210.68 | 10.4 | | | |
| memory/release | zllvm | 73.49 | 81.82 | 927.82 | 10.8 | -21.85% [-22.81, -21.11] faster | -23.48% [-23.61, -23.02] faster | 4.33% [1.17, 4.69] slower |
| memory/release | control | 94.62 | 103.76 | 1213.22 | 10.9 | 0.41% [-0.13, 0.74] noise | 0.32% [-0.68, 0.99] noise | 3.74% [2.54, 5.84] slower |
| link/debug | base | 12.93 | 22.71 | 95.35 | 4.3 | | | |
| link/debug | zllvm | 12.44 | 13.31 | 85.55 | 4.4 | -6.09% [-14.97, 2.75] noise | -9.82% [-10.21, -9.66] faster | -0.36% [-4.29, 2.17] noise |
| link/debug | control | 12.55 | 13.64 | 95.22 | 4.4 | -2.96% [-4.14, -0.69] faster | 0.27% [-0.63, 0.35] noise | 1.08% [-1.44, 1.43] noise |
| link/release | base | 23.20 | 24.81 | 179.30 | 5.6 | | | |
| link/release | zllvm | 20.75 | 21.08 | 153.43 | 5.6 | -10.55% [-13.61, -8.58] faster | -14.43% [-14.68, -14.38] faster | 0.56% [-8.33, 1.12] noise |
| link/release | control | 22.97 | 23.78 | 179.43 | 5.8 | -1.66% [-2.62, 0.92] noise | 0.07% [-0.30, 0.17] noise | 0.00% [-0.84, 4.24] noise |
| cxx/debug | base | 53.48 | 54.84 | 663.31 | 17.2 | | | |
| cxx/debug | zllvm | 40.15 | 43.26 | 476.54 | 17.3 | -24.91% [-26.43, -24.29] faster | -28.17% [-28.20, -28.14] faster | 0.09% [-0.91, 1.00] noise |
| cxx/debug | control | 53.65 | 55.38 | 663.20 | 17.4 | 0.58% [-0.64, 2.00] noise | 0.01% [-0.06, 0.04] noise | 1.09% [-1.37, 1.45] noise |
| cxx/release | base | 188.84 | 197.53 | 1828.93 | 17.0 | | | |
| cxx/release | zllvm | 141.69 | 156.34 | 1379.26 | 17.0 | -21.88% [-24.97, -18.88] faster | -24.58% [-24.62, -24.57] faster | 0.55% [-1.38, 1.97] noise |
| cxx/release | control | 182.31 | 192.48 | 1827.67 | 16.9 | -1.93% [-3.64, 0.59] noise | -0.08% [-0.16, -0.02] faster | -0.46% [-3.76, 2.37] noise |
| threads/debug | base | 7.26 | 8.16 | 52.26 | 4.3 | | | |
| threads/debug | zllvm | 6.68 | 7.43 | 46.37 | 4.4 | -6.13% [-18.26, 8.06] noise | -11.13% [-11.67, -10.93] faster | 1.82% [0.36, 3.28] slower |
| threads/debug | control | 7.21 | 8.22 | 52.18 | 4.3 | 5.60% [-11.79, 12.01] noise | 0.10% [-0.25, 0.77] noise | -0.36% [-3.25, 4.74] noise |
| threads/release | base | 16.30 | 16.54 | 130.57 | 5.5 | | | |
| threads/release | zllvm | 13.90 | 14.65 | 108.56 | 5.5 | -13.98% [-15.15, -10.95] faster | -16.94% [-16.98, -16.74] faster | -0.85% [-5.18, 0.57] noise |
| threads/release | control | 15.79 | 17.18 | 130.70 | 5.6 | -0.65% [-3.46, 3.71] noise | 0.04% [-0.14, 0.29] noise | 1.41% [-1.91, 3.12] noise |
| vec/debug | base | 10.01 | 10.49 | 90.12 | 5.4 | | | |
| vec/debug | zllvm | 8.85 | 9.78 | 75.66 | 5.4 | -11.30% [-13.25, -6.39] faster | -15.95% [-16.37, -15.75] faster | 1.17% [-3.13, 2.04] noise |
| vec/debug | control | 10.04 | 10.59 | 90.16 | 5.3 | -1.84% [-2.81, 3.83] noise | 0.05% [-0.25, 0.16] noise | -0.87% [-3.54, 1.76] noise |
| vec/release | base | 59.60 | 65.87 | 737.57 | 9.2 | | | |
| vec/release | zllvm | 45.97 | 46.96 | 557.18 | 9.4 | -24.95% [-30.31, -20.41] faster | -24.46% [-24.51, -24.38] faster | 0.69% [-2.58, 3.41] noise |
| vec/release | control | 59.66 | 64.96 | 737.40 | 9.5 | -0.63% [-1.53, 0.51] noise | 0.00% [-0.03, 0.05] noise | -0.16% [-1.93, 3.24] noise |
| errors/debug | base | 7.40 | 8.13 | 54.87 | 4.4 | | | |
| errors/debug | zllvm | 6.76 | 7.68 | 47.97 | 4.4 | -8.32% [-12.88, 1.51] noise | -12.77% [-12.88, -12.56] faster | -0.00% [-5.67, 2.52] noise |
| errors/debug | control | 7.30 | 7.57 | 54.56 | 4.5 | -1.37% [-8.11, 7.05] noise | -0.49% [-0.75, -0.05] faster | 0.70% [-3.57, 4.61] noise |
| errors/release | base | 15.51 | 16.08 | 124.29 | 5.6 | | | |
| errors/release | zllvm | 13.37 | 14.43 | 103.51 | 5.6 | -13.06% [-14.34, -9.26] faster | -16.54% [-16.87, -16.51] faster | 0.00% [-4.51, 1.12] noise |
| errors/release | control | 15.68 | 15.96 | 124.36 | 5.8 | -0.00% [-2.35, 3.51] noise | 0.03% [-0.01, 0.35] noise | 3.35% [1.12, 4.51] slower |
| nbody/debug | base | 6.93 | 7.97 | 56.82 | 4.5 | | | |
| nbody/debug | zllvm | 6.69 | 7.07 | 50.25 | 4.5 | -2.70% [-17.50, -0.38] faster | -11.64% [-11.69, -11.56] faster | 0.35% [-0.34, 2.87] noise |
| nbody/debug | control | 7.34 | 7.63 | 56.67 | 4.5 | -2.10% [-7.55, 10.57] noise | -0.12% [-0.29, 0.32] noise | 2.14% [-2.40, 3.51] noise |
| nbody/release | base | 24.94 | 26.70 | 266.28 | 6.3 | | | |
| nbody/release | zllvm | 21.12 | 22.25 | 219.24 | 6.3 | -15.63% [-18.23, -14.37] faster | -17.66% [-17.77, -17.53] faster | -3.00% [-3.34, 2.52] noise |
| nbody/release | control | 25.19 | 26.53 | 266.37 | 6.5 | -0.77% [-2.00, 2.98] noise | -0.01% [-0.04, 0.11] noise | 0.72% [-0.76, 4.73] noise |
| perm/debug | base | 6.20 | 6.91 | 46.06 | 4.3 | | | |
| perm/debug | zllvm | 6.01 | 6.65 | 41.71 | 4.3 | -1.36% [-13.43, 3.97] noise | -9.05% [-9.65, -8.87] faster | -0.36% [-2.10, 1.82] noise |
| perm/debug | control | 6.19 | 6.96 | 45.90 | 4.4 | -3.91% [-10.29, 12.81] noise | -0.27% [-0.48, 0.59] noise | 1.43% [0.00, 1.82] noise |
| perm/release | base | 17.82 | 19.27 | 137.71 | 5.9 | | | |
| perm/release | zllvm | 15.74 | 16.63 | 113.93 | 5.8 | -10.12% [-12.38, -8.13] faster | -17.22% [-17.36, -17.17] faster | -2.23% [-6.42, -1.06] faster |
| perm/release | control | 17.41 | 18.93 | 137.64 | 5.9 | -1.29% [-4.19, 4.69] noise | -0.05% [-0.09, 0.10] noise | 2.91% [-0.27, 3.74] noise |
| mandel/debug | base | 6.42 | 6.58 | 46.21 | 4.3 | | | |
| mandel/debug | zllvm | 5.81 | 6.45 | 41.86 | 4.0 | -4.00% [-13.34, -1.11] faster | -9.29% [-9.74, -9.10] faster | -3.74% [-4.83, -1.09] faster |
| mandel/debug | control | 6.20 | 6.97 | 46.20 | 4.3 | -2.03% [-7.04, -0.21] faster | -0.09% [-0.28, 0.27] noise | 1.86% [0.73, 2.57] slower |
| mandel/release | base | 10.74 | 11.14 | 78.27 | 5.2 | | | |
| mandel/release | zllvm | 9.77 | 10.38 | 69.67 | 5.0 | -6.54% [-12.21, -5.04] faster | -10.99% [-11.08, -10.53] faster | -2.42% [-4.07, 0.62] noise |
| mandel/release | control | 10.67 | 11.16 | 78.34 | 5.1 | -2.47% [-3.05, 2.44] noise | 0.09% [-0.19, 0.53] noise | 1.81% [-2.71, 3.75] noise |
| sha256/debug | base | 7.41 | 8.72 | 59.95 | 4.6 | | | |
| sha256/debug | zllvm | 6.96 | 7.05 | 52.27 | 4.6 | -6.10% [-8.35, -5.52] faster | -12.81% [-12.93, -12.52] faster | 0.00% [-2.42, 3.44] noise |
| sha256/debug | control | 7.47 | 7.65 | 60.11 | 4.7 | 0.83% [-5.03, 1.69] noise | 0.45% [0.21, 0.57] slower | 2.03% [1.35, 5.19] slower |
| sha256/release | base | 32.40 | 34.49 | 334.68 | 6.8 | | | |
| sha256/release | zllvm | 26.23 | 26.80 | 262.31 | 6.9 | -18.45% [-20.57, -17.77] faster | -21.64% [-21.70, -21.62] faster | -1.38% [-3.30, 2.77] noise |
| sha256/release | control | 32.41 | 34.96 | 334.85 | 7.2 | 0.77% [-2.27, 2.48] noise | 0.01% [-0.06, 0.14] noise | 5.25% [-2.20, 5.98] noise |
| lz/debug | base | 7.40 | 7.63 | 58.44 | 4.6 | | | |
| lz/debug | zllvm | 6.93 | 7.53 | 50.90 | 4.6 | -4.66% [-12.98, 0.44] noise | -13.11% [-13.42, -12.18] faster | -1.01% [-5.68, 2.07] noise |
| lz/debug | control | 7.29 | 7.93 | 58.27 | 4.7 | -3.14% [-4.67, 7.07] noise | -0.16% [-0.29, 0.40] noise | -0.00% [-0.34, 6.90] noise |
| lz/release | base | 21.51 | 22.24 | 171.28 | 6.3 | | | |
| lz/release | zllvm | 18.54 | 20.05 | 136.43 | 6.2 | -12.15% [-14.68, -9.80] faster | -20.33% [-20.51, -20.26] faster | -1.00% [-4.77, 0.99] noise |
| lz/release | control | 21.32 | 22.68 | 171.30 | 6.4 | -0.96% [-3.92, 3.55] noise | -0.08% [-0.17, 0.17] noise | 1.75% [-1.44, 4.27] noise |
| interp/debug | base | 6.90 | 8.94 | 51.51 | 4.5 | | | |
| interp/debug | zllvm | 6.19 | 6.86 | 46.06 | 4.5 | -10.30% [-16.78, -5.65] faster | -10.46% [-10.86, -9.82] faster | -1.04% [-2.72, 0.35] noise |
| interp/debug | control | 6.60 | 7.53 | 51.47 | 4.3 | -3.99% [-7.73, 3.13] noise | -0.00% [-0.12, 0.12] noise | -1.36% [-4.50, 1.10] noise |
| interp/release | base | 11.97 | 12.40 | 90.74 | 5.4 | | | |
| interp/release | zllvm | 10.48 | 11.13 | 77.28 | 5.5 | -11.00% [-14.77, -9.84] faster | -14.95% [-15.01, -14.75] faster | -0.84% [-2.79, 1.45] noise |
| interp/release | control | 11.79 | 12.40 | 90.86 | 5.5 | -1.01% [-3.37, 1.48] noise | -0.10% [-0.35, 0.13] noise | 1.16% [-4.18, 2.22] noise |
| matmul/debug | base | 6.59 | 6.93 | 51.69 | 4.5 | | | |
| matmul/debug | zllvm | 6.24 | 6.43 | 46.18 | 4.5 | -5.64% [-7.32, -1.82] faster | -10.64% [-10.84, -10.33] faster | 1.40% [-1.03, 5.15] noise |
| matmul/debug | control | 6.69 | 6.90 | 51.49 | 4.5 | 2.02% [-3.40, 4.80] noise | -0.20% [-0.49, -0.14] faster | -0.35% [-2.47, 5.53] noise |
| matmul/release | base | 17.63 | 18.13 | 149.57 | 5.9 | | | |
| matmul/release | zllvm | 15.50 | 16.06 | 121.93 | 6.0 | -12.29% [-12.71, -9.48] faster | -18.51% [-18.72, -18.47] faster | 1.60% [-2.54, 2.93] noise |
| matmul/release | control | 17.62 | 18.53 | 149.58 | 6.0 | -1.37% [-4.11, 2.52] noise | 0.02% [-0.29, 0.14] noise | 1.07% [-3.20, 3.47] noise |
| sort/debug | base | 7.97 | 8.28 | 63.71 | 4.6 | | | |
| sort/debug | zllvm | 7.22 | 8.22 | 54.94 | 4.5 | -7.35% [-12.32, -1.88] faster | -13.77% [-14.07, -13.51] faster | -2.01% [-3.09, -0.34] faster |
| sort/debug | control | 7.70 | 8.12 | 63.57 | 4.6 | -2.71% [-4.56, -0.70] faster | 0.33% [-0.33, 0.46] noise | 0.00% [-0.67, 1.37] noise |
| sort/release | base | 29.56 | 31.71 | 254.00 | 6.4 | | | |
| sort/release | zllvm | 25.05 | 26.00 | 200.07 | 6.6 | -15.28% [-21.14, -14.43] faster | -21.28% [-21.30, -21.10] faster | 3.16% [-2.76, 3.42] noise |
| sort/release | control | 29.79 | 31.70 | 254.01 | 6.5 | -0.78% [-3.55, 2.20] noise | 0.05% [-0.16, 0.12] noise | 1.22% [-3.46, 6.41] noise |
| hashmap/debug | base | 7.60 | 8.50 | 59.67 | 4.6 | | | |
| hashmap/debug | zllvm | 7.08 | 7.96 | 51.80 | 4.6 | -6.81% [-14.33, 3.32] noise | -12.89% [-12.95, -12.65] faster | 1.36% [-1.01, 2.08] noise |
| hashmap/debug | control | 7.55 | 7.99 | 59.52 | 4.7 | -2.89% [-10.44, 3.61] noise | 0.36% [-0.26, 0.38] noise | 1.34% [-1.68, 3.10] noise |
| hashmap/release | base | 25.56 | 26.17 | 206.71 | 6.4 | | | |
| hashmap/release | zllvm | 21.76 | 22.72 | 167.11 | 6.5 | -13.26% [-16.59, -12.15] faster | -19.12% [-19.23, -19.03] faster | -1.24% [-3.40, 1.70] noise |
| hashmap/release | control | 25.95 | 26.92 | 206.66 | 6.5 | 1.30% [-0.86, 2.83] noise | 0.01% [-0.03, 0.06] noise | -1.46% [-3.47, 5.17] noise |
| containers/debug | base | 57.31 | 64.27 | 685.68 | 17.4 | | | |
| containers/debug | zllvm | 42.71 | 45.58 | 490.46 | 17.5 | -27.69% [-28.13, -25.32] faster | -28.43% [-28.51, -28.33] faster | 0.72% [-0.97, 3.15] noise |
| containers/debug | control | 55.04 | 62.61 | 684.80 | 17.7 | -2.04% [-7.51, -0.25] faster | -0.09% [-0.17, 0.14] noise | 1.62% [-0.96, 4.91] noise |
| containers/release | base | 185.64 | 207.70 | 1758.34 | 16.6 | | | |
| containers/release | zllvm | 141.76 | 161.75 | 1308.54 | 17.0 | -23.03% [-26.02, -17.27] faster | -25.57% [-25.60, -25.53] faster | 0.18% [-1.74, 3.90] noise |
| containers/release | control | 175.55 | 203.04 | 1759.28 | 16.8 | -1.77% [-6.35, -0.75] faster | 0.06% [0.03, 0.18] slower | 1.69% [-3.51, 3.12] noise |
| blake3/debug | base | 297.62 | 344.72 | 3990.31 | 23.0 | | | |
| blake3/debug | zllvm | 279.56 | 304.97 | 2720.89 | 23.3 | -6.72% [-11.22, -6.28] faster | -31.82% [-31.84, -31.81] faster | 1.36% [-0.07, 2.70] noise |
| blake3/debug | control | 303.22 | 326.06 | 3991.09 | 23.2 | -1.05% [-5.00, 6.52] noise | 0.01% [-0.03, 0.03] noise | 0.20% [-0.20, 1.23] noise |
| blake3/release | base | 199.72 | 206.54 | 2359.28 | 9.1 | | | |
| blake3/release | zllvm | 152.58 | 155.42 | 1852.31 | 9.0 | -22.14% [-24.44, -21.57] faster | -21.48% [-21.56, -21.47] faster | -0.69% [-1.21, 0.00] noise |
| blake3/release | control | 200.29 | 209.58 | 2359.69 | 9.3 | 0.57% [-3.47, 3.54] noise | 0.01% [-0.03, 0.06] noise | 2.06% [0.85, 2.74] slower |
| zig_lang/debug | base | 678.58 | 691.94 | 8444.37 | 127.8 | | | |
| zig_lang/debug | zllvm | 551.40 | 558.63 | 6419.07 | 128.8 | -19.50% [-21.05, -15.90] faster | -23.99% [-24.02, -23.98] faster | 3.20% [0.41, 4.79] slower |
| zig_lang/debug | control | 664.74 | 691.03 | 8446.43 | 126.6 | 0.24% [-3.95, 1.23] noise | -0.00% [-0.02, 0.09] noise | 1.60% [-2.81, 3.89] noise |
| zig_lang/release | base | 4035.06 | 4128.05 | 40439.17 | 190.7 | | | |
| zig_lang/release | zllvm | 3141.28 | 3165.99 | 30462.05 | 185.9 | -22.07% [-23.34, -20.92] faster | -24.69% [-24.70, -24.66] faster | -1.58% [-3.83, 2.01] noise |
| zig_lang/release | control | 3994.85 | 4069.53 | 40438.67 | 186.3 | -0.72% [-1.74, -0.13] faster | -0.02% [-0.03, 0.00] noise | -1.51% [-3.25, 2.45] noise |
| zig_collections/debug | base | 688.26 | 705.46 | 8484.87 | 127.8 | | | |
| zig_collections/debug | zllvm | 553.32 | 563.59 | 6456.97 | 128.0 | -20.01% [-21.93, -18.89] faster | -23.90% [-23.93, -23.86] faster | 0.11% [-2.65, 3.01] noise |
| zig_collections/debug | control | 679.68 | 709.98 | 8495.56 | 128.1 | -0.78% [-2.61, 1.94] noise | 0.08% [0.05, 0.14] slower | 0.22% [-0.13, 3.09] noise |
| zig_collections/release | base | 4101.11 | 4206.77 | 41891.50 | 195.3 | | | |
| zig_collections/release | zllvm | 3266.66 | 3349.03 | 31612.34 | 195.7 | -20.65% [-20.88, -19.82] faster | -24.54% [-24.54, -24.51] faster | 0.18% [-4.56, 3.64] noise |
| zig_collections/release | control | 4099.45 | 4204.04 | 41883.72 | 193.9 | -0.19% [-0.90, 0.85] noise | -0.01% [-0.03, 0.01] noise | 0.08% [-2.57, 2.80] noise |
| zig_parser/debug | base | 741.82 | 790.54 | 9492.61 | 141.4 | | | |
| zig_parser/debug | zllvm | 614.74 | 637.92 | 7206.56 | 141.8 | -17.16% [-21.47, -16.91] faster | -24.07% [-24.10, -24.00] faster | 0.33% [-0.60, 2.69] noise |
| zig_parser/debug | control | 756.25 | 840.91 | 9490.85 | 141.8 | -0.02% [-3.31, 4.48] noise | 0.01% [-0.03, 0.07] noise | 0.20% [-1.14, 2.71] noise |
| zig_parser/release | base | 4495.90 | 4665.00 | 45267.58 | 220.8 | | | |
| zig_parser/release | zllvm | 3556.35 | 3646.98 | 34098.27 | 217.3 | -21.17% [-21.30, -20.77] faster | -24.66% [-24.69, -24.65] faster | -0.82% [-2.56, 0.09] noise |
| zig_parser/release | control | 4473.99 | 4790.31 | 45256.92 | 219.1 | 0.02% [-0.52, 0.79] noise | -0.00% [-0.03, 0.01] noise | -0.46% [-1.86, 1.23] noise |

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

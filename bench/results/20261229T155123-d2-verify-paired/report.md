# Benchmark run 20261229T155123

`tools/bench.zig`, 7 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: startup,compile,stages.
Commit `d8d49633513a68f55b721fc144f70785a56ee61b`; hashes, host and samples are in `raw.json`. Load 65.5 at the start, 65.5 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `base`

Geometric mean over the cases of (median of the side / median of `base`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| startup debug | zllvm | wall | 1.664 | 0 | 1 | 0 |
| startup debug | zllvm | instructions | 1.003 | 0 | 1 | 0 |
| startup debug | zllvm | peak memory | 1.011 | 0 | 1 | 0 |
| startup debug | control | wall | 1.545 | 0 | 1 | 0 |
| startup debug | control | instructions | 1.000 | 0 | 1 | 0 |
| startup debug | control | peak memory | 0.978 | 1 | 0 | 0 |
| startup release | zllvm | wall | 0.667 | 0 | 1 | 0 |
| startup release | zllvm | instructions | 1.003 | 0 | 1 | 0 |
| startup release | zllvm | peak memory | 0.981 | 0 | 1 | 0 |
| startup release | control | wall | 1.028 | 0 | 1 | 0 |
| startup release | control | instructions | 1.008 | 0 | 1 | 0 |
| startup release | control | peak memory | 0.995 | 0 | 1 | 0 |
| compile debug | zllvm | wall | 0.971 | 3 | 16 | 2 |
| compile debug | zllvm | instructions | 0.973 | 21 | 0 | 0 |
| compile debug | zllvm | peak memory | 1.002 | 1 | 18 | 2 |
| compile debug | control | wall | 1.056 | 1 | 18 | 2 |
| compile debug | control | instructions | 1.001 | 1 | 19 | 1 |
| compile debug | control | peak memory | 0.993 | 3 | 18 | 0 |
| compile release | zllvm | wall | 0.987 | 1 | 17 | 3 |
| compile release | zllvm | instructions | 1.001 | 0 | 16 | 5 |
| compile release | zllvm | peak memory | 1.010 | 1 | 15 | 5 |
| compile release | control | wall | 0.963 | 3 | 15 | 3 |
| compile release | control | instructions | 1.000 | 2 | 18 | 1 |
| compile release | control | peak memory | 0.988 | 4 | 17 | 0 |

## startup

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| empty/debug | base | 13.44 | 35.75 | 34.72 | 2.8 | | | |
| empty/debug | zllvm | 22.37 | 42.82 | 34.83 | 2.9 | 12.12% [-15.80, 71.94] noise | 0.32% [-1.84, 2.14] noise | 1.09% [-2.17, 2.78] noise |
| empty/debug | control | 20.77 | 30.87 | 34.73 | 2.8 | 0.59% [-6.74, 20.21] noise | 0.49% [-0.79, 1.40] noise | -1.11% [-2.22, -1.09] faster |
| empty/release | base | 20.43 | 164.91 | 38.12 | 3.3 | | | |
| empty/release | zllvm | 13.63 | 25.05 | 38.24 | 3.3 | -4.90% [-77.26, 4.22] noise | -0.00% [-0.38, 1.20] noise | -2.35% [-4.67, 1.42] noise |
| empty/release | control | 21.00 | 29.55 | 38.42 | 3.3 | -6.43% [-64.18, 2.83] noise | 0.68% [-0.52, 1.21] noise | -0.47% [-2.31, 0.95] noise |

## compile

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| int_arith/debug | base | 29.25 | 67.40 | 84.51 | 5.1 | | | |
| int_arith/debug | zllvm | 29.16 | 34.82 | 81.39 | 5.3 | -8.12% [-56.35, 20.44] noise | -3.63% [-3.86, -3.60] faster | 1.52% [0.30, 3.38] slower |
| int_arith/debug | control | 26.81 | 55.60 | 84.48 | 5.3 | -1.18% [-11.27, 27.04] noise | -0.31% [-0.82, 0.04] noise | 0.30% [-0.62, 6.69] noise |
| int_arith/release | base | 68.60 | 143.58 | 448.29 | 6.9 | | | |
| int_arith/release | zllvm | 64.80 | 144.11 | 448.29 | 7.0 | -5.71% [-16.91, 9.11] noise | 0.23% [-0.08, 0.82] noise | 1.58% [-1.35, 8.73] noise |
| int_arith/release | control | 76.47 | 91.30 | 448.04 | 6.8 | 0.86% [-33.54, 11.47] noise | -0.07% [-0.09, 0.03] noise | -2.47% [-3.15, 4.27] noise |
| fp_arith/debug | base | 24.95 | 44.90 | 77.98 | 5.0 | | | |
| fp_arith/debug | zllvm | 20.05 | 46.96 | 75.85 | 5.1 | 3.14% [-2.72, 14.12] noise | -2.58% [-3.29, -2.42] faster | 1.87% [-0.95, 4.13] noise |
| fp_arith/debug | control | 22.27 | 110.43 | 78.27 | 5.0 | 2.14% [-6.16, 53.63] noise | 0.19% [-0.41, 1.51] noise | -0.93% [-1.53, 2.22] noise |
| fp_arith/release | base | 52.60 | 128.84 | 299.81 | 6.6 | | | |
| fp_arith/release | zllvm | 50.43 | 78.79 | 299.77 | 6.8 | -4.69% [-38.13, 3.02] noise | 0.10% [-0.04, 0.17] noise | 0.70% [-0.46, 3.77] noise |
| fp_arith/release | control | 50.68 | 107.51 | 299.67 | 6.5 | -2.93% [-13.18, 3.36] noise | -0.06% [-0.17, 0.00] noise | -1.44% [-4.17, 0.93] noise |
| abi/debug | base | 44.02 | 95.14 | 189.36 | 5.8 | | | |
| abi/debug | zllvm | 58.71 | 116.94 | 182.40 | 5.8 | 11.20% [2.88, 33.79] slower | -3.36% [-4.01, -3.17] faster | 1.62% [-0.80, 2.43] noise |
| abi/debug | control | 47.74 | 93.01 | 189.25 | 5.8 | 7.59% [-4.64, 13.78] noise | -0.20% [-0.29, 0.67] noise | 1.10% [-1.35, 1.91] noise |
| abi/release | base | 168.65 | 195.36 | 1048.01 | 8.3 | | | |
| abi/release | zllvm | 167.96 | 212.65 | 1049.57 | 8.5 | 6.26% [-9.91, 15.63] noise | 0.14% [0.03, 0.19] slower | 3.49% [-4.13, 5.82] noise |
| abi/release | control | 147.17 | 227.05 | 1048.33 | 8.3 | -3.77% [-9.77, 10.78] noise | 0.06% [-0.02, 0.14] noise | -0.56% [-3.98, 7.57] noise |
| control_flow/debug | base | 21.46 | 36.27 | 85.77 | 5.2 | | | |
| control_flow/debug | zllvm | 20.79 | 47.08 | 83.10 | 5.3 | -1.23% [-10.65, 13.69] noise | -3.07% [-3.20, -2.69] faster | -0.30% [-2.10, 4.86] noise |
| control_flow/debug | control | 20.41 | 41.08 | 85.69 | 5.3 | -16.90% [-21.56, 19.06] noise | -0.01% [-0.25, 0.30] noise | 1.54% [-2.02, 5.36] noise |
| control_flow/release | base | 69.11 | 111.05 | 384.47 | 8.0 | | | |
| control_flow/release | zllvm | 75.02 | 80.18 | 384.49 | 8.3 | -0.46% [-11.15, 7.97] noise | 0.05% [-0.04, 0.17] noise | 4.54% [1.34, 5.29] slower |
| control_flow/release | control | 66.43 | 88.48 | 384.00 | 7.9 | 4.28% [-11.68, 13.06] noise | -0.11% [-0.20, 0.13] noise | 0.00% [-4.31, 3.33] noise |
| memory/debug | base | 22.40 | 42.58 | 116.87 | 6.6 | | | |
| memory/debug | zllvm | 21.90 | 45.90 | 111.69 | 6.5 | -5.68% [-8.37, 14.53] noise | -4.52% [-4.98, -4.33] faster | -1.87% [-4.84, -0.72] faster |
| memory/debug | control | 25.11 | 56.43 | 116.81 | 6.4 | 8.22% [-8.17, 12.06] noise | 0.08% [-0.33, 0.26] noise | -2.15% [-7.03, -0.72] faster |
| memory/release | base | 142.54 | 231.65 | 1246.18 | 11.4 | | | |
| memory/release | zllvm | 152.60 | 228.46 | 1244.22 | 11.4 | 2.65% [-2.11, 12.11] noise | -0.08% [-0.09, 0.10] noise | -0.96% [-2.08, 2.16] noise |
| memory/release | control | 147.49 | 225.26 | 1245.34 | 11.2 | 1.94% [-1.31, 14.00] noise | 0.22% [-0.76, 0.61] noise | -0.83% [-3.38, -0.28] faster |
| link/debug | base | 35.57 | 61.79 | 101.40 | 4.5 | | | |
| link/debug | zllvm | 39.03 | 62.39 | 100.38 | 4.5 | 1.82% [-13.41, 33.08] noise | -1.01% [-2.33, -0.16] faster | -2.70% [-3.45, 1.04] noise |
| link/debug | control | 30.98 | 73.93 | 101.06 | 4.6 | -6.49% [-16.47, 0.37] noise | -0.15% [-1.10, 0.12] noise | -0.69% [-1.35, 1.72] noise |
| link/release | base | 55.38 | 99.17 | 190.31 | 5.9 | | | |
| link/release | zllvm | 57.82 | 96.89 | 190.43 | 5.8 | 4.41% [-12.39, 5.43] noise | 0.16% [0.04, 0.78] slower | -0.80% [-4.18, 1.07] noise |
| link/release | control | 57.50 | 129.77 | 189.36 | 5.8 | 15.97% [0.07, 25.64] slower | 0.01% [-0.50, 0.24] noise | -0.53% [-2.10, 0.27] noise |
| cxx/debug | base | 103.70 | 160.39 | 753.68 | 20.2 | | | |
| cxx/debug | zllvm | 87.18 | 136.06 | 706.97 | 20.1 | -2.11% [-25.87, -1.09] faster | -6.21% [-6.43, -6.01] faster | 0.39% [0.15, 1.18] slower |
| cxx/debug | control | 110.14 | 150.02 | 753.38 | 19.6 | 4.23% [-14.10, 48.33] noise | -0.03% [-0.13, 0.11] noise | -2.37% [-3.10, -1.18] faster |
| cxx/release | base | 310.18 | 421.16 | 1972.36 | 18.5 | | | |
| cxx/release | zllvm | 293.53 | 317.78 | 1974.31 | 18.6 | -0.48% [-22.85, 2.47] noise | -0.00% [-0.15, 0.14] noise | -1.32% [-3.01, 1.78] noise |
| cxx/release | control | 278.02 | 313.85 | 1971.40 | 18.5 | -7.01% [-26.93, -1.01] faster | -0.10% [-0.25, -0.03] faster | -0.84% [-1.70, 0.51] noise |
| threads/debug | base | 14.46 | 42.57 | 55.69 | 4.6 | | | |
| threads/debug | zllvm | 14.85 | 25.69 | 54.64 | 4.6 | -5.97% [-28.10, 7.61] noise | -1.90% [-2.42, -1.26] faster | -0.67% [-1.99, 4.21] noise |
| threads/debug | control | 17.14 | 59.19 | 56.14 | 4.6 | 6.55% [-0.12, 44.29] noise | 0.81% [-0.68, 1.95] noise | 0.67% [-3.99, 2.46] noise |
| threads/release | base | 29.27 | 49.11 | 136.26 | 5.9 | | | |
| threads/release | zllvm | 38.99 | 72.85 | 136.64 | 6.0 | 7.71% [1.79, 48.19] slower | 0.28% [0.08, 0.35] slower | 1.87% [-3.45, 3.72] noise |
| threads/release | control | 29.61 | 43.74 | 136.47 | 5.7 | -0.29% [-0.82, 17.49] noise | -0.11% [-0.57, 0.31] noise | -3.45% [-4.27, -0.00] faster |
| vec/debug | base | 23.44 | 38.23 | 98.31 | 5.7 | | | |
| vec/debug | zllvm | 18.55 | 28.14 | 95.12 | 5.7 | -9.44% [-30.79, 6.98] noise | -3.27% [-3.35, -3.03] faster | -0.28% [-1.90, 1.10] noise |
| vec/debug | control | 20.31 | 42.41 | 98.53 | 5.5 | 2.66% [-17.13, 17.16] noise | 0.24% [-0.15, 0.26] noise | -2.79% [-5.42, -1.60] faster |
| vec/release | base | 89.98 | 101.87 | 763.34 | 9.8 | | | |
| vec/release | zllvm | 93.83 | 148.10 | 764.08 | 10.2 | 3.30% [0.62, 32.17] slower | 0.11% [-0.00, 0.20] noise | 1.94% [0.62, 2.91] slower |
| vec/release | control | 111.68 | 146.98 | 763.66 | 9.8 | 11.28% [-1.41, 53.67] noise | 0.00% [-0.07, 0.18] noise | 0.97% [-4.63, 2.98] noise |
| errors/debug | base | 16.72 | 41.16 | 59.12 | 4.6 | | | |
| errors/debug | zllvm | 19.03 | 23.24 | 58.01 | 4.7 | 13.82% [-11.38, 31.86] noise | -2.30% [-2.48, -0.56] faster | 1.03% [-0.68, 5.30] noise |
| errors/debug | control | 14.77 | 39.08 | 58.96 | 4.5 | -5.57% [-12.49, 8.51] noise | -0.28% [-1.17, 0.57] noise | -0.34% [-1.37, 0.71] noise |
| errors/release | base | 29.77 | 59.85 | 130.18 | 5.9 | | | |
| errors/release | zllvm | 31.10 | 38.87 | 130.89 | 5.8 | 7.48% [-14.09, 9.03] noise | 0.54% [-0.38, 0.65] noise | -0.78% [-1.87, 2.39] noise |
| errors/release | control | 31.66 | 40.05 | 130.60 | 5.8 | -3.39% [-17.58, 16.65] noise | 0.29% [-0.17, 0.40] noise | 1.35% [-3.36, 2.66] noise |
| nbody/debug | base | 21.58 | 40.54 | 60.78 | 4.7 | | | |
| nbody/debug | zllvm | 19.30 | 40.30 | 59.86 | 4.7 | 0.85% [-18.79, 49.89] noise | -2.13% [-2.44, -1.01] faster | 0.34% [-2.56, 2.02] noise |
| nbody/debug | control | 23.46 | 47.05 | 61.18 | 4.7 | 1.57% [-2.36, 39.80] noise | 0.01% [-0.52, 1.55] noise | -0.33% [-2.92, 0.68] noise |
| nbody/release | base | 45.73 | 149.84 | 274.39 | 6.7 | | | |
| nbody/release | zllvm | 47.57 | 62.25 | 274.67 | 6.8 | 0.39% [-9.70, 13.71] noise | 0.03% [-0.04, 0.57] noise | 3.31% [-0.47, 5.57] noise |
| nbody/release | control | 44.98 | 62.80 | 274.96 | 6.7 | 4.35% [-1.65, 18.59] noise | 0.20% [0.03, 0.38] slower | 0.00% [-1.64, 6.81] noise |
| perm/debug | base | 14.00 | 28.24 | 49.00 | 4.5 | | | |
| perm/debug | zllvm | 18.16 | 27.97 | 48.31 | 4.5 | 5.81% [-2.55, 30.97] noise | -1.66% [-2.02, -0.70] faster | -0.35% [-2.80, 2.14] noise |
| perm/debug | control | 16.24 | 29.94 | 49.20 | 4.4 | 11.71% [3.88, 20.26] slower | 0.83% [0.17, 1.01] slower | -0.35% [-3.17, 1.75] noise |
| perm/release | base | 37.53 | 108.81 | 145.79 | 6.1 | | | |
| perm/release | zllvm | 37.34 | 51.10 | 146.20 | 6.2 | -14.80% [-50.89, 5.34] noise | 0.10% [-0.21, 0.77] noise | 2.29% [1.02, 6.77] slower |
| perm/release | control | 34.95 | 42.08 | 145.80 | 6.0 | -5.43% [-52.99, -2.10] faster | 0.00% [-0.22, 0.06] noise | 0.52% [-3.82, 1.90] noise |
| mandel/debug | base | 13.01 | 97.51 | 49.19 | 4.4 | | | |
| mandel/debug | zllvm | 14.12 | 75.50 | 48.87 | 4.3 | -12.26% [-23.38, 8.56] noise | -1.20% [-2.05, -0.62] faster | -0.36% [-3.87, 3.68] noise |
| mandel/debug | control | 18.06 | 90.92 | 49.30 | 4.4 | -2.64% [-8.24, 35.07] noise | -0.17% [-0.69, 1.15] noise | 1.45% [-1.76, 2.15] noise |
| mandel/release | base | 22.84 | 39.99 | 81.96 | 5.2 | | | |
| mandel/release | zllvm | 21.50 | 61.97 | 82.43 | 5.3 | 7.94% [-2.29, 52.04] noise | 0.59% [0.08, 1.03] slower | 0.60% [-1.78, 3.98] noise |
| mandel/release | control | 29.35 | 36.44 | 82.07 | 5.3 | 12.16% [8.18, 28.51] slower | 0.11% [-0.20, 0.24] noise | 0.60% [-2.07, 3.67] noise |
| sha256/debug | base | 18.21 | 129.65 | 64.75 | 4.9 | | | |
| sha256/debug | zllvm | 17.70 | 36.53 | 63.08 | 4.9 | -5.24% [-20.59, 44.17] noise | -2.62% [-2.71, -2.23] faster | 0.32% [-2.48, 0.97] noise |
| sha256/debug | control | 19.81 | 91.68 | 64.87 | 4.8 | -14.13% [-28.73, 23.19] noise | 0.20% [-1.08, 0.51] noise | -1.27% [-6.21, 1.95] noise |
| sha256/release | base | 68.33 | 81.29 | 347.55 | 7.4 | | | |
| sha256/release | zllvm | 59.10 | 102.96 | 348.13 | 7.7 | -5.76% [-22.02, 15.66] noise | 0.12% [0.07, 0.54] slower | 3.21% [0.62, 7.11] slower |
| sha256/release | control | 48.41 | 102.48 | 347.66 | 7.2 | -4.71% [-12.46, 26.28] noise | -0.03% [-0.18, 0.15] noise | -1.08% [-8.75, -0.21] faster |
| lz/debug | base | 27.81 | 76.13 | 62.77 | 4.8 | | | |
| lz/debug | zllvm | 17.33 | 44.25 | 61.28 | 4.8 | -11.04% [-45.39, -0.00] faster | -2.31% [-2.75, -1.60] faster | -0.65% [-3.25, 3.65] noise |
| lz/debug | control | 12.99 | 67.27 | 62.76 | 4.8 | -9.52% [-39.06, 14.17] noise | 0.50% [-0.05, 0.78] noise | -0.96% [-2.51, 0.33] noise |
| lz/release | base | 65.93 | 113.44 | 180.33 | 6.6 | | | |
| lz/release | zllvm | 42.27 | 97.45 | 180.20 | 6.6 | -8.75% [-36.15, 2.89] noise | -0.16% [-0.24, 0.34] noise | 1.93% [-1.23, 3.54] noise |
| lz/release | control | 34.58 | 49.09 | 180.12 | 6.6 | -17.94% [-50.70, -2.32] faster | -0.04% [-0.48, 0.20] noise | 1.21% [-2.70, 2.59] noise |
| interp/debug | base | 22.25 | 49.11 | 54.89 | 4.7 | | | |
| interp/debug | zllvm | 19.95 | 45.63 | 54.01 | 4.7 | -5.96% [-10.33, 1.25] noise | -1.67% [-2.25, -1.09] faster | 1.34% [-1.98, 2.78] noise |
| interp/debug | control | 23.38 | 34.41 | 54.82 | 4.7 | -21.46% [-23.83, -2.99] faster | -0.29% [-1.19, -0.10] faster | 1.00% [-0.98, 3.30] noise |
| interp/release | base | 26.27 | 45.19 | 95.01 | 5.7 | | | |
| interp/release | zllvm | 22.54 | 69.22 | 95.18 | 5.7 | -0.61% [-14.18, 26.23] noise | 0.34% [-0.07, 0.51] noise | -0.82% [-2.16, 2.22] noise |
| interp/release | control | 22.83 | 49.62 | 95.21 | 5.7 | -0.03% [-13.82, 21.33] noise | 0.16% [-0.58, 0.37] noise | -2.16% [-4.11, 1.64] noise |
| matmul/debug | base | 15.30 | 56.85 | 54.88 | 4.6 | | | |
| matmul/debug | zllvm | 25.32 | 58.16 | 54.23 | 4.7 | 30.92% [4.64, 68.66] slower | -1.49% [-1.84, -1.19] faster | 2.04% [-1.66, 3.11] noise |
| matmul/debug | control | 28.33 | 63.46 | 55.05 | 4.6 | 16.11% [-21.59, 44.15] noise | 0.24% [-0.59, 0.33] noise | 0.35% [-0.68, 3.06] noise |
| matmul/release | base | 36.97 | 52.67 | 158.02 | 6.3 | | | |
| matmul/release | zllvm | 31.93 | 47.97 | 157.86 | 6.3 | -7.36% [-23.79, -0.32] faster | -0.14% [-0.34, 0.18] noise | -0.50% [-1.46, 2.97] noise |
| matmul/release | control | 34.82 | 50.68 | 158.05 | 6.1 | -3.55% [-7.47, 2.11] noise | -0.04% [-0.31, 0.18] noise | -1.73% [-7.02, -0.25] faster |
| sort/debug | base | 23.63 | 56.73 | 68.96 | 4.9 | | | |
| sort/debug | zllvm | 17.21 | 66.84 | 66.96 | 4.9 | -3.22% [-15.45, 19.59] noise | -2.44% [-3.51, -2.19] faster | -0.95% [-1.93, 2.28] noise |
| sort/debug | control | 21.58 | 48.29 | 68.66 | 4.9 | -0.21% [-18.42, 12.63] noise | -0.16% [-0.68, 0.39] noise | -0.32% [-3.47, 1.95] noise |
| sort/release | base | 55.41 | 81.25 | 270.47 | 6.9 | | | |
| sort/release | zllvm | 54.47 | 74.47 | 270.31 | 7.1 | 4.55% [-13.84, 6.27] noise | -0.05% [-0.36, 0.15] noise | 2.26% [-0.00, 5.67] noise |
| sort/release | control | 54.68 | 90.49 | 269.28 | 6.9 | 5.46% [1.40, 20.25] slower | -0.32% [-0.49, -0.18] faster | -1.81% [-4.11, 4.37] noise |
| hashmap/debug | base | 16.46 | 58.44 | 64.07 | 4.9 | | | |
| hashmap/debug | zllvm | 15.10 | 34.62 | 62.52 | 4.8 | -8.27% [-41.59, -5.96] faster | -2.66% [-3.28, -1.71] faster | -0.00% [-2.22, 2.56] noise |
| hashmap/debug | control | 30.68 | 57.89 | 64.36 | 4.8 | -10.27% [-24.69, 20.44] noise | 0.40% [-0.47, 1.11] noise | -1.60% [-5.40, 2.29] noise |
| hashmap/release | base | 46.08 | 66.53 | 215.88 | 6.9 | | | |
| hashmap/release | zllvm | 60.70 | 100.54 | 216.14 | 7.0 | 24.39% [4.01, 76.78] slower | 0.12% [-0.12, 0.39] noise | 2.08% [0.23, 3.95] slower |
| hashmap/release | control | 46.72 | 57.01 | 216.25 | 6.8 | -4.20% [-9.56, 5.29] noise | 0.17% [-0.13, 0.51] noise | 0.23% [-2.24, 1.86] noise |
| containers/debug | base | 96.34 | 167.75 | 779.74 | 20.4 | | | |
| containers/debug | zllvm | 83.94 | 122.47 | 730.49 | 20.8 | -6.66% [-20.01, 4.05] noise | -6.24% [-6.64, -6.18] faster | 1.61% [-0.69, 3.24] noise |
| containers/debug | control | 112.68 | 139.67 | 779.28 | 20.1 | 2.51% [-15.01, 17.58] noise | 0.14% [-0.32, 0.19] noise | -0.77% [-1.91, 1.14] noise |
| containers/release | base | 273.62 | 293.91 | 1886.77 | 18.6 | | | |
| containers/release | zllvm | 286.27 | 320.35 | 1885.74 | 18.3 | 4.62% [-2.90, 8.45] noise | -0.05% [-0.14, 0.01] noise | -1.85% [-4.46, 0.68] noise |
| containers/release | control | 294.42 | 344.77 | 1886.13 | 18.8 | 2.58% [-1.92, 19.97] noise | -0.07% [-0.13, 0.16] noise | 1.35% [-3.96, 1.98] noise |
| blake3/debug | base | 502.50 | 696.37 | 4175.62 | 25.2 | | | |
| blake3/debug | zllvm | 472.75 | 798.47 | 4078.93 | 25.6 | 5.50% [-5.83, 12.00] noise | -2.23% [-2.29, -2.20] faster | -0.56% [-1.30, 1.00] noise |
| blake3/debug | control | 572.78 | 726.41 | 4171.23 | 24.5 | 2.33% [0.69, 25.30] slower | -0.05% [-0.11, 0.01] noise | -3.10% [-5.36, 3.22] noise |
| blake3/release | base | 343.73 | 527.64 | 2417.76 | 10.2 | | | |
| blake3/release | zllvm | 317.35 | 432.41 | 2416.78 | 9.8 | -10.71% [-20.79, 1.95] noise | 0.04% [-0.16, 0.18] noise | -2.14% [-4.58, -0.32] faster |
| blake3/release | control | 345.57 | 582.85 | 2414.62 | 9.7 | -0.95% [-17.61, 19.00] noise | -0.13% [-0.24, 0.06] noise | -2.91% [-6.65, 0.15] noise |

## Stages of this build, instr

Millions of instructions retired, p50. `process` is launch, dynamic linking and exit; `emit` is code generation and object writing.

| case | read | parse | verify | target | optimize | emit | cleanup | write | process |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| empty/debug | 0.28 | 0.98 | 0.02 | 0.78 | 0.01 | 2.45 | 0.06 | 0.72 | 29.51 |
| empty/release | 0.27 | 0.96 | 0.02 | 0.76 | 1.17 | 4.92 | 0.07 | 0.72 | 29.42 |
| int_arith/debug | 0.30 | 11.66 | 0.01 | 0.66 | 0.01 | 37.59 | 1.16 | 0.74 | 29.51 |
| int_arith/release | 0.33 | 6.72 | 2.65 | 0.64 | 226.88 | 180.02 | 0.76 | 0.80 | 29.55 |
| fp_arith/debug | 0.31 | 10.07 | 0.01 | 0.66 | 0.01 | 33.26 | 1.00 | 0.80 | 29.57 |
| fp_arith/release | 0.30 | 5.92 | 2.27 | 0.66 | 139.93 | 119.50 | 0.67 | 0.81 | 29.65 |
| abi/debug | 0.60 | 26.56 | 0.02 | 1.30 | 0.01 | 90.41 | 2.53 | 1.61 | 59.13 |
| abi/release | 0.74 | 14.44 | 6.37 | 1.33 | 466.51 | 495.41 | 2.01 | 1.64 | 59.41 |
| control_flow/debug | 0.30 | 11.14 | 0.01 | 0.64 | 0.01 | 39.20 | 1.18 | 0.79 | 29.71 |
| control_flow/release | 0.30 | 6.25 | 2.44 | 0.67 | 197.34 | 145.56 | 0.89 | 0.78 | 29.71 |
| memory/debug | 0.31 | 19.00 | 0.01 | 0.63 | 0.01 | 59.64 | 1.85 | 0.79 | 29.48 |
| memory/release | 0.43 | 10.92 | 4.88 | 0.69 | 825.01 | 367.04 | 1.57 | 0.87 | 29.95 |
| link/debug | 0.59 | 8.38 | 0.03 | 1.25 | 0.02 | 28.17 | 0.92 | 1.55 | 58.88 |
| link/release | 0.58 | 5.22 | 1.55 | 1.28 | 60.37 | 59.83 | 0.71 | 1.48 | 58.98 |
| cxx/debug | 0.95 | 171.20 | 0.01 | 0.64 | 0.01 | 487.55 | 15.08 | 1.31 | 29.92 |
| cxx/release | 0.65 | 70.26 | 40.79 | 0.67 | 1316.76 | 511.20 | 2.90 | 0.82 | 29.93 |
| threads/debug | 0.29 | 5.58 | 0.01 | 0.63 | 0.01 | 17.19 | 0.63 | 0.77 | 29.76 |
| threads/release | 0.31 | 3.35 | 1.17 | 0.65 | 47.98 | 52.25 | 0.46 | 0.81 | 29.66 |
| vec/debug | 0.30 | 13.33 | 0.01 | 0.66 | 0.01 | 49.26 | 1.41 | 0.78 | 29.57 |
| vec/release | 0.30 | 9.68 | 4.19 | 0.63 | 332.03 | 384.75 | 1.47 | 0.82 | 29.59 |
| errors/debug | 0.30 | 6.59 | 0.01 | 0.63 | 0.01 | 19.13 | 0.67 | 0.82 | 29.59 |
| errors/release | 0.30 | 3.85 | 1.33 | 0.63 | 44.02 | 50.03 | 0.45 | 0.83 | 29.72 |
| nbody/debug | 0.29 | 6.56 | 0.01 | 0.63 | 0.01 | 21.13 | 0.71 | 0.82 | 29.46 |
| nbody/release | 0.29 | 4.22 | 1.45 | 0.67 | 133.52 | 103.46 | 0.59 | 0.77 | 29.46 |
| perm/debug | 0.29 | 3.78 | 0.01 | 0.63 | 0.01 | 12.97 | 0.48 | 0.79 | 29.37 |
| perm/release | 0.29 | 2.61 | 0.84 | 0.65 | 50.69 | 60.16 | 0.44 | 0.72 | 29.64 |
| mandel/debug | 0.28 | 3.85 | 0.01 | 0.62 | 0.01 | 13.11 | 0.44 | 0.74 | 29.51 |
| mandel/release | 0.29 | 2.66 | 0.80 | 0.68 | 21.74 | 25.77 | 0.30 | 0.72 | 29.50 |
| sha256/debug | 0.29 | 7.61 | 0.01 | 0.62 | 0.01 | 23.31 | 0.81 | 0.79 | 29.72 |
| sha256/release | 0.29 | 4.70 | 1.70 | 0.68 | 208.07 | 101.53 | 0.74 | 0.77 | 29.86 |
| lz/debug | 0.29 | 7.65 | 0.01 | 0.66 | 0.01 | 21.45 | 0.81 | 0.81 | 29.69 |
| lz/release | 0.29 | 4.59 | 1.72 | 0.67 | 83.51 | 59.04 | 0.55 | 0.72 | 29.45 |
| interp/debug | 0.29 | 5.38 | 0.01 | 0.64 | 0.01 | 16.83 | 0.61 | 0.76 | 29.54 |
| interp/release | 0.29 | 3.55 | 1.13 | 0.65 | 30.40 | 28.82 | 0.40 | 0.72 | 29.75 |
| matmul/debug | 0.29 | 5.01 | 0.01 | 0.64 | 0.01 | 17.37 | 0.59 | 0.77 | 29.52 |
| matmul/release | 0.29 | 3.23 | 1.09 | 0.68 | 62.27 | 60.07 | 0.46 | 0.72 | 29.27 |
| sort/debug | 0.31 | 8.29 | 0.01 | 0.66 | 0.01 | 26.34 | 0.87 | 0.76 | 29.55 |
| sort/release | 0.29 | 5.05 | 2.07 | 0.68 | 119.93 | 111.16 | 0.66 | 0.74 | 29.71 |
| hashmap/debug | 0.30 | 7.61 | 0.01 | 0.63 | 0.01 | 22.80 | 0.78 | 0.76 | 29.46 |
| hashmap/release | 0.29 | 4.73 | 1.78 | 0.67 | 101.84 | 76.42 | 0.55 | 0.72 | 29.93 |
| containers/debug | 0.98 | 178.15 | 0.01 | 0.66 | 0.01 | 504.91 | 15.61 | 1.34 | 30.37 |
| containers/release | 0.55 | 71.24 | 42.41 | 0.68 | 1245.32 | 492.20 | 3.00 | 0.79 | 29.96 |
| blake3/debug | 2.48 | 320.01 | 0.06 | 3.32 | 0.03 | 3567.36 | 36.03 | 4.49 | 148.04 |
| blake3/release | 2.13 | 29.95 | 12.93 | 3.33 | 1245.46 | 967.40 | 3.78 | 4.02 | 147.58 |

## Stages of this build, wall

Milliseconds, p50. `process` is launch, dynamic linking and exit; `emit` is code generation and object writing.

| case | read | parse | verify | target | optimize | emit | cleanup | write | process |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| empty/debug | 1.11 | 0.27 | 0.01 | 0.16 | 0.00 | 0.48 | 0.02 | 0.21 | 12.62 |
| empty/release | 0.37 | 0.19 | 0.00 | 0.16 | 0.26 | 0.86 | 0.02 | 0.21 | 14.11 |
| int_arith/debug | 1.52 | 1.41 | 0.01 | 0.14 | 0.00 | 4.98 | 0.18 | 0.24 | 24.16 |
| int_arith/release | 0.44 | 0.81 | 0.31 | 0.13 | 25.63 | 18.69 | 0.16 | 0.33 | 9.67 |
| fp_arith/debug | 0.32 | 1.26 | 0.01 | 0.14 | 0.00 | 4.26 | 0.16 | 0.25 | 13.10 |
| fp_arith/release | 0.17 | 0.73 | 0.28 | 0.14 | 18.81 | 13.83 | 0.15 | 0.30 | 10.52 |
| abi/debug | 0.45 | 3.13 | 0.01 | 0.28 | 0.00 | 14.20 | 0.42 | 0.56 | 22.95 |
| abi/release | 2.91 | 1.82 | 0.74 | 0.28 | 53.53 | 50.65 | 0.41 | 0.55 | 24.84 |
| control_flow/debug | 0.23 | 1.54 | 0.01 | 0.16 | 0.00 | 5.16 | 0.18 | 0.27 | 8.69 |
| control_flow/release | 0.28 | 0.77 | 0.30 | 0.14 | 30.02 | 21.21 | 0.19 | 0.32 | 10.93 |
| memory/debug | 0.48 | 2.22 | 0.01 | 0.14 | 0.00 | 9.10 | 0.29 | 0.24 | 14.42 |
| memory/release | 0.82 | 1.20 | 0.55 | 0.18 | 89.20 | 37.78 | 0.33 | 0.30 | 15.56 |
| link/debug | 0.76 | 1.43 | 0.01 | 0.26 | 0.01 | 4.62 | 0.21 | 0.48 | 25.68 |
| link/release | 0.57 | 0.88 | 0.26 | 0.26 | 11.14 | 10.45 | 0.20 | 0.47 | 23.83 |
| cxx/debug | 0.27 | 18.82 | 0.01 | 0.15 | 0.00 | 56.84 | 1.93 | 0.36 | 12.25 |
| cxx/release | 0.26 | 6.72 | 4.04 | 0.16 | 196.48 | 67.56 | 0.59 | 0.31 | 19.03 |
| threads/debug | 0.22 | 0.84 | 0.00 | 0.13 | 0.00 | 2.74 | 0.13 | 0.25 | 9.16 |
| threads/release | 0.23 | 0.51 | 0.18 | 0.15 | 8.58 | 7.74 | 0.12 | 0.28 | 9.06 |
| vec/debug | 0.48 | 1.58 | 0.01 | 0.14 | 0.00 | 6.72 | 0.22 | 0.29 | 13.37 |
| vec/release | 0.15 | 1.11 | 0.48 | 0.13 | 36.48 | 36.77 | 0.29 | 0.27 | 10.70 |
| errors/debug | 0.39 | 0.93 | 0.00 | 0.13 | 0.00 | 3.45 | 0.14 | 0.26 | 10.25 |
| errors/release | 0.36 | 0.55 | 0.19 | 0.13 | 8.45 | 8.05 | 0.12 | 0.31 | 14.50 |
| nbody/debug | 0.60 | 0.92 | 0.01 | 0.13 | 0.00 | 3.28 | 0.13 | 0.25 | 10.34 |
| nbody/release | 0.29 | 0.59 | 0.23 | 0.19 | 17.25 | 11.43 | 0.13 | 0.28 | 8.96 |
| perm/debug | 0.19 | 0.72 | 0.01 | 0.13 | 0.00 | 2.37 | 0.10 | 0.24 | 11.33 |
| perm/release | 0.30 | 0.43 | 0.15 | 0.14 | 11.54 | 11.33 | 0.12 | 0.30 | 11.10 |
| mandel/debug | 0.23 | 0.66 | 0.00 | 0.13 | 0.00 | 2.98 | 0.10 | 0.24 | 12.56 |
| mandel/release | 0.09 | 0.44 | 0.13 | 0.13 | 4.99 | 5.00 | 0.09 | 0.24 | 10.58 |
| sha256/debug | 0.17 | 1.01 | 0.00 | 0.13 | 0.00 | 4.53 | 0.16 | 0.25 | 11.60 |
| sha256/release | 0.25 | 0.65 | 0.23 | 0.15 | 29.09 | 12.20 | 0.17 | 0.29 | 16.51 |
| lz/debug | 0.29 | 0.99 | 0.00 | 0.14 | 0.00 | 3.33 | 0.14 | 0.29 | 25.11 |
| lz/release | 0.35 | 0.63 | 0.24 | 0.14 | 18.10 | 8.48 | 0.13 | 0.29 | 13.18 |
| interp/debug | 0.22 | 0.80 | 0.00 | 0.14 | 0.00 | 2.64 | 0.13 | 0.25 | 8.02 |
| interp/release | 0.50 | 0.53 | 0.17 | 0.13 | 5.56 | 5.54 | 0.11 | 0.24 | 16.58 |
| matmul/debug | 0.16 | 0.76 | 0.00 | 0.13 | 0.00 | 2.76 | 0.12 | 0.24 | 18.22 |
| matmul/release | 0.15 | 0.47 | 0.16 | 0.13 | 9.86 | 8.20 | 0.11 | 0.28 | 20.88 |
| sort/debug | 0.28 | 1.07 | 0.00 | 0.14 | 0.00 | 3.77 | 0.15 | 0.24 | 14.48 |
| sort/release | 0.13 | 0.66 | 0.26 | 0.13 | 21.41 | 15.05 | 0.15 | 0.27 | 14.47 |
| hashmap/debug | 0.19 | 1.03 | 0.00 | 0.13 | 0.00 | 4.39 | 0.16 | 0.23 | 9.90 |
| hashmap/release | 0.17 | 0.62 | 0.24 | 0.13 | 23.66 | 11.14 | 0.14 | 0.26 | 19.83 |
| containers/debug | 0.36 | 19.66 | 0.01 | 0.17 | 0.00 | 60.00 | 1.94 | 0.45 | 10.69 |
| containers/release | 0.28 | 7.12 | 4.57 | 0.17 | 179.87 | 66.41 | 0.62 | 0.29 | 14.26 |
| blake3/debug | 2.51 | 36.03 | 0.04 | 0.79 | 0.01 | 376.56 | 4.62 | 1.39 | 90.94 |
| blake3/release | 4.35 | 4.43 | 1.64 | 0.76 | 144.38 | 101.86 | 0.85 | 1.36 | 126.72 |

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

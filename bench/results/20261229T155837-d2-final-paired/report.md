# Benchmark run 20261229T155837

`tools/bench.zig`, 7 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: startup,compile,stages.
Commit `83fdc0733c5fed1bb520fb07d8bb16d65076a784`; hashes, host and samples are in `raw.json`. Load 30.5 at the start, 30.5 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `base`

Geometric mean over the cases of (median of the side / median of `base`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| startup debug | zllvm | wall | 0.921 | 0 | 1 | 0 |
| startup debug | zllvm | instructions | 0.998 | 0 | 1 | 0 |
| startup debug | zllvm | peak memory | 1.000 | 0 | 1 | 0 |
| startup debug | control | wall | 1.008 | 0 | 1 | 0 |
| startup debug | control | instructions | 1.000 | 0 | 1 | 0 |
| startup debug | control | peak memory | 1.000 | 0 | 1 | 0 |
| startup release | zllvm | wall | 1.006 | 0 | 1 | 0 |
| startup release | zllvm | instructions | 1.000 | 0 | 1 | 0 |
| startup release | zllvm | peak memory | 1.023 | 0 | 1 | 0 |
| startup release | control | wall | 1.053 | 0 | 1 | 0 |
| startup release | control | instructions | 1.002 | 0 | 1 | 0 |
| startup release | control | peak memory | 0.991 | 0 | 1 | 0 |
| compile debug | zllvm | wall | 0.974 | 6 | 15 | 0 |
| compile debug | zllvm | instructions | 0.972 | 20 | 1 | 0 |
| compile debug | zllvm | peak memory | 0.998 | 5 | 15 | 1 |
| compile debug | control | wall | 1.005 | 1 | 18 | 2 |
| compile debug | control | instructions | 1.001 | 2 | 18 | 1 |
| compile debug | control | peak memory | 0.999 | 1 | 20 | 0 |
| compile release | zllvm | wall | 0.999 | 1 | 18 | 2 |
| compile release | zllvm | instructions | 1.001 | 1 | 17 | 3 |
| compile release | zllvm | peak memory | 1.008 | 2 | 17 | 2 |
| compile release | control | wall | 0.997 | 1 | 20 | 0 |
| compile release | control | instructions | 1.001 | 1 | 17 | 3 |
| compile release | control | peak memory | 0.999 | 1 | 19 | 1 |

## startup

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| empty/debug | base | 7.62 | 15.53 | 34.44 | 2.9 | | | |
| empty/debug | zllvm | 7.02 | 15.77 | 34.38 | 2.9 | -0.88% [-6.34, 4.67] noise | 0.01% [-1.60, 1.40] noise | 0.55% [-2.22, 2.19] noise |
| empty/debug | control | 7.69 | 16.29 | 34.42 | 2.9 | -1.56% [-5.47, 12.83] noise | 1.12% [-1.52, 2.31] noise | 0.00% [-1.61, 1.67] noise |
| empty/release | base | 7.68 | 10.85 | 37.86 | 3.3 | | | |
| empty/release | zllvm | 7.73 | 8.69 | 37.87 | 3.4 | -2.09% [-7.32, 7.48] noise | 0.04% [-0.92, 0.27] noise | 1.87% [-0.90, 2.82] noise |
| empty/release | control | 8.08 | 10.12 | 37.94 | 3.3 | -1.42% [-3.96, 8.53] noise | 0.25% [-0.75, 0.88] noise | -0.94% [-5.21, 1.88] noise |

## compile

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| int_arith/debug | base | 12.81 | 15.82 | 84.05 | 5.2 | | | |
| int_arith/debug | zllvm | 12.43 | 24.71 | 80.92 | 5.2 | -3.43% [-18.89, 1.68] noise | -3.66% [-3.89, -2.74] faster | -0.61% [-1.75, 5.25] noise |
| int_arith/debug | control | 12.40 | 20.64 | 84.23 | 5.2 | -3.23% [-13.07, 2.90] noise | 0.05% [-0.21, 0.32] noise | 1.50% [-2.63, 1.85] noise |
| int_arith/release | base | 46.99 | 57.03 | 447.20 | 6.9 | | | |
| int_arith/release | zllvm | 46.33 | 53.22 | 447.71 | 6.9 | -3.34% [-5.75, 0.20] noise | -0.03% [-0.08, 0.14] noise | 0.45% [-1.35, 2.37] noise |
| int_arith/release | control | 46.00 | 59.11 | 447.20 | 6.9 | 0.27% [-1.78, 4.06] noise | 0.00% [-0.14, 0.08] noise | 0.00% [-3.61, 2.03] noise |
| fp_arith/debug | base | 12.21 | 16.77 | 77.57 | 5.0 | | | |
| fp_arith/debug | zllvm | 11.94 | 13.82 | 75.28 | 4.9 | -7.21% [-12.45, 1.18] noise | -3.32% [-3.53, -2.74] faster | -3.42% [-3.77, -1.57] faster |
| fp_arith/debug | control | 12.06 | 16.41 | 77.69 | 5.1 | -3.40% [-4.69, 6.25] noise | 0.01% [-0.28, 0.42] noise | 0.00% [-2.11, 2.83] noise |
| fp_arith/release | base | 36.63 | 50.71 | 299.00 | 6.5 | | | |
| fp_arith/release | zllvm | 36.70 | 54.30 | 299.62 | 6.7 | 0.53% [-4.57, 9.16] noise | 0.12% [-0.04, 0.20] noise | 2.17% [-3.01, 4.57] noise |
| fp_arith/release | control | 37.55 | 56.00 | 298.87 | 6.7 | 2.89% [-1.68, 12.76] noise | 0.07% [-0.15, 0.13] noise | -1.39% [-3.85, 2.88] noise |
| abi/debug | base | 28.05 | 37.83 | 187.82 | 5.8 | | | |
| abi/debug | zllvm | 27.44 | 35.42 | 180.94 | 5.8 | 0.32% [-17.55, 4.78] noise | -3.46% [-3.92, -3.08] faster | 1.34% [-0.80, 3.04] noise |
| abi/debug | control | 28.96 | 46.97 | 188.15 | 5.8 | -0.64% [-9.24, 14.19] noise | 0.12% [-0.08, 0.46] noise | 0.28% [-0.27, 2.16] noise |
| abi/release | base | 111.55 | 131.21 | 1045.37 | 8.1 | | | |
| abi/release | zllvm | 107.30 | 155.71 | 1046.26 | 8.1 | -1.36% [-3.09, -0.41] faster | 0.08% [-0.00, 0.15] noise | 0.00% [-4.96, 3.91] noise |
| abi/release | control | 113.74 | 161.30 | 1045.51 | 8.2 | 3.70% [-3.44, 4.17] noise | 0.06% [-0.05, 0.14] noise | 0.19% [-1.95, 7.52] noise |
| control_flow/debug | base | 13.20 | 27.05 | 85.16 | 5.2 | | | |
| control_flow/debug | zllvm | 13.30 | 19.27 | 82.31 | 5.2 | -3.16% [-4.46, 0.91] noise | -2.92% [-3.50, -2.86] faster | -1.83% [-3.30, 4.44] noise |
| control_flow/debug | control | 13.98 | 26.27 | 85.15 | 5.2 | 1.53% [-3.91, 19.52] noise | -0.16% [-0.86, 0.35] noise | 0.00% [-4.42, 1.50] noise |
| control_flow/release | base | 51.53 | 59.79 | 382.62 | 7.9 | | | |
| control_flow/release | zllvm | 51.65 | 64.26 | 382.70 | 7.9 | 3.25% [-7.09, 7.69] noise | 0.06% [-0.16, 0.14] noise | -2.34% [-4.13, 1.99] noise |
| control_flow/release | control | 52.76 | 71.59 | 382.65 | 7.9 | 2.38% [-6.04, 17.51] noise | -0.02% [-0.09, 0.26] noise | -1.39% [-4.32, 1.39] noise |
| memory/debug | base | 17.08 | 34.05 | 116.44 | 6.5 | | | |
| memory/debug | zllvm | 15.64 | 25.40 | 111.00 | 6.3 | -11.76% [-22.61, -1.39] faster | -4.72% [-4.98, -4.49] faster | -2.89% [-3.36, -1.94] faster |
| memory/debug | control | 17.47 | 30.56 | 116.42 | 6.4 | -3.15% [-8.45, 10.12] noise | -0.01% [-0.59, 0.03] noise | -1.20% [-2.96, 0.96] noise |
| memory/release | base | 122.33 | 134.89 | 1243.11 | 11.4 | | | |
| memory/release | zllvm | 123.51 | 149.19 | 1242.67 | 11.2 | 0.65% [-1.55, 2.80] noise | 0.01% [-0.40, 0.17] noise | -1.55% [-3.82, -0.28] faster |
| memory/release | control | 119.90 | 154.56 | 1243.50 | 11.3 | 1.36% [-2.26, 5.00] noise | -0.07% [-0.31, 0.49] noise | -4.87% [-6.48, 2.64] noise |
| link/debug | base | 19.21 | 20.51 | 100.32 | 4.5 | | | |
| link/debug | zllvm | 20.00 | 46.20 | 99.37 | 4.6 | 1.06% [-0.55, 10.06] noise | -1.10% [-1.57, -0.17] faster | 0.71% [-0.68, 3.90] noise |
| link/debug | control | 19.43 | 31.19 | 100.69 | 4.5 | -1.65% [-4.76, 25.33] noise | -0.01% [-0.66, 0.37] noise | -0.69% [-1.69, 4.24] noise |
| link/release | base | 31.90 | 35.90 | 188.17 | 5.9 | | | |
| link/release | zllvm | 31.44 | 56.27 | 188.86 | 5.9 | 1.50% [-1.41, 32.90] noise | 0.23% [0.12, 0.41] slower | 1.06% [-1.85, 2.15] noise |
| link/release | control | 32.38 | 60.43 | 188.33 | 5.7 | 0.31% [-6.72, 25.39] noise | 0.03% [-0.27, 0.59] noise | -1.87% [-7.37, 1.88] noise |
| cxx/debug | base | 75.46 | 94.57 | 753.28 | 19.8 | | | |
| cxx/debug | zllvm | 71.08 | 90.17 | 705.70 | 20.2 | -3.21% [-10.09, -2.34] faster | -6.36% [-6.50, -6.08] faster | 1.07% [0.16, 2.91] slower |
| cxx/debug | control | 77.59 | 83.29 | 752.72 | 19.8 | -0.32% [-3.75, 3.08] noise | -0.06% [-0.11, 0.07] noise | 0.08% [-2.10, 2.22] noise |
| cxx/release | base | 242.97 | 289.12 | 1971.30 | 18.2 | | | |
| cxx/release | zllvm | 239.13 | 277.59 | 1970.79 | 18.2 | -2.33% [-5.39, 6.17] noise | -0.03% [-0.07, 0.01] noise | 0.26% [-2.47, 3.49] noise |
| cxx/release | control | 238.81 | 275.03 | 1969.88 | 18.3 | -0.60% [-6.83, 1.62] noise | -0.05% [-0.21, 0.00] noise | 0.26% [-1.21, 1.85] noise |
| threads/debug | base | 10.14 | 30.37 | 55.57 | 4.6 | | | |
| threads/debug | zllvm | 9.75 | 24.08 | 54.78 | 4.7 | -3.45% [-17.30, 0.46] noise | -2.04% [-3.81, -0.67] faster | -0.66% [-2.80, 5.10] noise |
| threads/debug | control | 9.73 | 17.23 | 55.43 | 4.5 | -8.50% [-9.02, -2.57] faster | -0.50% [-1.55, 0.80] noise | -3.40% [-4.03, 0.69] noise |
| threads/release | base | 22.16 | 37.80 | 135.77 | 5.8 | | | |
| threads/release | zllvm | 22.11 | 27.38 | 135.86 | 5.9 | 1.96% [-5.61, 8.76] noise | 0.26% [-0.42, 0.49] noise | 2.16% [-0.80, 3.51] noise |
| threads/release | control | 21.52 | 25.31 | 136.41 | 5.8 | -0.11% [-8.01, 4.38] noise | 0.20% [-0.15, 0.47] noise | 1.08% [-5.57, 2.43] noise |
| vec/debug | base | 14.61 | 37.60 | 97.95 | 5.7 | | | |
| vec/debug | zllvm | 14.07 | 36.54 | 94.75 | 5.7 | -2.12% [-2.93, 2.11] noise | -3.31% [-3.75, -3.01] faster | -1.08% [-5.60, 2.52] noise |
| vec/debug | control | 14.35 | 33.52 | 98.04 | 5.8 | -4.00% [-8.90, 10.35] noise | -0.01% [-0.79, 0.30] noise | -0.56% [-1.68, 1.10] noise |
| vec/release | base | 76.05 | 84.81 | 762.85 | 9.7 | | | |
| vec/release | zllvm | 75.67 | 82.21 | 762.74 | 9.9 | -0.90% [-4.15, 1.95] noise | -0.05% [-0.17, 0.09] noise | 2.42% [0.64, 4.55] slower |
| vec/release | control | 73.60 | 94.93 | 762.86 | 9.9 | -1.91% [-6.81, 5.03] noise | -0.04% [-0.10, 0.10] noise | -0.82% [-3.26, 3.03] noise |
| errors/debug | base | 10.14 | 26.20 | 58.79 | 4.6 | | | |
| errors/debug | zllvm | 10.29 | 28.11 | 57.87 | 4.6 | 1.07% [-4.76, 4.84] noise | -1.87% [-2.66, -1.43] faster | -0.67% [-1.04, -0.34] faster |
| errors/debug | control | 10.69 | 29.40 | 58.86 | 4.4 | 2.15% [-1.03, 7.33] noise | 0.08% [-0.14, 1.32] noise | -3.13% [-5.03, -1.35] faster |
| errors/release | base | 21.22 | 37.75 | 129.72 | 5.8 | | | |
| errors/release | zllvm | 21.73 | 32.48 | 129.89 | 5.8 | -6.45% [-12.18, 6.34] noise | 0.05% [-0.03, 0.25] noise | -0.27% [-3.21, 1.60] noise |
| errors/release | control | 21.69 | 27.13 | 130.10 | 6.0 | -6.42% [-21.77, 4.14] noise | 0.20% [-0.08, 0.37] noise | 3.19% [1.87, 4.90] slower |
| nbody/debug | base | 11.35 | 17.33 | 60.52 | 4.6 | | | |
| nbody/debug | zllvm | 10.80 | 26.24 | 59.22 | 4.6 | -0.74% [-16.13, 5.12] noise | -2.14% [-3.14, -1.78] faster | 0.69% [-4.62, 2.73] noise |
| nbody/debug | control | 10.29 | 28.19 | 60.47 | 4.8 | -5.91% [-9.80, 48.19] noise | -0.27% [-0.92, 1.17] noise | 0.33% [-2.05, 4.81] noise |
| nbody/release | base | 33.42 | 45.87 | 273.84 | 6.6 | | | |
| nbody/release | zllvm | 33.14 | 47.97 | 273.70 | 6.8 | 0.21% [-4.89, 5.52] noise | 0.08% [-0.01, 0.51] noise | 1.97% [-3.02, 3.09] noise |
| nbody/release | control | 33.45 | 57.89 | 273.94 | 6.7 | 0.07% [-2.11, 5.55] noise | 0.15% [-0.08, 0.33] noise | 0.00% [-1.16, 1.90] noise |
| perm/debug | base | 9.38 | 21.28 | 48.50 | 4.4 | | | |
| perm/debug | zllvm | 9.66 | 24.81 | 48.27 | 4.5 | 3.27% [-2.92, 6.36] noise | -0.89% [-1.11, 0.15] noise | 2.47% [-2.45, 2.80] noise |
| perm/debug | control | 10.23 | 24.58 | 48.75 | 4.5 | 9.73% [-4.67, 17.35] noise | 0.33% [-0.22, 2.21] noise | 0.35% [-0.69, 2.83] noise |
| perm/release | base | 24.57 | 31.82 | 145.05 | 6.0 | | | |
| perm/release | zllvm | 24.92 | 33.01 | 145.38 | 6.0 | 3.50% [-2.26, 5.84] noise | 0.10% [-0.10, 0.23] noise | -0.52% [-1.53, 7.32] noise |
| perm/release | control | 23.88 | 34.27 | 144.97 | 5.9 | -1.03% [-10.02, 3.37] noise | -0.08% [-0.50, 0.15] noise | -0.80% [-2.34, 3.83] noise |
| mandel/debug | base | 9.88 | 23.64 | 48.88 | 4.4 | | | |
| mandel/debug | zllvm | 9.62 | 21.56 | 48.46 | 4.4 | -4.80% [-9.94, -2.64] faster | -0.64% [-0.93, -0.44] faster | 1.08% [-0.36, 2.22] noise |
| mandel/debug | control | 9.29 | 25.46 | 49.05 | 4.3 | -2.98% [-5.94, 11.19] noise | -0.12% [-0.60, 0.41] noise | -1.07% [-2.77, 0.36] noise |
| mandel/release | base | 16.07 | 22.29 | 81.63 | 5.2 | | | |
| mandel/release | zllvm | 16.53 | 24.65 | 81.81 | 5.4 | 0.08% [-5.88, 11.94] noise | 0.29% [-0.11, 0.51] noise | 1.47% [-3.33, 2.69] noise |
| mandel/release | control | 15.98 | 19.51 | 81.68 | 5.3 | -1.77% [-10.71, 6.79] noise | 0.11% [-0.57, 0.25] noise | 0.00% [-1.19, 4.98] noise |
| sha256/debug | base | 10.87 | 15.39 | 64.15 | 4.9 | | | |
| sha256/debug | zllvm | 10.51 | 12.27 | 62.50 | 4.9 | -4.05% [-5.26, 2.00] noise | -2.51% [-3.27, -2.33] faster | -0.96% [-1.27, 1.61] noise |
| sha256/debug | control | 11.00 | 15.04 | 64.29 | 4.9 | -0.46% [-5.09, 1.24] noise | -0.17% [-0.50, 0.89] noise | -2.51% [-3.13, 0.64] noise |
| sha256/release | base | 43.77 | 60.73 | 346.58 | 7.3 | | | |
| sha256/release | zllvm | 41.26 | 57.52 | 346.63 | 7.5 | -2.56% [-8.13, 3.42] noise | 0.06% [-0.20, 0.18] noise | 2.59% [-0.87, 5.10] noise |
| sha256/release | control | 41.19 | 57.87 | 346.95 | 7.3 | -2.94% [-7.79, 3.24] noise | 0.01% [-0.24, 0.18] noise | 0.65% [-0.64, 2.34] noise |
| lz/debug | base | 10.74 | 23.31 | 62.27 | 4.9 | | | |
| lz/debug | zllvm | 10.71 | 15.46 | 60.87 | 4.9 | 1.98% [-6.66, 4.37] noise | -2.27% [-3.34, -1.85] faster | 0.64% [-2.22, 6.42] noise |
| lz/debug | control | 11.58 | 17.17 | 62.50 | 4.8 | 8.05% [4.50, 10.06] slower | 0.32% [-0.67, 0.60] noise | -1.27% [-2.87, 3.74] noise |
| lz/release | base | 28.72 | 44.18 | 179.64 | 6.6 | | | |
| lz/release | zllvm | 29.35 | 41.56 | 179.64 | 6.6 | -1.59% [-15.56, 5.44] noise | 0.09% [-0.02, 0.42] noise | 1.68% [-4.59, 3.68] noise |
| lz/release | control | 28.27 | 35.14 | 179.96 | 6.6 | -2.85% [-20.21, 3.31] noise | 0.17% [0.09, 0.24] slower | -1.17% [-4.21, 4.57] noise |
| interp/debug | base | 10.77 | 14.65 | 54.53 | 4.7 | | | |
| interp/debug | zllvm | 10.55 | 17.88 | 53.69 | 4.5 | -1.93% [-7.81, 14.16] noise | -1.65% [-3.02, -0.98] faster | -2.68% [-4.67, 0.34] noise |
| interp/debug | control | 10.90 | 16.29 | 55.08 | 4.7 | 8.73% [-0.00, 18.88] noise | 1.07% [0.20, 2.02] slower | -0.33% [-0.66, 1.68] noise |
| interp/release | base | 16.37 | 24.71 | 94.70 | 5.7 | | | |
| interp/release | zllvm | 17.64 | 31.46 | 94.90 | 5.7 | 7.73% [3.60, 10.71] slower | 0.33% [-0.04, 0.95] noise | 0.80% [-1.92, 2.48] noise |
| interp/release | control | 16.91 | 27.94 | 94.84 | 5.8 | 0.85% [-1.35, 19.01] noise | 0.26% [-0.38, 0.60] noise | 0.82% [-3.01, 2.27] noise |
| matmul/debug | base | 10.21 | 17.32 | 54.91 | 4.7 | | | |
| matmul/debug | zllvm | 10.09 | 15.39 | 53.62 | 4.6 | -7.60% [-11.35, -0.06] faster | -2.40% [-3.18, -1.65] faster | -2.66% [-3.95, -1.01] faster |
| matmul/debug | control | 9.68 | 15.30 | 54.58 | 4.7 | -8.45% [-15.54, 0.36] noise | -0.81% [-1.08, -0.01] faster | 0.00% [-3.01, 2.36] noise |
| matmul/release | base | 24.92 | 29.62 | 157.77 | 6.2 | | | |
| matmul/release | zllvm | 23.71 | 35.99 | 157.84 | 6.2 | -5.19% [-7.04, 16.71] noise | -0.07% [-0.27, -0.05] faster | 0.76% [0.25, 5.34] slower |
| matmul/release | control | 24.11 | 28.02 | 157.99 | 6.1 | -4.38% [-9.21, 3.06] noise | 0.12% [-0.49, 0.31] noise | -0.75% [-1.26, 1.31] noise |
| sort/debug | base | 12.24 | 15.61 | 68.71 | 4.8 | | | |
| sort/debug | zllvm | 10.90 | 19.61 | 66.90 | 4.8 | -6.45% [-16.20, 9.13] noise | -2.67% [-3.46, -2.36] faster | -0.33% [-1.56, 0.66] noise |
| sort/debug | control | 11.62 | 15.62 | 69.06 | 4.9 | -4.95% [-10.57, 4.47] noise | 0.81% [-0.32, 0.98] noise | 2.96% [-3.79, 3.61] noise |
| sort/release | base | 39.52 | 41.70 | 269.19 | 7.0 | | | |
| sort/release | zllvm | 39.90 | 41.95 | 269.76 | 7.0 | 0.96% [-5.49, 5.89] noise | 0.23% [0.11, 0.37] slower | 0.45% [-2.00, 5.53] noise |
| sort/release | control | 39.53 | 49.31 | 269.34 | 6.7 | -1.58% [-6.75, 5.05] noise | 0.06% [-0.04, 0.18] noise | -2.21% [-7.38, 0.24] noise |
| hashmap/debug | base | 10.65 | 12.10 | 64.03 | 4.8 | | | |
| hashmap/debug | zllvm | 10.68 | 13.86 | 62.42 | 4.7 | 0.80% [-3.78, 0.96] noise | -2.52% [-2.81, -1.87] faster | -2.61% [-6.45, -1.32] faster |
| hashmap/debug | control | 11.05 | 15.12 | 64.11 | 4.9 | 1.95% [-1.61, 8.88] noise | 0.28% [-0.75, 0.38] noise | 1.29% [-2.86, 4.62] noise |
| hashmap/release | base | 32.69 | 39.92 | 215.01 | 6.9 | | | |
| hashmap/release | zllvm | 31.48 | 35.45 | 214.99 | 7.0 | -2.67% [-8.20, 3.59] noise | -0.00% [-0.06, 0.12] noise | 0.68% [-1.58, 1.83] noise |
| hashmap/release | control | 33.36 | 39.99 | 215.42 | 6.8 | -0.32% [-4.90, 2.91] noise | 0.21% [0.02, 0.40] slower | -0.69% [-3.90, 0.91] noise |
| containers/debug | base | 75.65 | 79.28 | 778.67 | 20.6 | | | |
| containers/debug | zllvm | 70.74 | 76.79 | 730.05 | 20.7 | -6.92% [-8.45, -3.59] faster | -6.32% [-6.44, -6.16] faster | 0.30% [-0.90, 4.26] noise |
| containers/debug | control | 77.35 | 84.52 | 777.67 | 20.3 | 2.24% [-1.54, 9.00] noise | -0.16% [-0.27, -0.07] faster | -1.22% [-3.80, 1.64] noise |
| containers/release | base | 229.20 | 262.49 | 1884.62 | 18.4 | | | |
| containers/release | zllvm | 231.10 | 235.74 | 1885.44 | 18.4 | -1.06% [-4.21, 1.31] noise | 0.03% [-0.14, 0.14] noise | -0.75% [-1.54, -0.00] faster |
| containers/release | control | 223.48 | 234.34 | 1882.17 | 18.2 | -3.28% [-3.65, -3.01] faster | -0.07% [-0.13, -0.03] faster | -1.02% [-4.22, -0.77] faster |
| blake3/debug | base | 377.35 | 394.80 | 4166.30 | 25.3 | | | |
| blake3/debug | zllvm | 366.58 | 396.43 | 4074.84 | 25.3 | -1.23% [-1.70, -0.47] faster | -2.22% [-2.25, -2.18] faster | 0.12% [-3.75, 3.36] noise |
| blake3/debug | control | 386.45 | 419.88 | 4167.46 | 25.0 | 5.36% [2.58, 7.79] slower | 0.03% [-0.02, 0.05] noise | -0.93% [-2.78, 3.23] noise |
| blake3/release | base | 246.69 | 295.77 | 2412.65 | 9.6 | | | |
| blake3/release | zllvm | 252.95 | 325.70 | 2414.32 | 9.9 | 2.54% [2.02, 5.97] slower | 0.07% [0.03, 0.10] slower | 0.65% [-2.83, 5.06] noise |
| blake3/release | control | 265.49 | 372.25 | 2413.13 | 9.6 | 2.65% [-0.09, 26.19] noise | 0.04% [0.02, 0.07] slower | 0.50% [-8.19, 3.29] noise |

## Stages of this build, instr

Millions of instructions retired, p50. `process` is launch, dynamic linking and exit; `emit` is code generation and object writing.

| case | read | parse | verify | target | optimize | emit | cleanup | write | process |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| empty/debug | 0.28 | 0.96 | 0.02 | 0.74 | 0.01 | 2.38 | 0.07 | 0.71 | 29.31 |
| empty/release | 0.28 | 0.96 | 0.02 | 0.73 | 1.18 | 4.89 | 0.07 | 0.72 | 29.19 |
| int_arith/debug | 0.30 | 11.63 | 0.01 | 0.62 | 0.01 | 37.39 | 1.16 | 0.80 | 29.41 |
| int_arith/release | 0.30 | 6.77 | 2.66 | 0.64 | 226.37 | 180.09 | 0.77 | 0.78 | 30.00 |
| fp_arith/debug | 0.30 | 10.02 | 0.01 | 0.62 | 0.01 | 33.06 | 1.00 | 0.78 | 29.47 |
| fp_arith/release | 0.30 | 5.96 | 2.24 | 0.64 | 139.63 | 119.62 | 0.67 | 0.75 | 29.57 |
| abi/debug | 0.60 | 26.49 | 0.02 | 1.25 | 0.01 | 89.97 | 2.54 | 1.61 | 58.66 |
| abi/release | 0.60 | 14.49 | 6.37 | 1.27 | 465.12 | 496.10 | 1.99 | 1.59 | 59.12 |
| control_flow/debug | 0.30 | 11.13 | 0.01 | 0.62 | 0.01 | 39.05 | 1.18 | 0.85 | 29.19 |
| control_flow/release | 0.31 | 6.29 | 2.44 | 0.64 | 197.30 | 145.35 | 0.89 | 0.75 | 29.33 |
| memory/debug | 0.31 | 19.03 | 0.01 | 0.62 | 0.01 | 59.48 | 1.86 | 0.82 | 29.36 |
| memory/release | 0.41 | 10.99 | 4.88 | 0.63 | 829.19 | 367.14 | 1.55 | 0.78 | 29.46 |
| link/debug | 0.58 | 8.49 | 0.03 | 1.24 | 0.02 | 28.00 | 0.96 | 1.52 | 58.68 |
| link/release | 0.58 | 5.28 | 1.56 | 1.26 | 59.88 | 59.74 | 0.70 | 1.49 | 58.38 |
| cxx/debug | 0.84 | 171.47 | 0.01 | 0.62 | 0.01 | 487.08 | 15.02 | 2.54 | 29.78 |
| cxx/release | 0.65 | 70.16 | 40.73 | 0.63 | 1313.56 | 511.18 | 2.88 | 0.79 | 30.15 |
| threads/debug | 0.29 | 5.60 | 0.01 | 0.63 | 0.01 | 17.08 | 0.64 | 0.86 | 29.52 |
| threads/release | 0.29 | 3.39 | 1.17 | 0.64 | 47.92 | 52.08 | 0.46 | 0.74 | 29.41 |
| vec/debug | 0.30 | 13.41 | 0.01 | 0.62 | 0.01 | 49.03 | 1.42 | 0.78 | 29.30 |
| vec/release | 0.31 | 9.65 | 4.19 | 0.63 | 331.74 | 384.50 | 1.48 | 0.81 | 29.58 |
| errors/debug | 0.30 | 6.61 | 0.01 | 0.62 | 0.01 | 18.97 | 0.70 | 0.75 | 29.37 |
| errors/release | 0.29 | 3.88 | 1.33 | 0.64 | 43.74 | 49.93 | 0.44 | 0.72 | 29.33 |
| nbody/debug | 0.29 | 6.56 | 0.01 | 0.63 | 0.01 | 21.01 | 0.71 | 0.76 | 29.39 |
| nbody/release | 0.29 | 4.21 | 1.44 | 0.64 | 133.14 | 103.36 | 0.60 | 0.72 | 29.48 |
| perm/debug | 0.29 | 3.83 | 0.01 | 0.63 | 0.01 | 12.84 | 0.49 | 0.74 | 29.28 |
| perm/release | 0.29 | 2.64 | 0.82 | 0.64 | 50.38 | 59.97 | 0.44 | 0.72 | 29.37 |
| mandel/debug | 0.30 | 3.89 | 0.01 | 0.62 | 0.01 | 13.08 | 0.47 | 0.74 | 29.46 |
| mandel/release | 0.40 | 2.66 | 0.80 | 0.64 | 21.53 | 25.62 | 0.30 | 0.72 | 29.57 |
| sha256/debug | 0.30 | 7.72 | 0.01 | 0.61 | 0.01 | 23.10 | 0.82 | 0.81 | 29.52 |
| sha256/release | 0.29 | 4.73 | 1.67 | 0.64 | 207.28 | 101.42 | 0.74 | 0.74 | 29.32 |
| lz/debug | 0.30 | 7.66 | 0.01 | 0.63 | 0.01 | 21.50 | 0.82 | 0.77 | 29.63 |
| lz/release | 0.29 | 4.60 | 1.69 | 0.64 | 83.04 | 58.81 | 0.54 | 0.73 | 29.40 |
| interp/debug | 0.29 | 5.47 | 0.01 | 0.63 | 0.01 | 16.57 | 0.62 | 0.75 | 29.71 |
| interp/release | 0.29 | 3.57 | 1.12 | 0.65 | 30.21 | 28.49 | 0.40 | 0.71 | 29.26 |
| matmul/debug | 0.42 | 5.09 | 0.01 | 0.63 | 0.01 | 17.19 | 0.61 | 0.83 | 29.82 |
| matmul/release | 0.29 | 3.24 | 1.09 | 0.64 | 62.06 | 59.97 | 0.45 | 0.71 | 30.27 |
| sort/debug | 0.30 | 8.44 | 0.01 | 0.62 | 0.01 | 26.34 | 0.89 | 0.87 | 29.31 |
| sort/release | 0.29 | 5.07 | 2.06 | 0.64 | 119.73 | 111.11 | 0.65 | 0.74 | 29.41 |
| hashmap/debug | 0.30 | 7.68 | 0.01 | 0.62 | 0.01 | 22.73 | 0.78 | 0.80 | 29.45 |
| hashmap/release | 0.29 | 4.73 | 1.78 | 0.64 | 101.09 | 76.23 | 0.55 | 0.74 | 29.15 |
| containers/debug | 0.87 | 177.56 | 0.01 | 0.61 | 0.01 | 503.14 | 15.55 | 1.43 | 29.92 |
| containers/release | 0.65 | 71.35 | 42.40 | 0.63 | 1242.89 | 491.86 | 2.97 | 0.81 | 29.61 |
| blake3/debug | 2.45 | 320.82 | 0.06 | 3.23 | 0.03 | 3561.96 | 35.81 | 4.78 | 148.01 |
| blake3/release | 2.07 | 29.95 | 12.93 | 3.22 | 1243.47 | 967.02 | 3.76 | 4.02 | 146.85 |

## Stages of this build, wall

Milliseconds, p50. `process` is launch, dynamic linking and exit; `emit` is code generation and object writing.

| case | read | parse | verify | target | optimize | emit | cleanup | write | process |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| empty/debug | 0.11 | 0.18 | 0.00 | 0.13 | 0.00 | 0.45 | 0.02 | 0.17 | 5.77 |
| empty/release | 0.09 | 0.17 | 0.00 | 0.13 | 0.25 | 0.82 | 0.02 | 0.19 | 5.80 |
| int_arith/debug | 0.13 | 1.33 | 0.00 | 0.12 | 0.00 | 4.50 | 0.16 | 0.22 | 6.53 |
| int_arith/release | 0.13 | 0.79 | 0.30 | 0.14 | 21.28 | 16.51 | 0.14 | 0.22 | 6.44 |
| fp_arith/debug | 0.11 | 1.22 | 0.00 | 0.13 | 0.00 | 3.85 | 0.15 | 0.24 | 6.43 |
| fp_arith/release | 0.10 | 0.74 | 0.26 | 0.12 | 16.30 | 12.51 | 0.14 | 0.23 | 6.26 |
| abi/debug | 0.22 | 3.10 | 0.01 | 0.24 | 0.00 | 11.14 | 0.36 | 0.50 | 12.21 |
| abi/release | 0.28 | 1.75 | 0.74 | 0.28 | 47.19 | 47.19 | 0.35 | 0.47 | 12.95 |
| control_flow/debug | 0.14 | 1.34 | 0.00 | 0.13 | 0.00 | 5.00 | 0.18 | 0.23 | 6.30 |
| control_flow/release | 0.13 | 0.75 | 0.29 | 0.13 | 25.37 | 18.35 | 0.16 | 0.23 | 6.48 |
| memory/debug | 0.14 | 2.06 | 0.00 | 0.13 | 0.00 | 6.91 | 0.25 | 0.22 | 6.41 |
| memory/release | 0.14 | 1.23 | 0.56 | 0.13 | 75.07 | 34.15 | 0.28 | 0.24 | 7.24 |
| link/debug | 0.19 | 1.33 | 0.01 | 0.24 | 0.01 | 4.61 | 0.18 | 0.40 | 12.07 |
| link/release | 0.22 | 0.86 | 0.26 | 0.24 | 9.27 | 9.14 | 0.17 | 0.44 | 12.28 |
| cxx/debug | 0.26 | 15.22 | 0.01 | 0.14 | 0.00 | 47.00 | 1.63 | 0.51 | 6.17 |
| cxx/release | 0.23 | 5.72 | 3.26 | 0.12 | 164.92 | 58.61 | 0.56 | 0.25 | 6.81 |
| threads/debug | 0.10 | 0.80 | 0.00 | 0.12 | 0.00 | 2.45 | 0.11 | 0.21 | 5.94 |
| threads/release | 0.11 | 0.50 | 0.18 | 0.12 | 7.70 | 7.00 | 0.11 | 0.24 | 6.22 |
| vec/debug | 0.11 | 1.56 | 0.01 | 0.13 | 0.00 | 5.96 | 0.19 | 0.27 | 6.05 |
| vec/release | 0.10 | 1.07 | 0.50 | 0.13 | 33.50 | 33.11 | 0.26 | 0.24 | 6.22 |
| errors/debug | 0.11 | 0.94 | 0.00 | 0.12 | 0.00 | 2.69 | 0.12 | 0.21 | 5.76 |
| errors/release | 0.10 | 0.54 | 0.19 | 0.12 | 6.32 | 7.25 | 0.10 | 0.23 | 5.90 |
| nbody/debug | 0.09 | 0.87 | 0.00 | 0.13 | 0.00 | 2.88 | 0.12 | 0.21 | 5.81 |
| nbody/release | 0.34 | 0.56 | 0.18 | 0.11 | 13.91 | 10.07 | 0.12 | 0.21 | 6.34 |
| perm/debug | 0.11 | 0.59 | 0.00 | 0.13 | 0.00 | 2.05 | 0.09 | 0.22 | 5.96 |
| perm/release | 0.10 | 0.42 | 0.13 | 0.12 | 8.48 | 7.91 | 0.10 | 0.24 | 6.56 |
| mandel/debug | 0.12 | 0.63 | 0.00 | 0.13 | 0.00 | 2.27 | 0.09 | 0.23 | 6.32 |
| mandel/release | 0.11 | 0.44 | 0.13 | 0.13 | 3.57 | 3.63 | 0.07 | 0.22 | 6.26 |
| sha256/debug | 0.13 | 1.01 | 0.00 | 0.12 | 0.00 | 3.30 | 0.14 | 0.24 | 6.28 |
| sha256/release | 0.15 | 0.64 | 0.23 | 0.13 | 22.32 | 11.38 | 0.14 | 0.23 | 6.35 |
| lz/debug | 0.12 | 0.99 | 0.00 | 0.12 | 0.00 | 2.91 | 0.13 | 0.21 | 6.49 |
| lz/release | 0.11 | 0.62 | 0.22 | 0.13 | 12.70 | 7.95 | 0.11 | 0.22 | 6.62 |
| interp/debug | 0.13 | 0.80 | 0.00 | 0.12 | 0.00 | 2.42 | 0.11 | 0.22 | 6.68 |
| interp/release | 0.10 | 0.52 | 0.17 | 0.13 | 4.81 | 4.07 | 0.09 | 0.24 | 6.18 |
| matmul/debug | 0.12 | 0.72 | 0.00 | 0.12 | 0.00 | 2.39 | 0.10 | 0.21 | 6.90 |
| matmul/release | 0.11 | 0.48 | 0.16 | 0.13 | 8.81 | 7.92 | 0.10 | 0.22 | 6.48 |
| sort/debug | 0.09 | 1.04 | 0.00 | 0.13 | 0.00 | 3.50 | 0.12 | 0.22 | 5.78 |
| sort/release | 0.09 | 0.62 | 0.25 | 0.12 | 17.10 | 13.23 | 0.13 | 0.23 | 6.04 |
| hashmap/debug | 0.08 | 1.01 | 0.00 | 0.12 | 0.00 | 2.94 | 0.12 | 0.23 | 5.91 |
| hashmap/release | 0.10 | 0.62 | 0.23 | 0.13 | 15.12 | 9.61 | 0.11 | 0.24 | 5.94 |
| containers/debug | 0.23 | 15.52 | 0.01 | 0.13 | 0.00 | 46.41 | 1.73 | 0.44 | 6.10 |
| containers/release | 0.19 | 6.26 | 3.61 | 0.13 | 154.65 | 57.26 | 0.55 | 0.24 | 6.54 |
| blake3/debug | 0.88 | 28.61 | 0.03 | 0.70 | 0.01 | 310.99 | 3.98 | 1.48 | 35.02 |
| blake3/release | 0.74 | 3.54 | 1.52 | 0.64 | 120.69 | 93.24 | 0.83 | 1.28 | 36.47 |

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

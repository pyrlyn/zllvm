# Benchmark run 20261230T003326

`tools/bench.zig`, 7 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: startup,compile.
Commit `afd060911e277598a9ee5aa0ab118d5b8008a74c`; hashes, host and samples are in `raw.json`. Load 40.5 at the start, 40.5 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `base`

Geometric mean over the cases of (median of the side / median of `base`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| startup debug | zllvm | wall | 0.958 | 0 | 1 | 0 |
| startup debug | zllvm | instructions | 0.984 | 1 | 0 | 0 |
| startup debug | zllvm | peak memory | 0.989 | 0 | 1 | 0 |
| startup debug | control | wall | 0.938 | 0 | 1 | 0 |
| startup debug | control | instructions | 0.999 | 0 | 1 | 0 |
| startup debug | control | peak memory | 1.000 | 0 | 1 | 0 |
| startup release | zllvm | wall | 0.963 | 0 | 1 | 0 |
| startup release | zllvm | instructions | 0.989 | 1 | 0 | 0 |
| startup release | zllvm | peak memory | 0.976 | 1 | 0 | 0 |
| startup release | control | wall | 0.976 | 0 | 1 | 0 |
| startup release | control | instructions | 1.002 | 0 | 1 | 0 |
| startup release | control | peak memory | 0.990 | 0 | 1 | 0 |
| compile debug | zllvm | wall | 0.970 | 12 | 12 | 0 |
| compile debug | zllvm | instructions | 0.983 | 24 | 0 | 0 |
| compile debug | zllvm | peak memory | 0.946 | 21 | 3 | 0 |
| compile debug | control | wall | 0.980 | 6 | 17 | 1 |
| compile debug | control | instructions | 1.000 | 1 | 21 | 2 |
| compile debug | control | peak memory | 0.993 | 4 | 19 | 1 |
| compile release | zllvm | wall | 0.996 | 4 | 19 | 1 |
| compile release | zllvm | instructions | 0.995 | 24 | 0 | 0 |
| compile release | zllvm | peak memory | 0.950 | 22 | 2 | 0 |
| compile release | control | wall | 0.995 | 3 | 20 | 1 |
| compile release | control | instructions | 1.000 | 6 | 18 | 0 |
| compile release | control | peak memory | 0.989 | 7 | 17 | 0 |

## startup

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| empty/debug | base | 6.02 | 7.69 | 34.36 | 2.8 | | | |
| empty/debug | zllvm | 5.77 | 6.56 | 33.80 | 2.8 | -4.06% [-15.00, 14.43] noise | -1.52% [-2.09, -1.17] faster | -1.09% [-1.10, 0.56] noise |
| empty/debug | control | 5.65 | 9.47 | 34.32 | 2.8 | -3.48% [-17.08, 3.69] noise | -0.11% [-1.00, 1.20] noise | 1.68% [-0.00, 2.20] noise |
| empty/release | base | 6.02 | 6.67 | 37.33 | 3.3 | | | |
| empty/release | zllvm | 5.80 | 6.82 | 36.92 | 3.2 | -0.69% [-6.51, 5.45] noise | -1.34% [-1.46, -1.08] faster | -1.48% [-4.28, -0.48] faster |
| empty/release | control | 5.88 | 6.25 | 37.42 | 3.2 | 1.86% [-11.91, 5.03] noise | 0.27% [-0.40, 0.53] noise | -0.48% [-2.86, 2.47] noise |

## compile

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| int_arith/debug | base | 10.11 | 11.46 | 78.67 | 5.1 | | | |
| int_arith/debug | zllvm | 9.83 | 10.49 | 77.37 | 5.0 | -1.72% [-5.17, -1.48] faster | -1.52% [-1.75, -1.43] faster | -1.57% [-4.29, 0.31] noise |
| int_arith/debug | control | 9.90 | 10.46 | 78.70 | 5.0 | -0.51% [-8.50, 0.79] noise | 0.02% [-0.16, 0.28] noise | -0.00% [-1.53, 1.90] noise |
| int_arith/release | base | 38.23 | 39.87 | 413.93 | 6.8 | | | |
| int_arith/release | zllvm | 37.87 | 41.28 | 412.63 | 6.5 | -0.20% [-1.16, 4.19] noise | -0.29% [-0.35, -0.20] faster | -4.84% [-6.56, -0.69] faster |
| int_arith/release | control | 39.14 | 40.97 | 414.08 | 7.0 | 1.62% [-2.29, 7.91] noise | -0.01% [-0.08, 0.11] noise | 1.15% [-1.16, 3.69] noise |
| fp_arith/debug | base | 9.90 | 12.02 | 72.72 | 4.8 | | | |
| fp_arith/debug | zllvm | 9.71 | 11.34 | 71.68 | 4.8 | -5.49% [-11.38, 1.98] noise | -1.06% [-1.95, -0.99] faster | -1.31% [-3.78, 0.33] noise |
| fp_arith/debug | control | 9.50 | 10.02 | 73.05 | 5.0 | -3.37% [-13.40, -1.08] faster | 0.20% [0.09, 0.46] slower | 1.62% [1.30, 2.84] slower |
| fp_arith/release | base | 29.96 | 32.36 | 291.42 | 6.7 | | | |
| fp_arith/release | zllvm | 30.05 | 32.29 | 290.34 | 6.4 | -0.71% [-1.29, 1.63] noise | -0.39% [-0.42, -0.29] faster | -4.41% [-6.96, -2.60] faster |
| fp_arith/release | control | 30.30 | 32.46 | 290.96 | 6.5 | -0.67% [-2.21, 1.60] noise | -0.11% [-0.23, -0.03] faster | -3.03% [-4.17, 2.36] noise |
| abi/debug | base | 22.54 | 24.03 | 174.99 | 5.7 | | | |
| abi/debug | zllvm | 21.70 | 23.46 | 172.00 | 5.6 | -3.14% [-3.72, -0.66] faster | -1.69% [-1.77, -1.40] faster | -1.66% [-3.31, -1.10] faster |
| abi/debug | control | 21.83 | 29.26 | 174.75 | 5.6 | -2.40% [-3.86, 5.33] noise | -0.16% [-0.18, 0.36] noise | 1.41% [-1.10, 2.50] noise |
| abi/release | base | 94.26 | 99.73 | 1015.56 | 8.1 | | | |
| abi/release | zllvm | 97.20 | 99.43 | 1012.81 | 7.7 | 1.31% [-1.27, 3.83] noise | -0.21% [-0.34, -0.19] faster | -6.36% [-6.44, -5.16] faster |
| abi/release | control | 95.22 | 98.43 | 1016.04 | 8.1 | -0.94% [-3.01, 2.97] noise | 0.13% [-0.05, 0.15] noise | 0.39% [-2.27, 5.77] noise |
| control_flow/debug | base | 10.57 | 11.48 | 79.86 | 5.2 | | | |
| control_flow/debug | zllvm | 10.37 | 11.13 | 78.45 | 4.9 | -2.86% [-4.71, 2.59] noise | -1.84% [-2.04, -1.52] faster | -4.29% [-6.01, -2.95] faster |
| control_flow/debug | control | 10.45 | 11.34 | 79.89 | 5.1 | -2.74% [-6.82, 2.43] noise | 0.04% [-0.34, 0.35] noise | -2.41% [-3.24, -0.30] faster |
| control_flow/release | base | 42.77 | 46.47 | 367.72 | 8.1 | | | |
| control_flow/release | zllvm | 41.99 | 47.02 | 366.53 | 7.7 | 0.23% [-6.63, 1.24] noise | -0.32% [-0.35, -0.28] faster | -4.99% [-9.60, -4.41] faster |
| control_flow/release | control | 42.91 | 44.46 | 367.48 | 7.9 | -2.65% [-5.83, 2.15] noise | -0.03% [-0.12, -0.01] faster | -2.50% [-3.45, -1.74] faster |
| memory/debug | base | 13.42 | 13.90 | 108.28 | 6.4 | | | |
| memory/debug | zllvm | 13.09 | 14.12 | 106.26 | 6.1 | -0.87% [-1.72, 1.05] noise | -1.79% [-2.18, -1.58] faster | -3.40% [-5.57, -1.26] faster |
| memory/debug | control | 13.21 | 14.26 | 108.27 | 6.4 | -0.84% [-3.97, 2.10] noise | 0.01% [-0.08, 0.22] noise | 0.00% [-1.45, 0.25] noise |
| memory/release | base | 104.12 | 113.01 | 1219.77 | 11.3 | | | |
| memory/release | zllvm | 105.85 | 109.64 | 1215.46 | 10.7 | 1.26% [-2.84, 1.94] noise | -0.33% [-0.40, -0.02] faster | -4.22% [-7.99, -1.91] faster |
| memory/release | control | 104.90 | 139.81 | 1221.20 | 11.0 | -0.56% [-2.07, 2.21] noise | 0.07% [-0.39, 0.25] noise | -0.69% [-4.82, 0.68] noise |
| link/debug | base | 15.22 | 38.11 | 97.15 | 4.5 | | | |
| link/debug | zllvm | 14.90 | 35.20 | 95.48 | 4.3 | -4.30% [-8.19, 8.56] noise | -1.56% [-1.97, -1.07] faster | -3.75% [-5.26, -1.43] faster |
| link/debug | control | 14.46 | 26.20 | 97.08 | 4.4 | -0.47% [-5.40, 0.96] noise | 0.24% [-0.41, 1.05] noise | -0.71% [-3.07, 0.36] noise |
| link/release | base | 27.05 | 34.48 | 181.21 | 5.9 | | | |
| link/release | zllvm | 27.63 | 30.72 | 179.48 | 5.6 | 0.29% [-9.46, 2.16] noise | -0.93% [-0.99, -0.82] faster | -4.03% [-7.09, -1.33] faster |
| link/release | control | 26.59 | 38.71 | 181.05 | 5.8 | -1.04% [-2.37, 1.98] noise | 0.03% [-0.26, 0.19] noise | -2.90% [-4.19, -0.26] faster |
| cxx/debug | base | 61.02 | 65.32 | 676.49 | 20.0 | | | |
| cxx/debug | zllvm | 59.40 | 64.47 | 663.77 | 17.1 | -2.70% [-4.22, -0.83] faster | -1.89% [-1.96, -1.88] faster | -14.03% [-15.20, -13.07] faster |
| cxx/debug | control | 60.33 | 66.86 | 676.26 | 19.6 | 0.14% [-2.26, 2.57] noise | -0.07% [-0.13, 0.08] noise | -1.87% [-2.18, 0.24] noise |
| cxx/release | base | 200.44 | 211.66 | 1833.23 | 18.4 | | | |
| cxx/release | zllvm | 206.38 | 218.18 | 1829.71 | 17.3 | 2.86% [-1.11, 3.87] noise | -0.19% [-0.29, -0.11] faster | -6.43% [-7.84, -4.64] faster |
| cxx/release | control | 201.19 | 214.62 | 1832.79 | 18.7 | 1.06% [0.38, 1.44] slower | -0.02% [-0.10, 0.03] noise | 0.08% [-1.05, 2.20] noise |
| threads/debug | base | 8.98 | 9.20 | 53.32 | 4.5 | | | |
| threads/debug | zllvm | 8.06 | 8.55 | 52.43 | 4.3 | -6.14% [-11.74, -3.79] faster | -1.83% [-1.95, -1.34] faster | -5.19% [-6.53, -2.40] faster |
| threads/debug | control | 8.91 | 13.13 | 53.13 | 4.4 | -0.49% [-6.24, 3.81] noise | -0.37% [-0.68, 0.72] noise | -2.08% [-3.08, -0.71] faster |
| threads/release | base | 19.38 | 21.52 | 131.70 | 5.8 | | | |
| threads/release | zllvm | 18.37 | 19.13 | 130.94 | 5.5 | -5.67% [-7.10, 0.09] noise | -0.55% [-0.70, -0.51] faster | -4.37% [-5.61, -3.67] faster |
| threads/release | control | 18.34 | 19.64 | 131.78 | 5.8 | -3.15% [-9.87, 0.92] noise | 0.02% [-0.04, 0.10] noise | 0.82% [-4.14, 1.61] noise |
| vec/debug | base | 12.03 | 13.13 | 91.99 | 5.5 | | | |
| vec/debug | zllvm | 11.43 | 12.59 | 90.38 | 5.3 | -4.82% [-6.92, -1.67] faster | -1.85% [-2.00, -1.72] faster | -6.20% [-6.94, -2.31] faster |
| vec/debug | control | 11.94 | 12.75 | 92.03 | 5.5 | -2.41% [-4.24, 0.37] noise | 0.08% [-0.26, 0.16] noise | 1.69% [-1.93, 2.82] noise |
| vec/release | base | 67.13 | 70.47 | 739.79 | 10.0 | | | |
| vec/release | zllvm | 66.99 | 70.01 | 737.93 | 9.5 | -0.99% [-4.47, -0.18] faster | -0.31% [-0.37, -0.25] faster | -6.92% [-8.54, -3.35] faster |
| vec/release | control | 67.33 | 70.87 | 739.21 | 9.7 | 0.59% [-0.82, 1.28] noise | -0.10% [-0.13, -0.03] faster | -3.36% [-4.02, -1.42] faster |
| errors/debug | base | 8.45 | 9.51 | 55.92 | 4.6 | | | |
| errors/debug | zllvm | 8.53 | 8.90 | 54.83 | 4.4 | -3.49% [-7.50, 1.74] noise | -2.07% [-2.10, -1.36] faster | -4.10% [-6.34, -2.11] faster |
| errors/debug | control | 8.06 | 8.52 | 55.76 | 4.5 | -6.09% [-7.00, -2.36] faster | -0.03% [-0.50, 0.18] noise | -1.71% [-2.06, 1.06] noise |
| errors/release | base | 18.60 | 19.52 | 125.58 | 6.0 | | | |
| errors/release | zllvm | 17.62 | 18.83 | 124.61 | 5.6 | -3.74% [-6.59, -1.66] faster | -0.81% [-1.04, -0.71] faster | -6.33% [-8.63, -3.13] faster |
| errors/release | control | 17.65 | 18.80 | 125.40 | 5.9 | -2.69% [-6.07, -2.47] faster | -0.10% [-0.39, 0.03] noise | -1.31% [-4.13, 1.84] noise |
| nbody/debug | base | 8.93 | 9.95 | 57.92 | 4.6 | | | |
| nbody/debug | zllvm | 8.11 | 8.70 | 56.70 | 4.5 | -5.02% [-7.13, -0.08] faster | -1.88% [-2.31, -0.72] faster | -3.69% [-5.33, -2.36] faster |
| nbody/debug | control | 8.13 | 9.06 | 57.77 | 4.6 | -8.22% [-9.14, 0.08] noise | 0.01% [-0.25, 0.20] noise | -1.01% [-4.00, 1.69] noise |
| nbody/release | base | 28.50 | 30.37 | 267.69 | 6.7 | | | |
| nbody/release | zllvm | 27.70 | 28.28 | 266.42 | 6.3 | -3.08% [-3.63, -1.76] faster | -0.41% [-0.50, -0.34] faster | -4.80% [-6.99, -4.72] faster |
| nbody/release | control | 27.61 | 29.39 | 267.57 | 6.6 | -1.12% [-4.30, -0.21] faster | 0.00% [-0.14, 0.07] noise | -0.24% [-3.88, 2.83] noise |
| perm/debug | base | 7.51 | 8.77 | 46.93 | 4.5 | | | |
| perm/debug | zllvm | 7.78 | 8.94 | 46.10 | 4.3 | -5.21% [-12.98, 15.10] noise | -1.49% [-2.05, -1.28] faster | -3.16% [-4.48, -1.05] faster |
| perm/debug | control | 7.33 | 8.33 | 46.98 | 4.5 | -4.97% [-6.90, -2.45] faster | 0.26% [-0.44, 0.76] noise | 0.35% [-1.40, 1.75] noise |
| perm/release | base | 19.99 | 21.37 | 138.49 | 6.1 | | | |
| perm/release | zllvm | 19.82 | 21.01 | 137.63 | 5.7 | -0.18% [-3.14, 1.09] noise | -0.55% [-0.72, -0.24] faster | -6.34% [-7.69, -0.28] faster |
| perm/release | control | 19.80 | 21.85 | 138.54 | 6.0 | -2.12% [-3.59, 7.63] noise | 0.06% [-0.01, 0.35] noise | 0.77% [-1.79, 3.31] noise |
| mandel/debug | base | 7.54 | 8.29 | 47.03 | 4.3 | | | |
| mandel/debug | zllvm | 7.56 | 8.46 | 46.39 | 4.2 | -1.87% [-5.96, 7.35] noise | -1.58% [-2.27, -1.00] faster | -2.87% [-3.99, -0.00] faster |
| mandel/debug | control | 7.79 | 8.37 | 47.00 | 4.4 | 3.86% [-5.46, 7.32] noise | -0.01% [-0.28, 0.79] noise | 1.11% [-0.36, 1.81] noise |
| mandel/release | base | 12.39 | 13.59 | 79.15 | 5.3 | | | |
| mandel/release | zllvm | 12.27 | 12.66 | 78.38 | 5.0 | -1.34% [-2.13, 1.01] noise | -1.06% [-1.15, -0.70] faster | -4.19% [-5.32, -1.77] faster |
| mandel/release | control | 12.38 | 13.15 | 79.12 | 5.2 | -1.81% [-3.38, 1.57] noise | -0.16% [-0.29, 0.32] noise | -0.59% [-2.40, 0.89] noise |
| sha256/debug | base | 8.84 | 9.85 | 60.97 | 4.8 | | | |
| sha256/debug | zllvm | 8.36 | 9.53 | 59.89 | 4.6 | -3.50% [-6.07, -1.11] faster | -1.84% [-2.15, -1.61] faster | -3.91% [-5.77, -2.03] faster |
| sha256/debug | control | 8.44 | 9.11 | 61.14 | 4.7 | -4.72% [-5.62, 2.12] noise | 0.14% [-0.03, 0.56] noise | 0.33% [-2.61, 1.69] noise |
| sha256/release | base | 35.81 | 37.40 | 336.33 | 7.4 | | | |
| sha256/release | zllvm | 34.99 | 36.52 | 335.18 | 6.8 | -1.65% [-3.79, 2.67] noise | -0.35% [-0.49, -0.26] faster | -8.56% [-9.49, -3.52] faster |
| sha256/release | control | 35.04 | 37.57 | 336.15 | 7.1 | 0.99% [-2.14, 2.04] noise | -0.01% [-0.06, 0.04] noise | -1.30% [-3.11, -0.66] faster |
| lz/debug | base | 8.55 | 9.32 | 59.24 | 4.8 | | | |
| lz/debug | zllvm | 8.60 | 8.90 | 58.32 | 4.6 | -2.77% [-5.92, 3.77] noise | -1.56% [-2.51, -1.30] faster | -2.91% [-3.91, -2.37] faster |
| lz/debug | control | 8.92 | 9.96 | 59.47 | 4.7 | 0.41% [-2.44, 12.32] noise | 0.26% [-0.44, 0.67] noise | -0.65% [-1.95, 2.03] noise |
| lz/release | base | 24.04 | 24.74 | 172.37 | 6.5 | | | |
| lz/release | zllvm | 24.36 | 25.20 | 171.42 | 6.3 | 0.09% [-0.44, 2.52] noise | -0.64% [-0.71, -0.23] faster | -3.16% [-5.87, -2.66] faster |
| lz/release | control | 23.78 | 24.93 | 172.55 | 6.6 | 0.48% [-2.83, 1.39] noise | 0.05% [-0.04, 0.10] noise | 1.21% [-1.64, 5.11] noise |
| interp/debug | base | 8.28 | 8.92 | 52.37 | 4.6 | | | |
| interp/debug | zllvm | 7.81 | 9.08 | 51.43 | 4.5 | -6.88% [-13.95, 2.50] noise | -2.08% [-2.26, -1.59] faster | -2.79% [-4.67, -0.68] faster |
| interp/debug | control | 7.89 | 9.73 | 52.29 | 4.5 | -1.44% [-9.62, 1.81] noise | -0.14% [-0.48, -0.09] faster | -1.36% [-2.68, -1.04] faster |
| interp/release | base | 13.82 | 14.41 | 91.72 | 5.6 | | | |
| interp/release | zllvm | 13.75 | 21.14 | 91.08 | 5.6 | 0.56% [-1.97, 4.74] noise | -0.66% [-1.13, -0.39] faster | -1.37% [-3.50, 0.56] noise |
| interp/release | control | 13.27 | 15.45 | 91.72 | 5.7 | -1.42% [-4.52, 3.40] noise | 0.05% [-0.12, 0.30] noise | 0.54% [-0.82, 1.11] noise |
| matmul/debug | base | 8.54 | 9.35 | 52.53 | 4.6 | | | |
| matmul/debug | zllvm | 7.76 | 8.57 | 51.58 | 4.4 | -4.56% [-14.17, -3.97] faster | -1.72% [-1.99, -1.38] faster | -4.08% [-5.35, -3.85] faster |
| matmul/debug | control | 7.93 | 8.59 | 52.73 | 4.6 | -5.95% [-8.72, -1.37] faster | -0.06% [-0.13, 0.84] noise | 0.00% [-2.34, 2.10] noise |
| matmul/release | base | 20.45 | 21.91 | 150.61 | 6.2 | | | |
| matmul/release | zllvm | 20.19 | 20.80 | 149.77 | 5.9 | -1.58% [-7.55, 0.84] noise | -0.61% [-0.87, -0.46] faster | -4.13% [-7.60, -2.00] faster |
| matmul/release | control | 20.48 | 21.63 | 150.60 | 6.2 | -1.39% [-4.36, 0.46] noise | -0.00% [-0.09, 0.20] noise | 0.52% [-2.27, 3.12] noise |
| sort/debug | base | 9.33 | 9.70 | 64.80 | 4.8 | | | |
| sort/debug | zllvm | 9.09 | 38.27 | 63.50 | 4.6 | -0.86% [-2.50, 17.67] noise | -1.88% [-2.14, -1.48] faster | -3.57% [-5.14, 0.00] noise |
| sort/debug | control | 9.17 | 9.60 | 64.81 | 4.8 | -0.68% [-5.06, 2.54] noise | -0.40% [-0.40, 0.26] noise | 1.30% [-1.63, 2.03] noise |
| sort/release | base | 32.48 | 34.38 | 255.19 | 6.8 | | | |
| sort/release | zllvm | 32.65 | 35.32 | 254.36 | 6.8 | 0.38% [-0.10, 3.37] noise | -0.29% [-0.43, -0.20] faster | -2.90% [-4.17, 3.54] noise |
| sort/release | control | 32.64 | 33.71 | 255.21 | 6.8 | -0.04% [-2.33, 0.39] noise | 0.02% [-0.09, 0.16] noise | 0.44% [0.00, 2.36] noise |
| hashmap/debug | base | 8.96 | 10.00 | 60.67 | 4.8 | | | |
| hashmap/debug | zllvm | 9.17 | 10.36 | 59.35 | 4.5 | -0.21% [-7.07, 5.66] noise | -1.96% [-2.39, -1.72] faster | -4.89% [-7.07, -2.69] faster |
| hashmap/debug | control | 8.68 | 9.05 | 60.67 | 4.8 | -4.73% [-8.28, -1.37] faster | -0.16% [-0.31, 0.47] noise | 0.65% [-1.61, 0.67] noise |
| hashmap/release | base | 28.03 | 28.99 | 208.14 | 7.0 | | | |
| hashmap/release | zllvm | 27.65 | 28.80 | 206.73 | 6.4 | -0.69% [-1.54, 1.13] noise | -0.73% [-0.78, -0.46] faster | -7.85% [-9.01, -3.59] faster |
| hashmap/release | control | 27.33 | 28.39 | 207.72 | 6.7 | -1.14% [-3.82, -0.08] faster | -0.20% [-0.42, -0.01] faster | -4.25% [-5.12, 0.47] noise |
| containers/debug | base | 64.31 | 66.64 | 698.92 | 20.5 | | | |
| containers/debug | zllvm | 62.03 | 70.88 | 686.15 | 17.4 | -2.66% [-3.86, -0.98] faster | -1.88% [-1.96, -1.83] faster | -14.41% [-18.41, -13.61] faster |
| containers/debug | control | 64.47 | 65.19 | 699.67 | 20.6 | 0.26% [-1.51, 1.42] noise | 0.04% [-0.04, 0.20] noise | 0.00% [-1.70, 0.83] noise |
| containers/release | base | 201.12 | 220.45 | 1763.43 | 18.5 | | | |
| containers/release | zllvm | 196.37 | 210.85 | 1759.21 | 16.9 | -2.44% [-4.84, 2.76] noise | -0.23% [-0.31, -0.17] faster | -9.71% [-10.60, -6.72] faster |
| containers/release | control | 198.67 | 210.26 | 1763.53 | 17.9 | -3.30% [-6.07, 2.33] noise | -0.04% [-0.09, 0.01] noise | -2.98% [-3.73, -1.05] faster |
| blake3/debug | base | 329.98 | 358.80 | 4023.90 | 24.1 | | | |
| blake3/debug | zllvm | 326.82 | 346.58 | 3992.35 | 23.3 | -0.82% [-2.20, -0.57] faster | -0.77% [-0.82, -0.73] faster | -3.37% [-3.93, -1.32] faster |
| blake3/debug | control | 342.44 | 360.73 | 4023.76 | 24.1 | 1.32% [-0.68, 3.78] noise | -0.01% [-0.06, 0.03] noise | -0.57% [-1.42, 1.98] noise |
| blake3/release | base | 214.35 | 233.15 | 2367.06 | 9.7 | | | |
| blake3/release | zllvm | 211.31 | 223.02 | 2359.15 | 9.3 | -2.31% [-4.04, -0.64] faster | -0.34% [-0.35, -0.32] faster | -4.47% [-7.51, -3.57] faster |
| blake3/release | control | 223.80 | 231.25 | 2365.99 | 9.7 | -0.96% [-2.52, 8.10] noise | -0.02% [-0.07, -0.00] faster | -2.50% [-3.55, 0.32] noise |
| zig_lang/debug | base | 735.15 | 793.05 | 8597.62 | 140.7 | | | |
| zig_lang/debug | zllvm | 723.97 | 772.41 | 8450.62 | 128.5 | -0.44% [-4.22, 0.41] noise | -1.69% [-1.78, -1.61] faster | -9.16% [-10.10, -6.36] faster |
| zig_lang/debug | control | 739.54 | 797.67 | 8606.87 | 141.2 | 0.70% [0.13, 1.80] slower | 0.14% [0.05, 0.15] slower | 2.24% [-0.96, 4.97] noise |
| zig_lang/release | base | 4374.66 | 4722.56 | 40572.57 | 199.1 | | | |
| zig_lang/release | zllvm | 4551.04 | 4638.10 | 40461.69 | 189.3 | 2.03% [0.56, 5.71] slower | -0.27% [-0.28, -0.24] faster | -4.51% [-5.85, -4.30] faster |
| zig_lang/release | control | 4411.78 | 11648.29 | 40571.41 | 198.7 | 2.31% [-0.01, 29.98] noise | -0.01% [-0.02, 0.03] noise | -0.70% [-1.14, 1.77] noise |
| zig_collections/debug | base | 754.38 | 791.79 | 8644.27 | 142.7 | | | |
| zig_collections/debug | zllvm | 732.42 | 773.68 | 8496.23 | 130.5 | -3.75% [-4.33, -0.40] faster | -1.76% [-1.82, -1.71] faster | -5.93% [-12.13, -5.36] faster |
| zig_collections/debug | control | 769.68 | 795.51 | 8647.50 | 141.8 | -0.18% [-1.58, 5.80] noise | 0.05% [-0.05, 0.10] noise | -0.65% [-3.83, 1.38] noise |
| zig_collections/release | base | 4457.68 | 5791.70 | 42035.40 | 204.4 | | | |
| zig_collections/release | zllvm | 4545.10 | 4983.09 | 41900.64 | 195.5 | 1.05% [-3.50, 3.66] noise | -0.30% [-0.36, -0.28] faster | -3.87% [-4.84, -3.17] faster |
| zig_collections/release | control | 4550.15 | 4752.92 | 42026.47 | 202.1 | 0.48% [-0.63, 2.76] noise | -0.04% [-0.05, 0.01] noise | -1.19% [-1.85, -0.35] faster |
| zig_parser/debug | base | 852.72 | 871.34 | 9659.85 | 159.4 | | | |
| zig_parser/debug | zllvm | 805.79 | 832.38 | 9497.42 | 141.3 | -4.53% [-5.59, -2.73] faster | -1.69% [-1.73, -1.62] faster | -10.35% [-14.58, -8.11] faster |
| zig_parser/debug | control | 820.86 | 866.24 | 9666.98 | 155.0 | -1.01% [-1.85, -0.19] faster | 0.06% [-0.09, 0.08] noise | -3.12% [-4.62, -1.32] faster |
| zig_parser/release | base | 4873.65 | 5092.65 | 45437.04 | 228.4 | | | |
| zig_parser/release | zllvm | 4864.84 | 4996.67 | 45284.66 | 221.6 | -0.92% [-2.71, 0.37] noise | -0.33% [-0.35, -0.30] faster | -3.30% [-3.95, -2.90] faster |
| zig_parser/release | control | 4939.56 | 5142.57 | 45418.99 | 226.5 | 0.09% [-0.14, 2.25] noise | -0.03% [-0.05, -0.01] faster | -0.44% [-0.93, -0.42] faster |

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

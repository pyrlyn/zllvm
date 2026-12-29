# Benchmark run 20261229T175012

`tools/bench.zig`, 9 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: startup,compile,stages.
Commit `4c766ff39ea218cc9949e3972cc9ea5dd57a4635`; hashes, host and samples are in `raw.json`. Load 6.9 at the start, 6.9 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `base`

Geometric mean over the cases of (median of the side / median of `base`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| startup debug | zllvm | wall | 0.969 | 0 | 1 | 0 |
| startup debug | zllvm | instructions | 1.003 | 0 | 1 | 0 |
| startup debug | zllvm | peak memory | 0.989 | 0 | 1 | 0 |
| startup debug | control | wall | 0.950 | 0 | 1 | 0 |
| startup debug | control | instructions | 1.002 | 0 | 1 | 0 |
| startup debug | control | peak memory | 1.000 | 0 | 1 | 0 |
| startup release | zllvm | wall | 0.983 | 0 | 1 | 0 |
| startup release | zllvm | instructions | 0.998 | 0 | 1 | 0 |
| startup release | zllvm | peak memory | 0.972 | 1 | 0 | 0 |
| startup release | control | wall | 0.998 | 0 | 1 | 0 |
| startup release | control | instructions | 1.001 | 0 | 1 | 0 |
| startup release | control | peak memory | 0.977 | 0 | 1 | 0 |
| compile debug | zllvm | wall | 0.991 | 1 | 19 | 1 |
| compile debug | zllvm | instructions | 0.977 | 21 | 0 | 0 |
| compile debug | zllvm | peak memory | 0.992 | 1 | 19 | 1 |
| compile debug | control | wall | 0.991 | 3 | 18 | 0 |
| compile debug | control | instructions | 1.000 | 0 | 21 | 0 |
| compile debug | control | peak memory | 0.992 | 1 | 20 | 0 |
| compile release | zllvm | wall | 0.984 | 5 | 16 | 0 |
| compile release | zllvm | instructions | 0.963 | 21 | 0 | 0 |
| compile release | zllvm | peak memory | 0.990 | 3 | 18 | 0 |
| compile release | control | wall | 0.996 | 2 | 19 | 0 |
| compile release | control | instructions | 1.000 | 1 | 20 | 0 |
| compile release | control | peak memory | 0.990 | 2 | 19 | 0 |

## startup

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| empty/debug | base | 5.48 | 6.16 | 33.95 | 2.9 | | | |
| empty/debug | zllvm | 5.32 | 7.02 | 34.04 | 2.9 | -4.16% [-9.82, 11.11] noise | 0.26% [-0.27, 1.87] noise | -1.60% [-3.78, 1.13] noise |
| empty/debug | control | 5.21 | 6.22 | 34.01 | 2.9 | -7.45% [-11.01, 6.48] noise | 0.16% [-0.31, 0.46] noise | 1.08% [-2.16, 2.84] noise |
| empty/release | base | 5.34 | 6.05 | 37.47 | 3.3 | | | |
| empty/release | zllvm | 5.25 | 6.29 | 37.40 | 3.2 | -0.69% [-9.58, 2.04] noise | -0.51% [-0.63, 0.26] noise | -1.89% [-4.20, -0.96] faster |
| empty/release | control | 5.33 | 6.68 | 37.50 | 3.3 | -0.37% [-5.47, 1.60] noise | -0.01% [-0.70, 0.56] noise | -0.93% [-2.35, 0.96] noise |

## compile

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| int_arith/debug | base | 9.32 | 10.05 | 80.74 | 5.1 | | | |
| int_arith/debug | zllvm | 9.16 | 9.85 | 78.67 | 5.1 | -2.94% [-4.85, 2.16] noise | -2.53% [-2.62, -2.29] faster | -0.60% [-3.51, 1.86] noise |
| int_arith/debug | control | 9.41 | 10.05 | 80.73 | 5.2 | -0.33% [-2.85, 2.06] noise | 0.13% [-0.06, 0.29] noise | 0.61% [-2.05, 1.81] noise |
| int_arith/release | base | 38.32 | 41.13 | 446.79 | 6.8 | | | |
| int_arith/release | zllvm | 37.36 | 39.28 | 413.54 | 6.6 | -2.91% [-6.83, 2.27] noise | -7.40% [-7.60, -7.33] faster | -2.20% [-6.96, 1.45] noise |
| int_arith/release | control | 39.03 | 40.78 | 446.56 | 6.6 | 0.00% [-2.66, 6.09] noise | -0.04% [-0.12, 0.02] noise | -4.06% [-6.59, 2.29] noise |
| fp_arith/debug | base | 9.50 | 10.40 | 74.70 | 4.9 | | | |
| fp_arith/debug | zllvm | 9.33 | 10.07 | 72.64 | 5.0 | -0.66% [-3.12, 2.26] noise | -2.64% [-3.01, -2.49] faster | 1.33% [0.00, 1.61] slower |
| fp_arith/debug | control | 9.52 | 10.13 | 74.54 | 4.8 | 0.60% [-5.61, 3.55] noise | -0.01% [-0.30, 0.10] noise | -0.94% [-3.82, 2.99] noise |
| fp_arith/release | base | 30.81 | 33.81 | 298.45 | 6.5 | | | |
| fp_arith/release | zllvm | 30.17 | 32.02 | 291.17 | 6.5 | -1.26% [-2.55, 0.07] noise | -2.45% [-2.62, -2.16] faster | -2.47% [-3.73, -1.43] faster |
| fp_arith/release | control | 30.46 | 31.15 | 298.28 | 6.5 | -2.06% [-4.39, -0.85] faster | -0.04% [-0.09, 0.08] noise | -2.34% [-3.07, 0.00] noise |
| abi/debug | base | 21.20 | 22.62 | 179.81 | 5.7 | | | |
| abi/debug | zllvm | 21.19 | 24.04 | 174.75 | 5.6 | -0.18% [-7.69, 2.40] noise | -2.69% [-3.08, -2.51] faster | -0.56% [-2.20, 1.43] noise |
| abi/debug | control | 21.17 | 22.58 | 180.00 | 5.6 | -0.57% [-3.57, 3.36] noise | -0.01% [-0.09, 0.13] noise | -0.28% [-3.26, 2.87] noise |
| abi/release | base | 90.85 | 98.24 | 1043.91 | 8.0 | | | |
| abi/release | zllvm | 89.79 | 95.97 | 1014.34 | 7.8 | -1.31% [-4.93, -0.28] faster | -2.83% [-2.89, -2.68] faster | -2.78% [-4.78, 0.20] noise |
| abi/release | control | 91.11 | 98.42 | 1044.24 | 7.9 | -0.14% [-1.89, 1.30] noise | 0.01% [-0.02, 0.18] noise | -0.80% [-3.48, 1.57] noise |
| control_flow/debug | base | 10.30 | 10.71 | 81.90 | 5.2 | | | |
| control_flow/debug | zllvm | 10.06 | 11.15 | 79.84 | 5.0 | -0.97% [-6.68, 3.69] noise | -2.58% [-3.14, -2.38] faster | -3.95% [-4.23, 0.92] noise |
| control_flow/debug | control | 10.18 | 10.69 | 81.83 | 5.1 | -1.21% [-4.75, 1.94] noise | -0.02% [-0.33, 0.11] noise | -0.61% [-4.20, 0.91] noise |
| control_flow/release | base | 41.45 | 43.71 | 382.13 | 7.8 | | | |
| control_flow/release | zllvm | 40.98 | 43.12 | 367.17 | 7.8 | -1.61% [-4.63, 0.12] noise | -3.92% [-4.05, -3.81] faster | -0.40% [-4.41, 0.61] noise |
| control_flow/release | control | 40.91 | 43.49 | 381.96 | 7.8 | -1.45% [-5.02, -0.66] faster | -0.08% [-0.20, 0.05] noise | -1.20% [-2.47, 0.40] noise |
| memory/debug | base | 12.62 | 21.40 | 110.66 | 6.4 | | | |
| memory/debug | zllvm | 12.42 | 12.79 | 108.19 | 6.2 | -2.30% [-4.54, 0.26] noise | -2.24% [-2.40, -2.07] faster | -0.25% [-3.66, 0.75] noise |
| memory/debug | control | 12.40 | 12.77 | 110.68 | 6.1 | -0.39% [-8.85, 0.48] noise | 0.08% [-0.44, 0.29] noise | -3.25% [-5.13, 0.73] noise |
| memory/release | base | 102.07 | 107.92 | 1240.20 | 10.9 | | | |
| memory/release | zllvm | 98.33 | 106.49 | 1215.35 | 11.0 | -2.40% [-4.71, -0.01] faster | -2.02% [-2.87, -1.33] faster | 3.23% [-1.35, 6.46] noise |
| memory/release | control | 103.97 | 107.23 | 1241.42 | 11.3 | 0.58% [-1.76, 5.26] noise | -0.06% [-0.52, 0.54] noise | 1.50% [-4.73, 7.42] noise |
| link/debug | base | 13.68 | 14.84 | 98.38 | 4.4 | | | |
| link/debug | zllvm | 13.79 | 15.60 | 96.48 | 4.5 | 1.22% [-5.23, 12.39] noise | -1.96% [-2.39, -1.38] faster | 0.70% [-0.71, 3.60] noise |
| link/debug | control | 13.78 | 14.92 | 98.48 | 4.4 | 1.83% [-2.59, 4.92] noise | 0.16% [-0.25, 0.38] noise | -0.72% [-4.61, 3.53] noise |
| link/release | base | 25.18 | 25.65 | 187.62 | 5.8 | | | |
| link/release | zllvm | 24.96 | 26.03 | 180.81 | 5.7 | 0.05% [-1.89, 1.98] noise | -3.68% [-3.85, -3.54] faster | -1.08% [-4.56, 3.10] noise |
| link/release | control | 25.30 | 25.84 | 187.87 | 5.7 | 0.27% [-1.35, 2.75] noise | 0.09% [-0.03, 0.26] noise | -1.34% [-1.90, 1.66] noise |
| cxx/debug | base | 60.22 | 61.55 | 707.76 | 19.7 | | | |
| cxx/debug | zllvm | 59.76 | 77.63 | 681.93 | 19.8 | -0.75% [-3.43, 6.47] noise | -3.75% [-3.94, -3.64] faster | -0.39% [-2.01, 0.79] noise |
| cxx/debug | control | 60.38 | 65.98 | 709.30 | 19.7 | 1.09% [-1.07, 6.12] noise | 0.11% [-0.07, 0.22] noise | 0.16% [-2.91, 1.67] noise |
| cxx/release | base | 198.84 | 216.12 | 1968.59 | 17.6 | | | |
| cxx/release | zllvm | 188.16 | 192.62 | 1831.39 | 17.3 | -5.94% [-10.50, -2.82] faster | -6.96% [-7.00, -6.87] faster | -1.51% [-2.98, 3.18] noise |
| cxx/release | control | 194.59 | 205.56 | 1966.89 | 17.8 | -1.28% [-8.24, 0.50] noise | -0.09% [-0.14, 0.01] noise | 1.24% [-0.88, 2.83] noise |
| threads/debug | base | 7.88 | 8.16 | 53.81 | 4.5 | | | |
| threads/debug | zllvm | 7.79 | 8.48 | 52.85 | 4.5 | -1.17% [-6.37, 7.10] noise | -1.82% [-2.11, -1.44] faster | 0.00% [-3.77, 2.86] noise |
| threads/debug | control | 7.76 | 8.06 | 53.87 | 4.6 | -1.18% [-7.67, 3.61] noise | 0.24% [-0.34, 0.66] noise | 0.34% [-1.04, 1.73] noise |
| threads/release | base | 17.56 | 18.07 | 135.21 | 5.7 | | | |
| threads/release | zllvm | 17.07 | 17.53 | 131.45 | 5.6 | -0.25% [-5.21, 2.03] noise | -2.88% [-3.04, -2.50] faster | -2.09% [-5.64, 3.10] noise |
| threads/release | control | 17.58 | 18.19 | 135.33 | 5.6 | 0.10% [-2.67, 6.68] noise | 0.10% [-0.20, 0.23] noise | -0.55% [-6.04, 2.47] noise |
| vec/debug | base | 11.12 | 11.28 | 94.16 | 5.5 | | | |
| vec/debug | zllvm | 10.78 | 11.76 | 91.93 | 5.5 | -0.99% [-4.18, 7.20] noise | -2.24% [-2.65, -2.11] faster | 0.86% [-0.28, 2.60] noise |
| vec/debug | control | 10.85 | 10.99 | 94.20 | 5.3 | -2.13% [-4.92, -0.18] faster | -0.01% [-0.26, 0.13] noise | -3.41% [-3.99, 2.56] noise |
| vec/release | base | 62.84 | 66.03 | 761.31 | 9.6 | | | |
| vec/release | zllvm | 62.54 | 65.66 | 738.72 | 9.5 | -0.27% [-2.84, 1.57] noise | -2.94% [-2.99, -2.87] faster | -1.95% [-3.48, 1.15] noise |
| vec/release | control | 62.60 | 64.61 | 761.03 | 9.5 | -1.40% [-2.01, 0.66] noise | -0.03% [-0.12, 0.05] noise | -1.63% [-4.76, 3.77] noise |
| errors/debug | base | 8.08 | 8.55 | 56.61 | 4.5 | | | |
| errors/debug | zllvm | 8.10 | 8.34 | 55.53 | 4.5 | 0.87% [-5.20, 6.20] noise | -1.97% [-2.34, -1.80] faster | -2.72% [-5.96, 7.04] noise |
| errors/debug | control | 7.89 | 8.23 | 56.71 | 4.5 | -0.61% [-5.33, 2.28] noise | 0.20% [-0.38, 0.52] noise | -3.45% [-5.61, 8.15] noise |
| errors/release | base | 16.99 | 17.13 | 129.54 | 5.8 | | | |
| errors/release | zllvm | 16.63 | 17.07 | 124.92 | 5.8 | -1.90% [-2.42, 2.26] noise | -3.58% [-3.78, -3.28] faster | -0.54% [-3.17, 0.27] noise |
| errors/release | control | 16.86 | 17.33 | 129.50 | 5.8 | -1.25% [-2.43, 4.18] noise | -0.07% [-0.19, 0.31] noise | -1.60% [-5.61, 1.92] noise |
| nbody/debug | base | 7.85 | 8.05 | 58.67 | 4.5 | | | |
| nbody/debug | zllvm | 7.80 | 8.09 | 57.42 | 4.6 | -0.13% [-2.06, 0.93] noise | -1.98% [-2.36, -1.59] faster | 1.38% [-2.96, 2.79] noise |
| nbody/debug | control | 7.80 | 8.01 | 58.65 | 4.6 | -0.14% [-2.78, 2.13] noise | -0.00% [-0.44, 0.57] noise | -1.74% [-3.45, 3.11] noise |
| nbody/release | base | 26.54 | 27.50 | 272.85 | 6.6 | | | |
| nbody/release | zllvm | 26.53 | 27.14 | 267.07 | 6.5 | -0.03% [-4.42, 0.52] noise | -2.19% [-2.22, -2.10] faster | -2.87% [-5.40, 0.48] noise |
| nbody/release | control | 26.65 | 29.07 | 272.78 | 6.5 | -0.33% [-2.02, 2.60] noise | -0.02% [-0.08, 0.14] noise | -2.37% [-6.35, 2.37] noise |
| perm/debug | base | 7.08 | 7.27 | 47.62 | 4.4 | | | |
| perm/debug | zllvm | 7.00 | 7.72 | 46.70 | 4.3 | -0.43% [-4.84, 5.85] noise | -1.94% [-2.51, -1.23] faster | -3.25% [-8.19, 2.96] noise |
| perm/debug | control | 6.92 | 7.22 | 47.52 | 4.4 | -1.94% [-5.60, 1.76] noise | -0.06% [-0.82, 0.39] noise | -2.78% [-4.44, 0.72] noise |
| perm/release | base | 18.99 | 19.92 | 144.56 | 6.0 | | | |
| perm/release | zllvm | 18.76 | 18.88 | 138.48 | 5.9 | -1.51% [-5.08, 0.97] noise | -4.26% [-4.47, -4.08] faster | -1.07% [-1.57, 0.53] noise |
| perm/release | control | 19.01 | 19.43 | 144.53 | 5.9 | -0.27% [-3.76, 1.17] noise | 0.06% [-0.39, 0.11] noise | -1.31% [-5.21, 0.81] noise |
| mandel/debug | base | 7.04 | 7.48 | 47.73 | 4.4 | | | |
| mandel/debug | zllvm | 7.03 | 7.30 | 46.75 | 4.1 | -0.19% [-6.06, 0.65] noise | -1.87% [-2.51, -1.74] faster | -4.28% [-6.76, -0.76] faster |
| mandel/debug | control | 7.05 | 7.26 | 47.78 | 4.2 | -0.73% [-3.83, 2.78] noise | 0.10% [-0.23, 0.36] noise | -5.43% [-6.76, 0.72] noise |
| mandel/release | base | 11.52 | 12.47 | 81.17 | 5.1 | | | |
| mandel/release | zllvm | 11.41 | 12.06 | 78.89 | 5.1 | 0.16% [-3.68, 0.97] noise | -2.92% [-3.16, -2.45] faster | 0.32% [-4.44, 4.63] noise |
| mandel/release | control | 11.56 | 12.23 | 81.19 | 5.1 | -0.97% [-3.35, 1.65] noise | -0.04% [-0.23, 0.23] noise | -2.10% [-3.82, 2.48] noise |
| sha256/debug | base | 8.08 | 8.69 | 62.07 | 4.8 | | | |
| sha256/debug | zllvm | 7.99 | 8.85 | 60.56 | 4.7 | -3.28% [-6.62, 3.39] noise | -2.41% [-2.56, -2.16] faster | -1.31% [-5.92, 2.33] noise |
| sha256/debug | control | 7.97 | 8.35 | 62.04 | 4.7 | -1.52% [-3.68, -0.55] faster | -0.04% [-0.26, 0.20] noise | -1.00% [-3.74, -0.33] faster |
| sha256/release | base | 34.40 | 35.74 | 346.03 | 7.3 | | | |
| sha256/release | zllvm | 34.12 | 35.12 | 335.84 | 7.1 | -1.99% [-3.27, 0.35] noise | -2.95% [-3.04, -2.90] faster | -1.72% [-4.67, 0.22] noise |
| sha256/release | control | 33.88 | 35.78 | 346.23 | 7.1 | -1.50% [-4.25, 0.27] noise | 0.04% [-0.00, 0.06] noise | -0.64% [-5.01, 2.37] noise |
| lz/debug | base | 8.14 | 8.61 | 60.15 | 4.7 | | | |
| lz/debug | zllvm | 8.01 | 8.19 | 58.89 | 4.7 | -3.41% [-6.12, 3.44] noise | -2.08% [-2.33, -1.92] faster | 1.34% [-0.33, 4.03] noise |
| lz/debug | control | 8.03 | 8.36 | 60.43 | 4.8 | -1.96% [-4.59, 2.62] noise | 0.47% [-0.19, 0.56] noise | 0.33% [-1.00, 4.03] noise |
| lz/release | base | 23.23 | 24.17 | 178.81 | 6.5 | | | |
| lz/release | zllvm | 22.61 | 23.62 | 172.26 | 6.5 | -2.78% [-4.38, -0.96] faster | -3.65% [-4.01, -3.51] faster | -0.48% [-4.94, 3.57] noise |
| lz/release | control | 22.64 | 25.05 | 179.04 | 6.5 | -0.83% [-2.77, 4.22] noise | 0.06% [-0.09, 0.21] noise | 0.24% [-2.78, 3.47] noise |
| interp/debug | base | 7.59 | 7.76 | 53.12 | 4.7 | | | |
| interp/debug | zllvm | 7.51 | 7.64 | 52.03 | 4.5 | -0.69% [-4.77, 0.53] noise | -2.18% [-2.67, -1.51] faster | -3.40% [-4.92, 0.69] noise |
| interp/debug | control | 7.55 | 7.92 | 53.01 | 4.6 | -0.23% [-4.96, 3.35] noise | 0.24% [-0.71, 0.35] noise | 1.33% [-2.94, 2.41] noise |
| interp/release | base | 12.90 | 13.25 | 94.10 | 5.7 | | | |
| interp/release | zllvm | 12.68 | 13.04 | 91.64 | 5.6 | -0.20% [-3.93, 0.35] noise | -2.70% [-2.96, -2.45] faster | -1.64% [-4.09, -0.82] faster |
| interp/release | control | 12.71 | 13.00 | 94.17 | 5.5 | -1.59% [-3.76, 1.09] noise | 0.17% [-0.20, 0.23] noise | -3.28% [-6.06, -1.37] faster |
| matmul/debug | base | 7.39 | 7.71 | 53.11 | 4.6 | | | |
| matmul/debug | zllvm | 7.24 | 7.54 | 52.15 | 4.5 | -2.51% [-6.87, 2.96] noise | -1.91% [-2.38, -1.71] faster | -2.40% [-6.93, 0.00] noise |
| matmul/debug | control | 7.16 | 7.49 | 53.20 | 4.5 | -1.86% [-8.48, 2.25] noise | 0.28% [-0.36, 0.42] noise | -1.34% [-4.01, 1.73] noise |
| matmul/release | base | 19.31 | 21.10 | 157.00 | 6.2 | | | |
| matmul/release | zllvm | 18.65 | 19.56 | 150.51 | 6.1 | -2.59% [-7.61, 0.28] noise | -4.24% [-4.39, -3.88] faster | -2.51% [-4.93, 2.53] noise |
| matmul/release | control | 18.99 | 19.40 | 156.92 | 6.0 | -3.84% [-6.13, 1.28] noise | -0.06% [-0.41, 0.17] noise | -3.27% [-4.93, 1.25] noise |
| sort/debug | base | 8.58 | 8.81 | 65.92 | 4.7 | | | |
| sort/debug | zllvm | 8.49 | 8.66 | 64.37 | 4.7 | -1.07% [-3.56, 1.16] noise | -2.36% [-2.71, -2.11] faster | -0.33% [-3.36, 0.67] noise |
| sort/debug | control | 8.53 | 8.63 | 65.92 | 4.7 | -1.95% [-3.51, 0.64] noise | 0.15% [-0.11, 0.63] noise | -0.33% [-1.01, 1.00] noise |
| sort/release | base | 31.82 | 34.52 | 268.42 | 6.8 | | | |
| sort/release | zllvm | 30.76 | 33.65 | 255.21 | 6.7 | -1.26% [-5.04, -0.26] faster | -4.97% [-5.12, -4.84] faster | -2.50% [-6.45, -0.70] faster |
| sort/release | control | 31.33 | 34.93 | 268.40 | 6.8 | 0.21% [-3.27, 2.92] noise | 0.05% [-0.07, 0.17] noise | -0.47% [-4.61, 1.63] noise |
| hashmap/debug | base | 8.32 | 9.03 | 61.48 | 4.6 | | | |
| hashmap/debug | zllvm | 8.32 | 8.47 | 60.03 | 4.7 | -1.78% [-6.23, 2.00] noise | -2.23% [-2.68, -1.82] faster | 1.01% [-2.88, 2.82] noise |
| hashmap/debug | control | 8.21 | 8.96 | 61.55 | 4.8 | 0.02% [-1.36, 4.02] noise | 0.15% [-0.05, 0.51] noise | 3.01% [-1.28, 4.38] noise |
| hashmap/release | base | 26.53 | 29.24 | 214.54 | 6.8 | | | |
| hashmap/release | zllvm | 26.43 | 28.53 | 207.50 | 6.8 | -0.70% [-2.25, 1.51] noise | -3.18% [-3.32, -3.10] faster | 0.23% [-2.69, 2.90] noise |
| hashmap/release | control | 26.68 | 29.53 | 214.54 | 6.7 | -0.74% [-1.95, 2.48] noise | -0.04% [-0.09, 0.04] noise | -2.47% [-4.22, 4.35] noise |
| containers/debug | base | 63.56 | 67.13 | 732.01 | 20.2 | | | |
| containers/debug | zllvm | 62.12 | 64.69 | 703.73 | 20.1 | -3.51% [-4.75, -1.41] faster | -3.87% [-3.99, -3.78] faster | -0.31% [-3.01, 1.74] noise |
| containers/debug | control | 62.22 | 65.89 | 731.71 | 19.9 | -1.34% [-4.60, -0.39] faster | -0.04% [-0.15, 0.08] noise | -1.55% [-2.16, 1.87] noise |
| containers/release | base | 190.60 | 199.10 | 1882.38 | 17.9 | | | |
| containers/release | zllvm | 196.98 | 201.99 | 1762.81 | 18.2 | -0.14% [-4.07, 5.77] noise | -6.31% [-6.41, -6.25] faster | 0.60% [-2.55, 4.38] noise |
| containers/release | control | 191.64 | 213.45 | 1881.80 | 17.8 | 1.08% [-1.21, 5.58] noise | 0.01% [-0.13, 0.08] noise | -0.34% [-2.49, 0.89] noise |
| blake3/debug | base | 311.79 | 318.27 | 4067.54 | 23.8 | | | |
| blake3/debug | zllvm | 325.84 | 340.10 | 4022.43 | 23.8 | 2.89% [2.38, 5.50] slower | -1.10% [-1.16, -1.07] faster | 0.07% [-1.57, 1.46] noise |
| blake3/debug | control | 315.52 | 354.12 | 4067.24 | 23.8 | 0.94% [-0.49, 3.27] noise | -0.02% [-0.03, 0.04] noise | 0.52% [-0.65, 1.06] noise |
| blake3/release | base | 204.12 | 217.07 | 2407.92 | 9.4 | | | |
| blake3/release | zllvm | 204.07 | 213.88 | 2364.11 | 9.4 | 0.51% [-5.34, 2.67] noise | -1.79% [-1.83, -1.77] faster | -1.16% [-4.71, 2.02] noise |
| blake3/release | control | 204.45 | 208.81 | 2406.17 | 9.2 | 0.16% [-5.44, 0.98] noise | -0.04% [-0.12, -0.02] faster | -2.35% [-9.73, -1.66] faster |

## Stages of this build, instr

Millions of instructions retired, p50. `process` is launch, dynamic linking and exit; `emit` is code generation and object writing.

| case | read | parse | verify | target | optimize | emit | cleanup | write | process |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| empty/debug | 0.25 | 0.90 | 0.02 | 0.71 | 0.01 | 2.23 | 0.06 | 0.70 | 29.36 |
| empty/release | 0.25 | 0.92 | 0.02 | 0.71 | 0.97 | 4.67 | 0.06 | 0.72 | 29.27 |
| int_arith/debug | 0.27 | 10.80 | 0.01 | 0.62 | 0.01 | 36.26 | 0.81 | 0.87 | 29.37 |
| int_arith/release | 0.27 | 6.46 | 2.63 | 0.62 | 201.46 | 171.95 | 0.61 | 0.75 | 29.16 |
| fp_arith/debug | 0.27 | 9.36 | 0.01 | 0.62 | 0.01 | 31.80 | 0.70 | 0.75 | 29.29 |
| fp_arith/release | 0.27 | 5.74 | 2.23 | 0.62 | 134.49 | 117.36 | 0.51 | 0.75 | 29.32 |
| abi/debug | 0.55 | 24.92 | 0.02 | 1.25 | 0.01 | 86.58 | 1.82 | 1.68 | 58.71 |
| abi/release | 0.55 | 13.88 | 6.29 | 1.24 | 443.43 | 487.83 | 1.56 | 1.49 | 58.41 |
| control_flow/debug | 0.27 | 10.29 | 0.01 | 0.62 | 0.01 | 37.81 | 0.83 | 0.84 | 29.33 |
| control_flow/release | 0.27 | 5.97 | 2.41 | 0.61 | 187.35 | 140.25 | 0.66 | 0.75 | 29.30 |
| memory/debug | 0.28 | 17.98 | 0.01 | 0.61 | 0.01 | 57.86 | 1.39 | 0.85 | 29.18 |
| memory/release | 0.27 | 10.60 | 4.83 | 0.62 | 812.30 | 359.80 | 1.27 | 0.76 | 29.29 |
| link/debug | 0.54 | 7.93 | 0.03 | 1.23 | 0.02 | 26.30 | 0.65 | 1.45 | 58.59 |
| link/release | 0.54 | 4.98 | 1.52 | 1.26 | 55.16 | 57.41 | 0.49 | 1.45 | 58.55 |
| cxx/debug | 0.80 | 162.16 | 0.01 | 0.62 | 0.01 | 471.03 | 11.13 | 6.55 | 29.53 |
| cxx/release | 0.49 | 67.84 | 40.45 | 0.62 | 1203.48 | 486.79 | 2.32 | 0.88 | 29.47 |
| threads/debug | 0.26 | 5.26 | 0.01 | 0.62 | 0.01 | 16.26 | 0.44 | 0.73 | 29.22 |
| threads/release | 0.26 | 3.19 | 1.15 | 0.62 | 45.29 | 50.86 | 0.34 | 0.74 | 29.14 |
| vec/debug | 0.27 | 12.56 | 0.01 | 0.62 | 0.01 | 47.58 | 1.00 | 0.79 | 29.35 |
| vec/release | 0.27 | 9.33 | 4.15 | 0.61 | 316.25 | 377.42 | 1.18 | 0.72 | 29.12 |
| errors/debug | 0.29 | 6.22 | 0.01 | 0.61 | 0.01 | 18.00 | 0.48 | 0.78 | 29.25 |
| errors/release | 0.26 | 3.70 | 1.31 | 0.61 | 40.83 | 48.33 | 0.32 | 0.73 | 29.33 |
| nbody/debug | 0.28 | 6.09 | 0.01 | 0.62 | 0.01 | 20.04 | 0.49 | 0.70 | 29.25 |
| nbody/release | 0.26 | 4.03 | 1.42 | 0.62 | 129.40 | 101.32 | 0.45 | 0.75 | 29.13 |
| perm/debug | 0.26 | 3.56 | 0.01 | 0.62 | 0.01 | 12.15 | 0.32 | 0.73 | 29.36 |
| perm/release | 0.26 | 2.53 | 0.82 | 0.62 | 46.81 | 57.23 | 0.31 | 0.73 | 29.30 |
| mandel/debug | 0.28 | 3.62 | 0.01 | 0.62 | 0.01 | 12.26 | 0.30 | 0.72 | 29.21 |
| mandel/release | 0.26 | 2.54 | 0.78 | 0.62 | 20.01 | 24.84 | 0.21 | 0.72 | 29.17 |
| sha256/debug | 0.29 | 7.17 | 0.01 | 0.62 | 0.01 | 22.11 | 0.57 | 0.72 | 29.36 |
| sha256/release | 0.26 | 4.49 | 1.66 | 0.63 | 200.36 | 98.45 | 0.54 | 0.73 | 29.32 |
| lz/debug | 0.27 | 7.13 | 0.01 | 0.63 | 0.01 | 20.55 | 0.56 | 0.72 | 29.36 |
| lz/release | 0.26 | 4.39 | 1.68 | 0.62 | 78.47 | 56.68 | 0.40 | 0.71 | 29.10 |
| interp/debug | 0.26 | 5.06 | 0.01 | 0.63 | 0.01 | 15.76 | 0.42 | 0.73 | 29.25 |
| interp/release | 0.26 | 3.39 | 1.12 | 0.63 | 28.71 | 27.41 | 0.28 | 0.71 | 29.08 |
| matmul/debug | 0.26 | 4.69 | 0.01 | 0.62 | 0.01 | 16.30 | 0.40 | 0.76 | 29.25 |
| matmul/release | 0.26 | 3.08 | 1.06 | 0.63 | 57.51 | 57.95 | 0.31 | 0.73 | 29.23 |
| sort/debug | 0.27 | 7.78 | 0.01 | 0.62 | 0.01 | 25.21 | 0.61 | 0.73 | 29.18 |
| sort/release | 0.26 | 4.84 | 2.04 | 0.62 | 111.09 | 106.06 | 0.47 | 0.75 | 29.11 |
| hashmap/debug | 0.29 | 7.17 | 0.01 | 0.62 | 0.01 | 21.71 | 0.54 | 0.76 | 29.29 |
| hashmap/release | 0.26 | 4.53 | 1.75 | 0.64 | 96.09 | 74.26 | 0.40 | 0.73 | 29.28 |
| containers/debug | 0.84 | 168.29 | 0.01 | 0.62 | 0.01 | 486.60 | 11.54 | 6.58 | 29.46 |
| containers/release | 0.53 | 68.93 | 42.02 | 0.62 | 1139.84 | 478.18 | 2.42 | 0.83 | 29.37 |
| blake3/debug | 1.67 | 296.70 | 0.05 | 3.10 | 0.03 | 3543.48 | 26.41 | 6.62 | 146.71 |
| blake3/release | 1.49 | 28.86 | 12.79 | 3.11 | 1216.95 | 949.82 | 2.95 | 3.71 | 146.51 |

## Stages of this build, wall

Milliseconds, p50. `process` is launch, dynamic linking and exit; `emit` is code generation and object writing.

| case | read | parse | verify | target | optimize | emit | cleanup | write | process |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| empty/debug | 0.08 | 0.13 | 0.00 | 0.09 | 0.00 | 0.31 | 0.01 | 0.14 | 4.22 |
| empty/release | 0.07 | 0.13 | 0.00 | 0.09 | 0.17 | 0.60 | 0.01 | 0.14 | 4.06 |
| int_arith/debug | 0.08 | 0.98 | 0.00 | 0.09 | 0.00 | 3.52 | 0.11 | 0.19 | 4.23 |
| int_arith/release | 0.09 | 0.59 | 0.25 | 0.09 | 17.21 | 14.19 | 0.10 | 0.27 | 4.89 |
| fp_arith/debug | 0.09 | 0.91 | 0.00 | 0.09 | 0.00 | 3.26 | 0.10 | 0.18 | 4.53 |
| fp_arith/release | 0.08 | 0.55 | 0.21 | 0.09 | 12.85 | 10.88 | 0.09 | 0.24 | 4.91 |
| abi/debug | 0.17 | 2.27 | 0.01 | 0.17 | 0.00 | 8.69 | 0.24 | 0.43 | 8.91 |
| abi/release | 0.19 | 1.29 | 0.59 | 0.18 | 38.78 | 39.39 | 0.27 | 0.51 | 9.91 |
| control_flow/debug | 0.09 | 0.99 | 0.00 | 0.09 | 0.00 | 3.77 | 0.12 | 0.23 | 4.54 |
| control_flow/release | 0.09 | 0.57 | 0.24 | 0.09 | 19.87 | 14.29 | 0.13 | 0.24 | 4.92 |
| memory/debug | 0.09 | 1.57 | 0.00 | 0.09 | 0.00 | 5.57 | 0.18 | 0.19 | 4.44 |
| memory/release | 0.10 | 0.92 | 0.44 | 0.09 | 64.46 | 29.27 | 0.22 | 0.27 | 5.23 |
| link/debug | 0.16 | 0.93 | 0.01 | 0.17 | 0.00 | 3.24 | 0.12 | 0.34 | 8.52 |
| link/release | 0.19 | 0.62 | 0.19 | 0.18 | 7.36 | 7.18 | 0.12 | 0.42 | 9.16 |
| cxx/debug | 0.18 | 12.72 | 0.01 | 0.12 | 0.00 | 38.14 | 1.29 | 1.38 | 4.99 |
| cxx/release | 0.14 | 5.06 | 3.16 | 0.11 | 127.36 | 47.74 | 0.40 | 0.39 | 5.12 |
| threads/debug | 0.08 | 0.59 | 0.00 | 0.09 | 0.00 | 1.99 | 0.08 | 0.17 | 4.41 |
| threads/release | 0.09 | 0.37 | 0.13 | 0.09 | 5.75 | 5.68 | 0.07 | 0.27 | 4.75 |
| vec/debug | 0.08 | 1.16 | 0.00 | 0.09 | 0.00 | 4.51 | 0.13 | 0.23 | 4.41 |
| vec/release | 0.10 | 0.82 | 0.36 | 0.09 | 27.59 | 28.02 | 0.20 | 0.25 | 4.90 |
| errors/debug | 0.08 | 0.70 | 0.00 | 0.09 | 0.00 | 2.16 | 0.08 | 0.19 | 4.45 |
| errors/release | 0.09 | 0.41 | 0.15 | 0.09 | 5.34 | 5.65 | 0.07 | 0.22 | 4.64 |
| nbody/debug | 0.07 | 0.67 | 0.00 | 0.09 | 0.00 | 2.23 | 0.08 | 0.19 | 4.34 |
| nbody/release | 0.09 | 0.44 | 0.15 | 0.09 | 12.13 | 8.56 | 0.09 | 0.25 | 4.77 |
| perm/debug | 0.08 | 0.43 | 0.00 | 0.08 | 0.00 | 1.58 | 0.06 | 0.17 | 4.41 |
| perm/release | 0.09 | 0.30 | 0.10 | 0.09 | 6.57 | 6.56 | 0.07 | 0.25 | 4.71 |
| mandel/debug | 0.08 | 0.45 | 0.00 | 0.09 | 0.00 | 1.61 | 0.06 | 0.16 | 4.34 |
| mandel/release | 0.08 | 0.31 | 0.10 | 0.09 | 3.15 | 3.22 | 0.05 | 0.19 | 4.57 |
| sha256/debug | 0.10 | 0.75 | 0.00 | 0.09 | 0.00 | 2.51 | 0.09 | 0.17 | 4.41 |
| sha256/release | 0.10 | 0.46 | 0.17 | 0.09 | 18.20 | 9.54 | 0.11 | 0.30 | 4.78 |
| lz/debug | 0.09 | 0.73 | 0.00 | 0.09 | 0.00 | 2.34 | 0.09 | 0.19 | 4.34 |
| lz/release | 0.10 | 0.45 | 0.17 | 0.09 | 10.26 | 6.46 | 0.09 | 0.26 | 4.80 |
| interp/debug | 0.09 | 0.57 | 0.00 | 0.08 | 0.00 | 1.88 | 0.07 | 0.17 | 4.44 |
| interp/release | 0.07 | 0.38 | 0.13 | 0.09 | 3.83 | 3.47 | 0.06 | 0.25 | 4.64 |
| matmul/debug | 0.07 | 0.52 | 0.00 | 0.08 | 0.00 | 1.93 | 0.07 | 0.19 | 4.25 |
| matmul/release | 0.09 | 0.35 | 0.12 | 0.09 | 7.11 | 6.30 | 0.07 | 0.22 | 4.76 |
| sort/debug | 0.09 | 0.77 | 0.00 | 0.09 | 0.00 | 2.65 | 0.09 | 0.17 | 4.45 |
| sort/release | 0.09 | 0.47 | 0.20 | 0.09 | 13.79 | 11.24 | 0.10 | 0.24 | 4.81 |
| hashmap/debug | 0.09 | 0.74 | 0.00 | 0.09 | 0.00 | 2.48 | 0.09 | 0.19 | 4.41 |
| hashmap/release | 0.09 | 0.46 | 0.18 | 0.09 | 12.28 | 8.42 | 0.09 | 0.24 | 4.82 |
| containers/debug | 0.18 | 13.05 | 0.01 | 0.12 | 0.00 | 40.22 | 1.37 | 1.05 | 4.87 |
| containers/release | 0.14 | 5.10 | 3.27 | 0.10 | 122.03 | 48.85 | 0.43 | 0.27 | 5.19 |
| blake3/debug | 0.47 | 23.13 | 0.02 | 0.47 | 0.01 | 264.34 | 2.99 | 1.40 | 23.21 |
| blake3/release | 0.47 | 2.65 | 1.19 | 0.43 | 101.15 | 79.16 | 0.59 | 1.30 | 23.84 |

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

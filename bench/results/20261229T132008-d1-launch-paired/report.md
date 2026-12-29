# Benchmark run 20261229T132008

`tools/bench.zig`, 7 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: startup,compile.
Commit `cfa141898f2d8082ab8dabec0e627c1060670900`; hashes, host and samples are in `raw.json`. Load 14.3 at the start, 14.3 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `base`

Geometric mean over the cases of (median of the side / median of `base`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| startup debug | zllvm | wall | 0.374 | 1 | 0 | 0 |
| startup debug | zllvm | instructions | 0.259 | 1 | 0 | 0 |
| startup debug | zllvm | peak memory | 0.286 | 1 | 0 | 0 |
| startup debug | control | wall | 1.007 | 0 | 1 | 0 |
| startup debug | control | instructions | 1.006 | 0 | 0 | 1 |
| startup debug | control | peak memory | 1.000 | 0 | 1 | 0 |
| startup release | zllvm | wall | 0.382 | 1 | 0 | 0 |
| startup release | zllvm | instructions | 0.280 | 1 | 0 | 0 |
| startup release | zllvm | peak memory | 0.328 | 1 | 0 | 0 |
| startup release | control | wall | 1.005 | 0 | 1 | 0 |
| startup release | control | instructions | 1.007 | 0 | 0 | 1 |
| startup release | control | peak memory | 1.000 | 0 | 1 | 0 |
| compile debug | zllvm | wall | 0.532 | 21 | 0 | 0 |
| compile debug | zllvm | instructions | 0.453 | 21 | 0 | 0 |
| compile debug | zllvm | peak memory | 0.568 | 21 | 0 | 0 |
| compile debug | control | wall | 1.002 | 1 | 19 | 1 |
| compile debug | control | instructions | 1.004 | 0 | 2 | 19 |
| compile debug | control | peak memory | 0.998 | 1 | 20 | 0 |
| compile release | zllvm | wall | 0.751 | 19 | 2 | 0 |
| compile release | zllvm | instructions | 0.706 | 21 | 0 | 0 |
| compile release | zllvm | peak memory | 0.752 | 18 | 1 | 2 |
| compile release | control | wall | 1.003 | 1 | 18 | 2 |
| compile release | control | instructions | 1.002 | 0 | 1 | 20 |
| compile release | control | peak memory | 1.000 | 0 | 21 | 0 |

## startup

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| empty/debug | base | 14.62 | 16.51 | 131.37 | 9.8 | | | |
| empty/debug | zllvm | 5.47 | 5.63 | 34.06 | 2.8 | -61.99% [-64.11, -61.18] faster | -74.07% [-74.15, -74.03] faster | -71.40% [-71.56, -71.08] faster |
| empty/debug | control | 14.72 | 15.18 | 132.11 | 9.8 | -0.88% [-2.49, 0.94] noise | 0.63% [0.50, 0.66] slower | 0.00% [0.00, 0.00] noise |
| empty/release | base | 14.94 | 15.36 | 134.64 | 9.8 | | | |
| empty/release | zllvm | 5.71 | 6.31 | 37.70 | 3.2 | -61.79% [-62.79, -61.40] faster | -72.00% [-72.09, -71.93] faster | -67.25% [-67.41, -66.93] faster |
| empty/release | control | 15.02 | 16.34 | 135.58 | 9.8 | 0.58% [-0.85, 2.37] noise | 0.59% [0.55, 0.78] slower | 0.00% [0.00, 0.00] noise |

## compile

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| int_arith/debug | base | 19.30 | 19.72 | 181.24 | 9.8 | | | |
| int_arith/debug | zllvm | 10.15 | 10.45 | 84.10 | 5.3 | -46.95% [-47.84, -46.54] faster | -53.60% [-53.67, -53.43] faster | -45.84% [-46.00, -45.37] faster |
| int_arith/debug | control | 19.41 | 20.21 | 181.67 | 9.8 | 1.66% [-2.42, 2.31] noise | 0.34% [0.16, 0.53] slower | 0.00% [0.00, 0.00] noise |
| int_arith/release | base | 48.52 | 52.33 | 546.22 | 9.8 | | | |
| int_arith/release | zllvm | 39.16 | 42.23 | 448.47 | 7.1 | -19.01% [-19.30, -18.72] faster | -17.90% [-17.93, -17.83] faster | -27.75% [-28.11, -26.68] faster |
| int_arith/release | control | 49.09 | 51.92 | 546.65 | 9.8 | -0.13% [-1.95, 1.17] noise | 0.11% [0.04, 0.18] slower | 0.00% [-0.16, 0.00] noise |
| fp_arith/debug | base | 19.26 | 20.37 | 174.64 | 9.8 | | | |
| fp_arith/debug | zllvm | 9.75 | 9.96 | 77.61 | 5.1 | -49.53% [-50.45, -48.66] faster | -55.56% [-55.60, -55.44] faster | -47.44% [-47.92, -47.28] faster |
| fp_arith/debug | control | 19.09 | 20.58 | 175.45 | 9.8 | -0.86% [-2.53, 2.48] noise | 0.53% [0.41, 0.62] slower | 0.00% [0.00, 0.00] noise |
| fp_arith/release | base | 39.40 | 43.09 | 396.18 | 9.8 | | | |
| fp_arith/release | zllvm | 30.27 | 31.37 | 299.03 | 6.9 | -23.41% [-27.63, -22.07] faster | -24.52% [-24.60, -24.44] faster | -29.55% [-30.03, -29.23] faster |
| fp_arith/release | control | 39.09 | 41.17 | 396.80 | 9.8 | -2.19% [-4.76, -0.79] faster | 0.12% [0.10, 0.21] slower | 0.00% [0.00, 0.00] noise |
| abi/debug | base | 41.36 | 44.16 | 382.00 | 9.8 | | | |
| abi/debug | zllvm | 22.79 | 23.98 | 188.01 | 5.8 | -44.89% [-45.84, -44.63] faster | -50.82% [-50.92, -50.73] faster | -40.25% [-40.83, -40.09] faster |
| abi/debug | control | 41.13 | 43.18 | 383.33 | 9.8 | 0.37% [-2.10, 1.21] noise | 0.38% [0.21, 0.44] slower | 0.00% [0.00, 0.00] noise |
| abi/release | base | 114.30 | 120.61 | 1241.17 | 9.8 | | | |
| abi/release | zllvm | 93.83 | 100.18 | 1045.63 | 8.3 | -16.64% [-17.13, -15.56] faster | -15.74% [-15.80, -15.67] faster | -15.65% [-15.81, -15.18] faster |
| abi/release | control | 117.58 | 120.81 | 1242.42 | 9.8 | -0.41% [-2.79, 4.66] noise | 0.07% [0.03, 0.23] slower | 0.00% [-0.16, 0.16] noise |
| control_flow/debug | base | 21.00 | 21.32 | 181.96 | 9.8 | | | |
| control_flow/debug | zllvm | 10.66 | 10.95 | 85.06 | 5.3 | -49.00% [-49.96, -47.68] faster | -53.26% [-53.33, -53.20] faster | -45.53% [-46.32, -45.21] faster |
| control_flow/debug | control | 20.11 | 21.31 | 182.87 | 9.8 | -1.28% [-3.88, -0.41] faster | 0.50% [0.33, 0.98] slower | 0.00% [0.00, 0.00] noise |
| control_flow/release | base | 53.00 | 55.63 | 480.97 | 9.8 | | | |
| control_flow/release | zllvm | 42.68 | 45.01 | 383.03 | 8.3 | -19.60% [-21.09, -17.62] faster | -20.37% [-20.40, -20.36] faster | -15.49% [-16.93, -15.18] faster |
| control_flow/release | control | 53.73 | 55.37 | 481.85 | 9.8 | -1.16% [-1.83, 2.84] noise | 0.17% [0.12, 0.28] slower | 0.00% [0.00, 0.00] noise |
| memory/debug | base | 22.79 | 23.81 | 213.27 | 9.8 | | | |
| memory/debug | zllvm | 13.37 | 13.67 | 116.39 | 6.5 | -41.89% [-43.28, -40.83] faster | -45.52% [-45.64, -45.39] faster | -34.02% [-34.50, -33.07] faster |
| memory/debug | control | 22.70 | 24.32 | 213.99 | 9.8 | 2.58% [-1.79, 4.65] noise | 0.30% [0.09, 0.41] slower | 0.00% [-0.16, 0.00] noise |
| memory/release | base | 115.01 | 121.60 | 1346.28 | 11.7 | | | |
| memory/release | zllvm | 103.28 | 112.86 | 1244.37 | 11.4 | -8.68% [-12.09, -7.23] faster | -7.57% [-8.08, -6.65] faster | -0.55% [-3.71, 3.29] noise |
| memory/release | control | 115.81 | 117.47 | 1342.88 | 11.9 | 0.01% [-2.73, 2.10] noise | -0.25% [-0.76, 0.33] noise | 1.19% [-0.00, 5.15] noise |
| link/debug | base | 34.18 | 36.25 | 294.37 | 9.8 | | | |
| link/debug | zllvm | 15.14 | 16.27 | 100.58 | 4.7 | -55.26% [-58.53, -53.02] faster | -65.83% [-65.93, -65.82] faster | -51.76% [-52.07, -51.60] faster |
| link/debug | control | 33.92 | 34.71 | 295.77 | 9.8 | -1.24% [-3.52, 0.40] noise | 0.46% [0.45, 0.67] slower | 0.00% [0.00, 0.00] noise |
| link/release | base | 45.48 | 48.10 | 382.37 | 9.8 | | | |
| link/release | zllvm | 26.87 | 27.26 | 188.78 | 6.2 | -40.91% [-42.92, -38.34] faster | -50.62% [-50.67, -50.53] faster | -37.06% [-37.54, -36.90] faster |
| link/release | control | 46.52 | 47.71 | 383.90 | 9.8 | 0.60% [-0.33, 2.75] noise | 0.41% [0.22, 0.52] slower | 0.00% [0.00, 0.00] noise |
| cxx/debug | base | 74.03 | 76.79 | 850.87 | 20.5 | | | |
| cxx/debug | zllvm | 65.17 | 68.58 | 752.52 | 20.3 | -11.62% [-14.82, -8.05] faster | -11.60% [-11.65, -11.45] faster | -1.23% [-2.69, -0.92] faster |
| cxx/debug | control | 75.21 | 77.91 | 851.77 | 20.5 | 0.21% [-0.27, 3.36] noise | 0.04% [0.01, 0.21] slower | -0.53% [-2.31, 1.08] noise |
| cxx/release | base | 222.78 | 234.11 | 2077.61 | 18.1 | | | |
| cxx/release | zllvm | 211.63 | 223.91 | 1970.70 | 18.6 | -5.09% [-6.94, 4.30] noise | -5.15% [-5.20, -4.99] faster | 2.60% [1.59, 3.49] slower |
| cxx/release | control | 213.59 | 227.91 | 2080.02 | 18.1 | -0.03% [-4.09, 0.46] noise | 0.12% [0.01, 0.18] slower | -0.09% [-2.77, 0.92] noise |
| threads/debug | base | 17.62 | 18.06 | 152.27 | 9.8 | | | |
| threads/debug | zllvm | 8.36 | 8.63 | 55.25 | 4.7 | -53.00% [-54.83, -51.16] faster | -63.72% [-63.75, -63.66] faster | -52.23% [-53.03, -50.96] faster |
| threads/debug | control | 17.73 | 18.22 | 153.02 | 9.8 | 1.80% [-3.92, 2.27] noise | 0.50% [0.31, 0.61] slower | 0.00% [0.00, 0.00] noise |
| threads/release | base | 27.76 | 29.18 | 232.56 | 9.8 | | | |
| threads/release | zllvm | 18.39 | 19.08 | 135.76 | 6.2 | -33.76% [-35.50, -32.92] faster | -41.63% [-41.68, -41.53] faster | -37.06% [-37.54, -36.42] faster |
| threads/release | control | 28.21 | 29.29 | 233.26 | 9.8 | 0.68% [-5.68, 4.60] noise | 0.26% [0.20, 0.41] slower | 0.00% [0.00, 0.00] noise |
| vec/debug | base | 21.56 | 24.13 | 194.72 | 9.8 | | | |
| vec/debug | zllvm | 11.98 | 13.38 | 98.03 | 5.7 | -44.29% [-46.75, -43.13] faster | -49.71% [-49.82, -49.63] faster | -41.69% [-42.01, -41.53] faster |
| vec/debug | control | 21.90 | 25.21 | 195.66 | 9.8 | 1.64% [-1.56, 3.96] noise | 0.42% [0.33, 0.55] slower | 0.00% [0.00, 0.00] noise |
| vec/release | base | 77.54 | 83.68 | 859.92 | 10.4 | | | |
| vec/release | zllvm | 68.05 | 71.69 | 762.08 | 10.0 | -11.48% [-14.83, -11.09] faster | -11.38% [-11.40, -11.36] faster | -1.99% [-3.29, -1.20] faster |
| vec/release | control | 75.49 | 81.13 | 861.33 | 10.3 | -0.56% [-2.98, 0.36] noise | 0.16% [0.11, 0.19] slower | -0.45% [-3.07, 2.47] noise |
| errors/debug | base | 18.75 | 19.97 | 155.54 | 9.8 | | | |
| errors/debug | zllvm | 8.45 | 9.41 | 58.58 | 4.8 | -54.66% [-56.01, -52.90] faster | -62.36% [-62.47, -62.21] faster | -51.44% [-51.76, -50.80] faster |
| errors/debug | control | 18.57 | 19.15 | 156.40 | 9.8 | -2.54% [-5.70, 2.20] noise | 0.59% [0.36, 0.63] slower | 0.00% [0.00, 0.00] noise |
| errors/release | base | 28.49 | 29.49 | 226.96 | 9.8 | | | |
| errors/release | zllvm | 19.55 | 20.88 | 130.11 | 6.2 | -32.88% [-34.63, -31.10] faster | -42.69% [-42.72, -42.57] faster | -36.90% [-37.70, -35.94] faster |
| errors/release | control | 28.97 | 29.92 | 227.89 | 9.8 | -0.25% [-1.88, 2.20] noise | 0.38% [0.33, 0.64] slower | 0.00% [0.00, 0.00] noise |
| nbody/debug | base | 18.16 | 18.79 | 157.47 | 9.8 | | | |
| nbody/debug | zllvm | 8.51 | 9.07 | 60.38 | 4.9 | -52.51% [-53.37, -49.91] faster | -61.62% [-61.69, -61.57] faster | -50.32% [-50.96, -49.84] faster |
| nbody/debug | control | 18.43 | 19.24 | 158.36 | 9.8 | -0.40% [-1.15, 3.28] noise | 0.64% [0.36, 0.84] slower | 0.00% [0.00, 0.00] noise |
| nbody/release | base | 36.96 | 39.74 | 370.49 | 9.8 | | | |
| nbody/release | zllvm | 27.60 | 28.99 | 273.48 | 6.9 | -25.02% [-26.96, -23.07] faster | -26.19% [-26.24, -26.13] faster | -29.39% [-29.55, -28.75] faster |
| nbody/release | control | 37.62 | 39.87 | 371.46 | 9.8 | -0.48% [-1.94, 1.79] noise | 0.22% [0.14, 0.33] slower | 0.00% [0.00, 0.00] noise |
| perm/debug | base | 16.85 | 17.45 | 145.53 | 9.8 | | | |
| perm/debug | zllvm | 7.62 | 8.21 | 48.65 | 4.6 | -55.74% [-56.61, -53.60] faster | -66.54% [-66.61, -66.54] faster | -52.71% [-53.19, -52.39] faster |
| perm/debug | control | 16.92 | 17.57 | 146.12 | 9.8 | -0.50% [-2.34, 1.66] noise | 0.40% [0.32, 0.50] slower | 0.00% [0.00, 0.00] noise |
| perm/release | base | 28.87 | 29.97 | 242.24 | 9.8 | | | |
| perm/release | zllvm | 20.05 | 20.54 | 145.28 | 6.2 | -31.61% [-32.60, -29.14] faster | -40.05% [-40.08, -40.03] faster | -36.74% [-36.90, -36.20] faster |
| perm/release | control | 28.96 | 31.49 | 242.77 | 9.8 | 0.30% [-1.31, 3.79] noise | 0.22% [0.12, 0.31] slower | 0.00% [0.00, 0.00] noise |
| mandel/debug | base | 17.33 | 19.06 | 145.75 | 9.8 | | | |
| mandel/debug | zllvm | 7.66 | 9.90 | 48.75 | 4.5 | -55.78% [-57.71, -54.23] faster | -66.54% [-66.57, -66.39] faster | -53.75% [-54.31, -53.35] faster |
| mandel/debug | control | 16.79 | 18.96 | 146.49 | 9.8 | 2.61% [-4.91, 7.22] noise | 0.51% [0.27, 0.64] slower | 0.00% [0.00, 0.00] noise |
| mandel/release | base | 22.38 | 23.42 | 178.37 | 9.8 | | | |
| mandel/release | zllvm | 12.73 | 15.71 | 81.82 | 5.5 | -42.10% [-45.76, -38.30] faster | -54.10% [-54.24, -54.06] faster | -43.93% [-44.25, -42.81] faster |
| mandel/release | control | 21.97 | 24.47 | 179.22 | 9.8 | -1.16% [-3.70, 0.46] noise | 0.48% [0.28, 0.57] slower | 0.00% [0.00, 0.00] noise |
| sha256/debug | base | 18.50 | 20.14 | 161.10 | 9.8 | | | |
| sha256/debug | zllvm | 9.02 | 9.84 | 64.18 | 5.0 | -52.83% [-53.29, -50.23] faster | -60.16% [-60.25, -60.15] faster | -48.88% [-49.68, -48.56] faster |
| sha256/debug | control | 18.63 | 20.90 | 161.74 | 9.8 | -1.70% [-3.54, 4.88] noise | 0.46% [0.35, 0.63] slower | 0.00% [0.00, 0.00] noise |
| sha256/release | base | 46.85 | 47.80 | 444.36 | 9.8 | | | |
| sha256/release | zllvm | 36.31 | 36.94 | 346.93 | 7.6 | -22.79% [-23.86, -20.21] faster | -21.92% [-21.98, -21.89] faster | -22.68% [-23.60, -20.93] faster |
| sha256/release | control | 46.45 | 48.96 | 445.60 | 9.8 | 1.09% [-1.05, 2.41] noise | 0.29% [0.15, 0.31] slower | 0.00% [0.00, 0.16] noise |
| lz/debug | base | 18.28 | 19.14 | 159.38 | 9.8 | | | |
| lz/debug | zllvm | 8.67 | 9.49 | 62.48 | 5.0 | -54.01% [-54.27, -48.55] faster | -60.78% [-60.89, -60.77] faster | -48.72% [-49.52, -48.56] faster |
| lz/debug | control | 18.29 | 18.98 | 160.05 | 9.8 | -0.21% [-1.49, 2.29] noise | 0.43% [-0.01, 0.54] noise | 0.00% [-0.16, 0.00] noise |
| lz/release | base | 33.88 | 35.34 | 276.85 | 9.8 | | | |
| lz/release | zllvm | 24.65 | 26.69 | 179.62 | 6.8 | -27.89% [-29.58, -27.12] faster | -35.15% [-35.25, -35.00] faster | -30.67% [-31.26, -30.19] faster |
| lz/release | control | 33.79 | 37.19 | 277.42 | 9.8 | -0.29% [-0.78, 0.62] noise | 0.23% [0.12, 0.40] slower | 0.00% [-0.16, 0.00] noise |
| interp/debug | base | 17.81 | 19.10 | 151.48 | 9.8 | | | |
| interp/debug | zllvm | 8.24 | 8.57 | 54.66 | 4.9 | -53.72% [-54.91, -53.27] faster | -63.88% [-63.96, -63.86] faster | -50.32% [-50.96, -50.16] faster |
| interp/debug | control | 17.99 | 18.56 | 152.25 | 9.8 | 1.04% [-4.29, 2.52] noise | 0.53% [0.34, 0.77] slower | 0.00% [0.00, 0.00] noise |
| interp/release | base | 23.20 | 24.19 | 191.54 | 9.8 | | | |
| interp/release | zllvm | 13.87 | 14.68 | 94.84 | 6.0 | -40.23% [-43.09, -38.14] faster | -50.54% [-50.54, -50.37] faster | -38.91% [-39.30, -38.50] faster |
| interp/release | control | 23.83 | 25.79 | 192.23 | 9.8 | 3.51% [-2.04, 6.29] noise | 0.41% [0.24, 0.53] slower | 0.00% [0.00, 0.00] noise |
| matmul/debug | base | 17.72 | 18.83 | 151.67 | 9.8 | | | |
| matmul/debug | zllvm | 8.36 | 8.52 | 54.59 | 4.9 | -53.39% [-55.36, -52.25] faster | -63.99% [-64.06, -63.88] faster | -50.32% [-51.12, -50.32] faster |
| matmul/debug | control | 17.99 | 18.57 | 152.26 | 9.8 | -0.48% [-3.82, 3.99] noise | 0.43% [0.25, 0.58] slower | 0.00% [0.00, 0.00] noise |
| matmul/release | base | 29.59 | 32.33 | 254.62 | 9.8 | | | |
| matmul/release | zllvm | 20.35 | 21.69 | 157.55 | 6.5 | -33.10% [-33.20, -30.30] faster | -38.10% [-38.20, -38.07] faster | -34.02% [-34.18, -33.86] faster |
| matmul/release | control | 29.98 | 32.98 | 255.24 | 9.8 | 1.54% [-2.44, 3.43] noise | 0.26% [0.16, 0.31] slower | 0.00% [0.00, 0.00] noise |
| sort/debug | base | 18.98 | 20.30 | 165.32 | 9.8 | | | |
| sort/debug | zllvm | 9.33 | 9.54 | 68.37 | 5.0 | -50.73% [-54.36, -50.21] faster | -58.64% [-58.73, -58.57] faster | -49.12% [-49.36, -49.04] faster |
| sort/debug | control | 19.58 | 21.38 | 166.38 | 9.8 | 1.97% [0.86, 3.32] slower | 0.68% [0.58, 0.76] slower | 0.00% [0.00, 0.16] noise |
| sort/release | base | 42.54 | 44.79 | 366.84 | 9.8 | | | |
| sort/release | zllvm | 33.17 | 36.21 | 269.50 | 7.1 | -21.51% [-22.01, -18.80] faster | -26.54% [-26.60, -26.51] faster | -27.32% [-27.63, -26.68] faster |
| sort/release | control | 43.21 | 46.46 | 367.76 | 9.8 | 2.22% [1.50, 3.71] slower | 0.26% [0.21, 0.28] slower | 0.00% [0.00, 0.00] noise |
| hashmap/debug | base | 18.51 | 21.60 | 160.63 | 9.8 | | | |
| hashmap/debug | zllvm | 9.04 | 11.37 | 63.82 | 5.0 | -50.09% [-51.32, -48.40] faster | -60.31% [-60.36, -60.16] faster | -48.72% [-49.52, -48.40] faster |
| hashmap/debug | control | 18.25 | 19.41 | 161.46 | 9.8 | -0.27% [-3.15, 2.56] noise | 0.42% [0.40, 0.65] slower | 0.00% [0.00, 0.00] noise |
| hashmap/release | base | 38.13 | 39.97 | 312.55 | 9.8 | | | |
| hashmap/release | zllvm | 28.51 | 31.00 | 215.28 | 7.1 | -24.27% [-25.54, -22.12] faster | -31.17% [-31.19, -31.10] faster | -27.79% [-28.11, -27.32] faster |
| hashmap/release | control | 38.25 | 39.46 | 313.22 | 9.8 | -0.01% [-2.58, 1.99] noise | 0.20% [0.12, 0.32] slower | 0.00% [0.00, 0.00] noise |
| containers/debug | base | 75.94 | 82.35 | 876.32 | 20.9 | | | |
| containers/debug | zllvm | 66.34 | 73.30 | 778.31 | 20.2 | -12.46% [-14.76, -10.53] faster | -11.17% [-11.41, -11.12] faster | -3.29% [-3.59, -1.67] faster |
| containers/debug | control | 79.18 | 82.77 | 876.97 | 20.4 | 0.87% [-0.66, 3.26] noise | 0.08% [-0.01, 0.20] noise | -2.24% [-3.98, -0.38] faster |
| containers/release | base | 222.67 | 224.56 | 1990.61 | 18.2 | | | |
| containers/release | zllvm | 206.02 | 218.60 | 1883.78 | 18.8 | -4.32% [-10.99, 0.04] noise | -5.37% [-5.39, -5.34] faster | 2.07% [1.09, 4.01] slower |
| containers/release | control | 213.29 | 227.98 | 1992.46 | 18.3 | -2.21% [-4.47, 3.21] noise | 0.10% [0.02, 0.15] slower | -1.30% [-2.25, 0.77] noise |
| blake3/debug | base | 381.36 | 395.94 | 4651.71 | 24.8 | | | |
| blake3/debug | zllvm | 331.77 | 345.42 | 4165.61 | 24.4 | -12.74% [-13.13, -11.81] faster | -10.46% [-10.46, -10.42] faster | -1.64% [-2.33, -0.37] faster |
| blake3/debug | control | 378.83 | 391.50 | 4652.07 | 24.5 | -0.66% [-1.85, 0.42] noise | 0.02% [0.01, 0.03] slower | -0.64% [-1.11, 0.12] noise |
| blake3/release | base | 264.79 | 272.18 | 2899.39 | 10.2 | | | |
| blake3/release | zllvm | 214.48 | 221.78 | 2411.03 | 9.9 | -18.77% [-21.20, -17.85] faster | -16.84% [-16.89, -16.80] faster | -3.51% [-5.19, -1.07] faster |
| blake3/release | control | 270.16 | 276.53 | 2904.40 | 10.1 | 2.22% [0.01, 2.60] slower | 0.18% [0.13, 0.21] slower | -1.07% [-3.99, 0.16] noise |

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
| sort/debug | all | 11696 | 3316 | 35024 | 3316 |
| sort/release | all | 3448 | 2016 | 33768 | 2016 |
| hashmap/debug | all | 10952 | 2756 | 35096 | 2756 |
| hashmap/release | all | 3944 | 1804 | 33944 | 1804 |
| containers/debug | all | 675728 | 62768 | 275240 | 62768 |
| containers/release | all | 26656 | 14880 | 57464 | 14880 |
| blake3/debug | all | 405672 | 159824 | 203528 | 159824 |
| blake3/release | all | 27064 | 19316 | 51512 | 19316 |

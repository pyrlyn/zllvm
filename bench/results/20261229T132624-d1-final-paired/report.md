# Benchmark run 20261229T132624

`tools/bench.zig`, 9 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: startup,compile.
Commit `7f991d0c4d6274dd3b85626976ded03b9a93d18a`; hashes, host and samples are in `raw.json`. Load 10.3 at the start, 10.3 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `base`

Geometric mean over the cases of (median of the side / median of `base`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| startup debug | zllvm | wall | 0.353 | 1 | 0 | 0 |
| startup debug | zllvm | instructions | 0.258 | 1 | 0 | 0 |
| startup debug | zllvm | peak memory | 0.291 | 1 | 0 | 0 |
| startup debug | control | wall | 0.970 | 0 | 1 | 0 |
| startup debug | control | instructions | 1.005 | 0 | 0 | 1 |
| startup debug | control | peak memory | 1.000 | 0 | 1 | 0 |
| startup release | zllvm | wall | 0.385 | 1 | 0 | 0 |
| startup release | zllvm | instructions | 0.279 | 1 | 0 | 0 |
| startup release | zllvm | peak memory | 0.335 | 1 | 0 | 0 |
| startup release | control | wall | 1.003 | 0 | 1 | 0 |
| startup release | control | instructions | 1.006 | 0 | 0 | 1 |
| startup release | control | peak memory | 1.000 | 0 | 1 | 0 |
| compile debug | zllvm | wall | 0.532 | 21 | 0 | 0 |
| compile debug | zllvm | instructions | 0.451 | 21 | 0 | 0 |
| compile debug | zllvm | peak memory | 0.548 | 20 | 1 | 0 |
| compile debug | control | wall | 1.003 | 0 | 19 | 2 |
| compile debug | control | instructions | 1.004 | 0 | 0 | 21 |
| compile debug | control | peak memory | 1.000 | 0 | 21 | 0 |
| compile release | zllvm | wall | 0.755 | 20 | 1 | 0 |
| compile release | zllvm | instructions | 0.704 | 21 | 0 | 0 |
| compile release | zllvm | peak memory | 0.719 | 18 | 3 | 0 |
| compile release | control | wall | 1.009 | 0 | 18 | 3 |
| compile release | control | instructions | 1.002 | 0 | 3 | 18 |
| compile release | control | peak memory | 1.003 | 0 | 21 | 0 |

## startup

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| empty/debug | base | 14.91 | 16.11 | 131.52 | 9.8 | | | |
| empty/debug | zllvm | 5.27 | 6.29 | 33.99 | 2.8 | -62.96% [-65.95, -61.89] faster | -74.09% [-74.26, -73.92] faster | -70.92% [-71.24, -70.76] faster |
| empty/debug | control | 14.46 | 16.95 | 132.15 | 9.8 | -1.77% [-4.18, 1.37] noise | 0.51% [0.29, 0.75] slower | 0.00% [0.00, 0.00] noise |
| empty/release | base | 14.88 | 17.42 | 134.62 | 9.8 | | | |
| empty/release | zllvm | 5.73 | 6.33 | 37.59 | 3.3 | -61.51% [-64.25, -57.91] faster | -72.09% [-72.20, -71.93] faster | -66.45% [-66.77, -65.81] faster |
| empty/release | control | 14.92 | 16.22 | 135.46 | 9.8 | -1.07% [-2.34, 4.09] noise | 0.64% [0.49, 1.02] slower | 0.00% [0.00, 0.00] noise |

## compile

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| int_arith/debug | base | 19.43 | 21.81 | 181.14 | 9.8 | | | |
| int_arith/debug | zllvm | 10.20 | 11.67 | 83.79 | 5.1 | -47.73% [-49.17, -46.79] faster | -53.77% [-53.87, -53.70] faster | -47.44% [-48.08, -46.96] faster |
| int_arith/debug | control | 19.52 | 22.00 | 181.68 | 9.8 | 0.66% [-3.29, 5.28] noise | 0.31% [0.09, 0.39] slower | 0.00% [0.00, 0.00] noise |
| int_arith/release | base | 49.32 | 53.00 | 546.30 | 9.8 | | | |
| int_arith/release | zllvm | 40.40 | 41.92 | 446.85 | 6.8 | -17.66% [-23.37, -15.34] faster | -18.17% [-18.26, -18.04] faster | -30.83% [-31.31, -30.35] faster |
| int_arith/release | control | 50.82 | 59.59 | 546.94 | 9.8 | 5.12% [0.01, 6.29] slower | 0.22% [0.02, 0.27] slower | 0.00% [-0.16, 0.00] noise |
| fp_arith/debug | base | 19.90 | 31.22 | 174.82 | 9.8 | | | |
| fp_arith/debug | zllvm | 9.88 | 10.65 | 77.38 | 5.0 | -49.92% [-52.98, -45.98] faster | -55.71% [-55.77, -55.62] faster | -49.20% [-49.84, -48.88] faster |
| fp_arith/debug | control | 19.41 | 23.95 | 175.41 | 9.8 | -0.12% [-4.70, 3.72] noise | 0.30% [0.14, 0.54] slower | 0.00% [0.00, 0.00] noise |
| fp_arith/release | base | 39.66 | 43.34 | 396.34 | 9.8 | | | |
| fp_arith/release | zllvm | 31.55 | 33.94 | 298.56 | 6.5 | -23.29% [-24.00, -19.55] faster | -24.61% [-24.77, -24.49] faster | -33.23% [-35.30, -32.59] faster |
| fp_arith/release | control | 41.76 | 43.43 | 397.36 | 9.8 | 2.27% [0.01, 4.10] slower | 0.26% [0.19, 0.48] slower | 0.00% [0.00, 0.16] noise |
| abi/debug | base | 42.41 | 46.15 | 382.06 | 9.8 | | | |
| abi/debug | zllvm | 22.90 | 24.15 | 187.32 | 5.6 | -46.47% [-48.63, -44.54] faster | -51.01% [-51.08, -50.71] faster | -42.33% [-43.13, -40.73] faster |
| abi/debug | control | 41.97 | 44.45 | 383.62 | 9.8 | -0.64% [-4.18, 0.60] noise | 0.33% [0.13, 0.50] slower | 0.00% [0.00, 0.00] noise |
| abi/release | base | 112.51 | 129.78 | 1240.96 | 9.8 | | | |
| abi/release | zllvm | 93.24 | 99.76 | 1044.55 | 7.9 | -17.66% [-20.70, -16.85] faster | -15.87% [-15.90, -15.71] faster | -19.17% [-20.89, -16.13] faster |
| abi/release | control | 116.31 | 120.86 | 1242.56 | 9.8 | 1.20% [-3.47, 5.79] noise | 0.17% [0.05, 0.20] slower | 0.00% [-0.16, 0.00] noise |
| control_flow/debug | base | 19.64 | 22.11 | 181.99 | 9.8 | | | |
| control_flow/debug | zllvm | 10.36 | 11.95 | 84.67 | 5.2 | -46.40% [-48.68, -45.81] faster | -53.47% [-53.58, -53.44] faster | -47.12% [-48.40, -45.69] faster |
| control_flow/debug | control | 20.25 | 28.28 | 182.91 | 9.8 | 1.91% [0.01, 6.42] slower | 0.54% [0.22, 0.61] slower | 0.00% [0.00, 0.16] noise |
| control_flow/release | base | 51.13 | 55.48 | 480.92 | 9.8 | | | |
| control_flow/release | zllvm | 41.75 | 48.18 | 382.05 | 7.9 | -17.11% [-19.75, -16.50] faster | -20.51% [-20.62, -20.50] faster | -19.33% [-20.29, -17.89] faster |
| control_flow/release | control | 52.13 | 54.67 | 482.42 | 9.8 | -0.12% [-2.57, 6.59] noise | 0.26% [0.07, 0.38] slower | 0.00% [0.00, 0.16] noise |
| memory/debug | base | 22.76 | 25.93 | 213.23 | 9.8 | | | |
| memory/debug | zllvm | 13.32 | 22.86 | 116.02 | 6.4 | -40.55% [-43.27, -38.58] faster | -45.63% [-45.78, -45.51] faster | -34.66% [-35.62, -32.43] faster |
| memory/debug | control | 22.78 | 25.47 | 213.93 | 9.8 | 0.42% [-5.98, 6.54] noise | 0.27% [0.02, 0.41] slower | 0.00% [0.00, 0.00] noise |
| memory/release | base | 112.54 | 117.16 | 1344.11 | 11.4 | | | |
| memory/release | zllvm | 102.27 | 110.65 | 1244.88 | 11.0 | -9.12% [-10.39, -4.06] faster | -7.39% [-7.74, -6.85] faster | -3.69% [-6.86, 0.14] noise |
| memory/release | control | 112.61 | 123.90 | 1340.70 | 11.9 | 0.31% [-1.29, 5.94] noise | -0.36% [-1.02, 0.25] noise | 0.66% [-2.46, 5.09] noise |
| link/debug | base | 34.09 | 37.33 | 294.27 | 9.8 | | | |
| link/debug | zllvm | 14.93 | 16.73 | 100.04 | 4.5 | -56.20% [-56.80, -54.17] faster | -66.01% [-66.11, -65.88] faster | -54.31% [-54.95, -53.35] faster |
| link/debug | control | 33.59 | 35.96 | 296.12 | 9.8 | -0.91% [-3.26, 2.38] noise | 0.56% [0.41, 0.81] slower | 0.00% [0.00, 0.16] noise |
| link/release | base | 46.52 | 50.55 | 382.21 | 9.8 | | | |
| link/release | zllvm | 26.87 | 28.79 | 187.87 | 5.8 | -42.48% [-44.14, -40.13] faster | -50.80% [-50.89, -50.75] faster | -40.73% [-41.05, -39.77] faster |
| link/release | control | 46.81 | 50.85 | 384.05 | 9.8 | 0.60% [-4.51, 1.80] noise | 0.47% [0.38, 0.53] slower | 0.00% [0.00, 0.00] noise |
| cxx/debug | base | 78.66 | 83.25 | 850.38 | 20.5 | | | |
| cxx/debug | zllvm | 69.32 | 76.14 | 750.76 | 19.7 | -12.03% [-17.64, -5.29] faster | -11.78% [-11.83, -11.58] faster | -4.03% [-5.79, 0.38] noise |
| cxx/debug | control | 79.94 | 82.11 | 851.32 | 20.6 | 1.21% [-5.00, 5.95] noise | 0.09% [0.02, 0.25] slower | -0.46% [-1.14, 1.62] noise |
| cxx/release | base | 212.52 | 227.98 | 2078.19 | 18.1 | | | |
| cxx/release | zllvm | 212.09 | 218.41 | 1968.69 | 18.0 | -1.19% [-7.15, 1.78] noise | -5.27% [-5.32, -5.22] faster | -0.35% [-3.10, 0.78] noise |
| cxx/release | control | 212.12 | 231.85 | 2079.25 | 18.2 | -0.24% [-1.71, 3.85] noise | 0.05% [-0.02, 0.09] noise | -0.26% [-2.77, 1.56] noise |
| threads/debug | base | 17.18 | 18.30 | 152.32 | 9.8 | | | |
| threads/debug | zllvm | 8.20 | 8.47 | 55.01 | 4.5 | -52.70% [-54.73, -49.09] faster | -63.92% [-63.98, -63.66] faster | -53.67% [-54.95, -53.19] faster |
| threads/debug | control | 17.49 | 18.55 | 153.11 | 9.8 | 3.05% [0.47, 3.66] slower | 0.48% [0.16, 0.63] slower | 0.00% [0.00, 0.00] noise |
| threads/release | base | 26.90 | 29.71 | 232.60 | 9.8 | | | |
| threads/release | zllvm | 17.84 | 18.84 | 135.26 | 5.7 | -33.37% [-35.48, -31.63] faster | -41.84% [-41.93, -41.80] faster | -41.37% [-42.01, -40.25] faster |
| threads/release | control | 27.08 | 28.84 | 233.29 | 9.8 | -0.40% [-2.32, 4.26] noise | 0.31% [0.13, 0.33] slower | 0.00% [0.00, 0.00] noise |
| vec/debug | base | 20.52 | 21.63 | 194.71 | 9.8 | | | |
| vec/debug | zllvm | 11.62 | 12.93 | 97.39 | 5.6 | -43.46% [-44.96, -42.34] faster | -49.94% [-50.07, -49.84] faster | -42.65% [-43.61, -41.53] faster |
| vec/debug | control | 21.01 | 21.52 | 195.54 | 9.8 | 2.63% [-3.05, 3.88] noise | 0.45% [0.27, 0.51] slower | 0.00% [0.00, 0.00] noise |
| vec/release | base | 73.65 | 78.19 | 860.06 | 10.0 | | | |
| vec/release | zllvm | 66.00 | 67.47 | 761.54 | 9.5 | -12.78% [-13.65, -9.27] faster | -11.45% [-11.53, -11.40] faster | -5.16% [-8.11, -4.06] faster |
| vec/release | control | 73.85 | 77.89 | 860.84 | 9.9 | 0.53% [-1.29, 1.20] noise | 0.11% [0.04, 0.13] slower | -1.25% [-1.72, 2.35] noise |
| errors/debug | base | 17.63 | 18.98 | 155.40 | 9.8 | | | |
| errors/debug | zllvm | 8.45 | 9.22 | 58.15 | 4.6 | -51.97% [-53.26, -50.92] faster | -62.57% [-62.60, -62.47] faster | -53.35% [-54.47, -52.23] faster |
| errors/debug | control | 17.82 | 19.26 | 156.37 | 9.8 | 0.33% [-1.87, 4.40] noise | 0.64% [0.47, 1.01] slower | 0.00% [0.00, 0.16] noise |
| errors/release | base | 27.17 | 27.89 | 226.95 | 9.8 | | | |
| errors/release | zllvm | 17.11 | 17.96 | 129.57 | 5.8 | -35.75% [-37.04, -35.30] faster | -42.95% [-43.11, -42.73] faster | -40.73% [-42.58, -40.41] faster |
| errors/release | control | 26.86 | 28.13 | 227.66 | 9.8 | -0.02% [-2.24, 3.15] noise | 0.31% [0.26, 0.56] slower | 0.00% [0.00, 0.00] noise |
| nbody/debug | base | 17.59 | 20.23 | 157.49 | 9.8 | | | |
| nbody/debug | zllvm | 8.35 | 8.80 | 60.15 | 4.7 | -52.16% [-56.55, -50.46] faster | -61.82% [-61.90, -61.77] faster | -52.39% [-53.59, -52.23] faster |
| nbody/debug | control | 17.34 | 18.43 | 158.16 | 9.8 | -2.34% [-3.36, 2.21] noise | 0.48% [0.32, 0.57] slower | 0.00% [0.00, 0.00] noise |
| nbody/release | base | 37.01 | 38.41 | 370.52 | 9.8 | | | |
| nbody/release | zllvm | 28.45 | 29.85 | 273.21 | 6.6 | -24.26% [-26.05, -21.35] faster | -26.33% [-26.36, -26.21] faster | -32.27% [-33.23, -31.90] faster |
| nbody/release | control | 37.06 | 39.11 | 371.40 | 9.8 | -0.28% [-1.88, 5.20] noise | 0.19% [0.10, 0.39] slower | 0.00% [0.00, 0.00] noise |
| perm/debug | base | 16.72 | 17.65 | 145.50 | 9.8 | | | |
| perm/debug | zllvm | 7.06 | 7.45 | 48.28 | 4.4 | -57.79% [-59.93, -56.07] faster | -66.80% [-66.99, -66.61] faster | -54.63% [-55.75, -54.15] faster |
| perm/debug | control | 16.54 | 17.03 | 146.17 | 9.8 | -2.01% [-6.61, 2.15] noise | 0.52% [0.41, 0.69] slower | 0.00% [0.00, 0.00] noise |
| perm/release | base | 29.44 | 31.18 | 242.15 | 9.8 | | | |
| perm/release | zllvm | 20.03 | 20.57 | 144.78 | 6.0 | -31.44% [-33.76, -29.33] faster | -40.23% [-40.33, -40.09] faster | -38.18% [-38.98, -38.12] faster |
| perm/release | control | 29.75 | 30.92 | 242.92 | 9.8 | 1.32% [-2.04, 5.47] noise | 0.35% [0.11, 0.65] slower | 0.00% [0.00, 0.16] noise |
| mandel/debug | base | 16.28 | 17.09 | 145.66 | 9.8 | | | |
| mandel/debug | zllvm | 7.24 | 7.46 | 48.50 | 4.3 | -55.11% [-57.98, -54.69] faster | -66.77% [-66.82, -66.69] faster | -56.30% [-56.87, -55.75] faster |
| mandel/debug | control | 16.68 | 17.17 | 146.43 | 9.8 | 2.93% [-1.60, 3.90] noise | 0.36% [0.27, 0.83] slower | 0.00% [0.00, 0.00] noise |
| mandel/release | base | 21.70 | 22.34 | 178.40 | 9.8 | | | |
| mandel/release | zllvm | 12.18 | 12.39 | 81.32 | 5.2 | -43.43% [-44.95, -42.42] faster | -54.46% [-54.63, -54.37] faster | -47.12% [-48.56, -46.64] faster |
| mandel/release | control | 21.89 | 22.38 | 179.05 | 9.8 | 0.23% [-2.73, 2.90] noise | 0.30% [0.18, 0.60] slower | 0.00% [-0.16, 0.00] noise |
| sha256/debug | base | 17.96 | 18.33 | 161.18 | 9.8 | | | |
| sha256/debug | zllvm | 8.51 | 8.83 | 63.93 | 4.9 | -51.68% [-54.57, -50.44] faster | -60.32% [-60.50, -60.23] faster | -50.24% [-51.60, -50.08] faster |
| sha256/debug | control | 18.36 | 18.91 | 161.75 | 9.8 | 1.41% [-0.35, 4.81] noise | 0.45% [0.14, 0.75] slower | 0.00% [-0.16, 0.00] noise |
| sha256/release | base | 44.06 | 44.62 | 444.18 | 9.8 | | | |
| sha256/release | zllvm | 35.38 | 38.19 | 346.26 | 7.2 | -18.66% [-22.91, -15.19] faster | -22.07% [-22.08, -21.91] faster | -26.36% [-27.16, -25.40] faster |
| sha256/release | control | 44.85 | 48.28 | 445.26 | 9.8 | 3.01% [1.18, 6.48] slower | 0.24% [0.08, 0.30] slower | 0.00% [0.00, 0.00] noise |
| lz/debug | base | 17.48 | 18.21 | 159.41 | 9.8 | | | |
| lz/debug | zllvm | 8.54 | 9.22 | 62.06 | 4.8 | -50.15% [-51.16, -48.13] faster | -61.05% [-61.15, -60.88] faster | -50.80% [-52.71, -49.84] faster |
| lz/debug | control | 18.00 | 20.48 | 160.14 | 9.8 | 1.63% [-1.76, 7.09] noise | 0.52% [0.40, 0.74] slower | 0.00% [0.00, 0.16] noise |
| lz/release | base | 33.23 | 34.45 | 276.75 | 9.8 | | | |
| lz/release | zllvm | 23.75 | 25.11 | 179.11 | 6.5 | -26.64% [-29.90, -24.28] faster | -35.35% [-35.40, -35.22] faster | -33.70% [-34.66, -31.63] faster |
| lz/release | control | 32.48 | 33.91 | 277.41 | 9.8 | 0.22% [-3.68, 3.40] noise | 0.22% [0.13, 0.29] slower | 0.00% [0.00, 0.00] noise |
| interp/debug | base | 17.17 | 18.81 | 151.44 | 9.8 | | | |
| interp/debug | zllvm | 7.77 | 8.49 | 54.19 | 4.6 | -54.97% [-55.76, -54.43] faster | -64.27% [-64.30, -64.00] faster | -52.71% [-53.03, -52.55] faster |
| interp/debug | control | 17.17 | 18.00 | 152.05 | 9.8 | -2.05% [-3.77, 1.10] noise | 0.40% [0.25, 0.52] slower | 0.00% [0.00, 0.00] noise |
| interp/release | base | 22.62 | 23.64 | 191.46 | 9.8 | | | |
| interp/release | zllvm | 13.50 | 15.11 | 94.27 | 5.6 | -38.70% [-42.56, -35.39] faster | -50.84% [-50.98, -50.59] faster | -42.33% [-44.09, -41.53] faster |
| interp/release | control | 22.69 | 23.50 | 192.25 | 9.8 | -0.28% [-1.80, 3.97] noise | 0.41% [0.07, 0.74] slower | 0.00% [-0.16, 0.00] noise |
| matmul/debug | base | 17.03 | 17.43 | 151.60 | 9.8 | | | |
| matmul/debug | zllvm | 7.92 | 8.25 | 54.35 | 4.5 | -53.95% [-55.14, -51.68] faster | -64.16% [-64.35, -64.07] faster | -54.15% [-54.79, -52.71] faster |
| matmul/debug | control | 16.69 | 18.93 | 152.46 | 9.8 | 0.05% [-3.27, 1.80] noise | 0.64% [0.32, 0.79] slower | 0.00% [0.00, 0.16] noise |
| matmul/release | base | 28.72 | 32.63 | 254.51 | 9.8 | | | |
| matmul/release | zllvm | 19.34 | 20.67 | 157.13 | 6.2 | -32.43% [-34.92, -29.63] faster | -38.25% [-38.37, -38.20] faster | -36.74% [-37.54, -35.78] faster |
| matmul/release | control | 28.46 | 30.76 | 255.29 | 9.8 | -1.20% [-2.52, 0.91] noise | 0.28% [0.22, 0.33] slower | 0.00% [0.00, 0.16] noise |
| sort/debug | base | 18.14 | 20.58 | 165.42 | 9.8 | | | |
| sort/debug | zllvm | 9.06 | 10.86 | 68.00 | 4.8 | -49.70% [-51.70, -48.83] faster | -58.86% [-59.03, -58.72] faster | -50.96% [-51.60, -49.68] faster |
| sort/debug | control | 18.24 | 20.66 | 166.14 | 9.8 | 0.48% [-3.96, 5.82] noise | 0.44% [0.06, 0.58] slower | 0.00% [0.00, 0.00] noise |
| sort/release | base | 41.67 | 45.28 | 366.86 | 9.8 | | | |
| sort/release | zllvm | 32.68 | 35.08 | 268.72 | 6.8 | -22.08% [-23.13, -18.49] faster | -26.75% [-26.87, -26.72] faster | -30.67% [-32.43, -29.39] faster |
| sort/release | control | 41.94 | 44.96 | 367.53 | 9.8 | 1.02% [-2.12, 2.08] noise | 0.17% [0.09, 0.19] slower | 0.00% [0.00, 0.00] noise |
| hashmap/debug | base | 18.19 | 19.92 | 160.71 | 9.8 | | | |
| hashmap/debug | zllvm | 8.75 | 9.85 | 63.38 | 4.7 | -51.93% [-53.34, -48.45] faster | -60.58% [-60.65, -60.39] faster | -51.60% [-52.71, -50.96] faster |
| hashmap/debug | control | 17.92 | 19.28 | 161.51 | 9.8 | -1.37% [-4.69, 0.82] noise | 0.52% [0.40, 0.62] slower | 0.00% [0.00, 0.00] noise |
| hashmap/release | base | 37.29 | 43.08 | 312.47 | 9.8 | | | |
| hashmap/release | zllvm | 27.78 | 29.50 | 214.76 | 6.8 | -25.39% [-28.48, -22.78] faster | -31.25% [-31.35, -31.18] faster | -30.83% [-32.43, -30.19] faster |
| hashmap/release | control | 38.38 | 49.50 | 313.21 | 9.8 | 2.29% [-1.68, 4.66] noise | 0.28% [0.14, 0.30] slower | 0.00% [0.00, 0.00] noise |
| containers/debug | base | 76.80 | 82.25 | 876.06 | 20.5 | | | |
| containers/debug | zllvm | 67.28 | 73.09 | 776.60 | 20.2 | -11.53% [-14.64, -10.21] faster | -11.35% [-11.42, -11.27] faster | -2.13% [-3.44, -1.30] faster |
| containers/debug | control | 78.03 | 81.20 | 877.34 | 20.5 | 1.50% [-3.46, 4.43] noise | 0.14% [0.09, 0.21] slower | -0.08% [-1.94, 0.69] noise |
| containers/release | base | 208.15 | 230.34 | 1991.01 | 18.0 | | | |
| containers/release | zllvm | 197.18 | 212.25 | 1881.94 | 18.0 | -6.76% [-10.60, -1.46] faster | -5.48% [-5.55, -5.43] faster | -0.52% [-4.28, 0.95] noise |
| containers/release | control | 209.52 | 225.65 | 1991.74 | 18.4 | -1.57% [-4.64, 3.08] noise | 0.04% [-0.01, 0.09] noise | 1.78% [-1.97, 2.95] noise |
| blake3/debug | base | 380.26 | 394.87 | 4651.37 | 24.8 | | | |
| blake3/debug | zllvm | 331.67 | 346.52 | 4161.56 | 23.9 | -14.60% [-16.56, -8.32] faster | -10.52% [-10.55, -10.45] faster | -2.74% [-4.35, -1.72] faster |
| blake3/debug | control | 371.72 | 385.46 | 4652.80 | 24.4 | -0.73% [-4.12, 0.97] noise | 0.03% [0.02, 0.07] slower | -1.39% [-4.41, 0.51] noise |
| blake3/release | base | 254.76 | 285.78 | 2900.05 | 10.2 | | | |
| blake3/release | zllvm | 214.97 | 245.00 | 2407.53 | 9.4 | -17.77% [-20.91, -15.28] faster | -16.98% [-17.01, -16.90] faster | -5.82% [-9.06, -4.15] faster |
| blake3/release | control | 255.07 | 289.46 | 2902.58 | 10.1 | 0.12% [-2.27, 2.53] noise | 0.12% [0.05, 0.16] slower | -0.62% [-4.57, 4.47] noise |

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

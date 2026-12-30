# Benchmark run 20261230T142827

`tools/bench.zig`, 5 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: startup,compile,run; cases containing debug.
Commit `7580f25b88baedeabf9bdf2d23e03440c3966a2a`; hashes, host and samples are in `raw.json`. Load 19.6 at the start, 19.6 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `base`

Geometric mean over the cases of (median of the side / median of `base`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| startup debug | zllvm | wall | 1.139 | 0 | 1 | 0 |
| startup debug | zllvm | instructions | 0.994 | 0 | 1 | 0 |
| startup debug | zllvm | peak memory | 0.995 | 0 | 1 | 0 |
| startup debug | control | wall | 1.093 | 0 | 1 | 0 |
| startup debug | control | instructions | 1.006 | 0 | 1 | 0 |
| startup debug | control | peak memory | 0.984 | 0 | 1 | 0 |
| compile debug | zllvm | wall | 0.960 | 7 | 16 | 1 |
| compile debug | zllvm | instructions | 0.911 | 22 | 0 | 2 |
| compile debug | zllvm | peak memory | 1.012 | 3 | 18 | 3 |
| compile debug | control | wall | 1.000 | 3 | 21 | 0 |
| compile debug | control | instructions | 1.000 | 0 | 23 | 1 |
| compile debug | control | peak memory | 0.999 | 1 | 23 | 0 |
| run debug | zllvm | wall | 1.035 | 1 | 5 | 7 |
| run debug | zllvm | instructions | 0.984 | 10 | 0 | 3 |
| run debug | zllvm | peak memory | 1.000 | 0 | 12 | 1 |
| run debug | control | wall | 0.994 | 1 | 11 | 1 |
| run debug | control | instructions | 1.000 | 0 | 13 | 0 |
| run debug | control | peak memory | 1.000 | 3 | 10 | 0 |

## startup

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| empty/debug | base | 5.02 | 6.17 | 33.54 | 2.9 | | | |
| empty/debug | zllvm | 5.72 | 8.10 | 33.34 | 2.9 | 0.69% [-9.88, 57.73] noise | -0.37% [-3.55, 0.04] noise | -0.53% [-3.72, 1.10] noise |
| empty/debug | control | 5.48 | 6.80 | 33.73 | 2.8 | 10.37% [-14.25, 30.10] noise | 0.52% [-2.72, 1.29] noise | -1.10% [-4.81, 2.75] noise |

## compile

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| int_arith/debug | base | 9.59 | 10.99 | 77.32 | 5.0 | | | |
| int_arith/debug | zllvm | 9.64 | 10.26 | 74.13 | 5.3 | -0.62% [-7.36, 5.68] noise | -4.07% [-4.49, -3.77] faster | 2.49% [2.40, 7.91] slower |
| int_arith/debug | control | 10.47 | 10.92 | 77.22 | 4.9 | 2.00% [-5.96, 20.22] noise | -0.12% [-0.57, 0.70] noise | -0.95% [-6.59, 1.89] noise |
| fp_arith/debug | base | 9.58 | 10.93 | 71.70 | 4.9 | | | |
| fp_arith/debug | zllvm | 9.21 | 9.96 | 64.99 | 4.9 | -4.54% [-10.59, -0.53] faster | -8.92% [-9.66, -8.62] faster | 0.00% [-4.39, 1.30] noise |
| fp_arith/debug | control | 9.32 | 10.10 | 71.62 | 4.9 | -1.98% [-8.83, 1.90] noise | -0.08% [-0.40, 0.70] noise | 0.00% [-1.25, 4.60] noise |
| abi/debug | base | 21.88 | 26.23 | 172.09 | 5.7 | | | |
| abi/debug | zllvm | 22.24 | 23.67 | 175.03 | 5.6 | 6.25% [-17.52, 8.75] noise | 1.68% [1.47, 1.89] slower | -1.37% [-2.97, 0.55] noise |
| abi/debug | control | 21.48 | 21.65 | 172.03 | 5.6 | -1.11% [-20.89, -0.65] faster | -0.15% [-0.39, 0.08] noise | -2.47% [-4.37, 4.58] noise |
| control_flow/debug | base | 9.90 | 10.42 | 78.46 | 5.0 | | | |
| control_flow/debug | zllvm | 9.56 | 9.75 | 70.24 | 5.0 | -5.02% [-6.64, -1.93] faster | -10.44% [-10.61, -10.01] faster | 0.94% [-2.14, 2.89] noise |
| control_flow/debug | control | 10.06 | 10.24 | 78.38 | 5.1 | -0.86% [-3.78, 3.58] noise | -0.01% [-0.41, 0.43] noise | 2.81% [-1.81, 5.14] noise |
| memory/debug | base | 12.55 | 13.11 | 106.22 | 6.2 | | | |
| memory/debug | zllvm | 12.04 | 12.25 | 94.62 | 6.0 | -2.12% [-11.98, -0.65] faster | -10.91% [-11.09, -10.60] faster | -3.76% [-7.80, 0.76] noise |
| memory/debug | control | 12.22 | 12.58 | 106.07 | 6.3 | -0.11% [-9.09, 2.63] noise | -0.23% [-0.33, 0.22] noise | -0.00% [-1.74, 3.04] noise |
| link/debug | base | 14.29 | 15.37 | 95.78 | 4.4 | | | |
| link/debug | zllvm | 14.55 | 15.50 | 93.43 | 4.4 | 1.53% [-4.03, 9.57] noise | -2.44% [-3.59, -1.36] faster | -0.70% [-4.88, 4.04] noise |
| link/debug | control | 14.50 | 15.26 | 96.03 | 4.4 | 1.19% [-4.00, 7.38] noise | 0.33% [-0.61, 0.76] noise | 1.07% [-2.79, 3.68] noise |
| cxx/debug | base | 58.90 | 60.28 | 665.10 | 17.4 | | | |
| cxx/debug | zllvm | 55.09 | 57.49 | 600.57 | 17.2 | -6.72% [-9.05, -1.72] faster | -9.68% [-9.80, -9.58] faster | -0.81% [-3.79, 0.80] noise |
| cxx/debug | control | 59.53 | 60.38 | 664.78 | 17.3 | -0.04% [-2.96, 1.75] noise | 0.03% [-0.09, 0.07] noise | -1.06% [-3.31, -0.09] faster |
| threads/debug | base | 8.19 | 9.78 | 52.37 | 4.4 | | | |
| threads/debug | zllvm | 8.55 | 8.80 | 50.98 | 4.5 | 2.86% [-22.90, 11.20] noise | -2.38% [-3.48, -1.89] faster | 3.58% [-3.08, 3.64] noise |
| threads/debug | control | 8.26 | 8.42 | 52.55 | 4.5 | -0.86% [-23.74, 4.14] noise | 0.15% [-0.43, 0.99] noise | 0.36% [-2.74, 5.09] noise |
| vec/debug | base | 11.64 | 13.11 | 90.38 | 5.5 | | | |
| vec/debug | zllvm | 12.41 | 13.10 | 94.22 | 5.7 | 6.73% [-0.98, 13.66] noise | 4.54% [3.92, 4.63] slower | 4.55% [1.41, 7.16] slower |
| vec/debug | control | 11.39 | 12.24 | 90.37 | 5.5 | -6.10% [-15.02, 14.94] noise | -0.01% [-0.34, 0.87] noise | 1.98% [-1.42, 5.97] noise |
| errors/debug | base | 8.36 | 8.75 | 54.68 | 4.5 | | | |
| errors/debug | zllvm | 7.91 | 8.06 | 51.64 | 4.4 | -5.35% [-9.12, -2.11] faster | -5.23% [-5.87, -5.00] faster | 0.00% [-4.42, 1.05] noise |
| errors/debug | control | 8.42 | 10.43 | 54.59 | 4.4 | 3.85% [-6.99, 24.20] noise | -0.30% [-0.44, 0.18] noise | 0.34% [-3.44, 3.51] noise |
| nbody/debug | base | 8.08 | 8.41 | 57.17 | 4.6 | | | |
| nbody/debug | zllvm | 8.51 | 10.32 | 53.05 | 4.5 | 6.01% [-4.75, 33.27] noise | -7.23% [-7.51, -6.43] faster | -2.36% [-3.04, 0.69] noise |
| nbody/debug | control | 7.92 | 8.44 | 57.20 | 4.5 | -0.32% [-5.49, 3.48] noise | -0.00% [-0.34, 1.01] noise | 0.35% [-2.69, 2.38] noise |
| perm/debug | base | 7.68 | 7.99 | 46.24 | 4.4 | | | |
| perm/debug | zllvm | 7.54 | 8.12 | 44.98 | 4.3 | -2.84% [-6.13, 14.57] noise | -3.31% [-3.97, -2.07] faster | -3.12% [-4.24, -0.71] faster |
| perm/debug | control | 7.71 | 8.53 | 46.39 | 4.4 | 6.02% [-5.70, 8.51] noise | -0.24% [-0.39, 1.70] noise | -1.06% [-2.08, 2.50] noise |
| mandel/debug | base | 7.74 | 8.42 | 46.69 | 4.3 | | | |
| mandel/debug | zllvm | 7.31 | 7.73 | 45.14 | 4.2 | -5.72% [-13.26, 3.10] noise | -3.51% [-3.53, -1.41] faster | -1.09% [-5.36, 0.74] noise |
| mandel/debug | control | 7.24 | 7.85 | 46.94 | 4.2 | -4.18% [-14.13, 2.89] noise | -0.65% [-1.01, 0.90] noise | -0.74% [-2.17, 2.59] noise |
| sha256/debug | base | 8.50 | 9.22 | 60.58 | 4.8 | | | |
| sha256/debug | zllvm | 8.37 | 9.34 | 55.54 | 4.7 | -4.24% [-10.64, 11.10] noise | -8.27% [-8.91, -7.91] faster | -2.27% [-5.50, 0.67] noise |
| sha256/debug | control | 8.59 | 9.43 | 60.51 | 4.7 | 1.06% [-2.03, 10.26] noise | 0.02% [-0.65, 0.35] noise | -2.26% [-6.00, 0.66] noise |
| lz/debug | base | 8.50 | 9.07 | 58.87 | 4.8 | | | |
| lz/debug | zllvm | 7.95 | 8.84 | 54.27 | 4.6 | -8.79% [-11.45, 8.63] noise | -8.08% [-8.35, -7.61] faster | -3.27% [-4.92, -1.01] faster |
| lz/debug | control | 8.69 | 11.07 | 58.86 | 4.8 | -4.50% [-11.58, 35.47] noise | -0.34% [-0.60, 1.92] noise | -0.33% [-2.91, 3.03] noise |
| interp/debug | base | 8.11 | 8.31 | 51.83 | 4.5 | | | |
| interp/debug | zllvm | 7.84 | 9.05 | 49.53 | 4.4 | -1.24% [-10.14, 13.24] noise | -4.43% [-5.93, -4.11] faster | -0.71% [-3.41, 0.70] noise |
| interp/debug | control | 8.00 | 10.33 | 51.77 | 4.5 | -0.10% [-3.85, 32.03] noise | -0.09% [-1.80, 0.96] noise | 1.75% [-7.51, 5.30] noise |
| matmul/debug | base | 8.27 | 8.59 | 52.17 | 4.5 | | | |
| matmul/debug | zllvm | 8.23 | 8.61 | 48.96 | 4.5 | 1.44% [-8.50, 8.16] noise | -5.95% [-6.23, -3.30] faster | -2.73% [-5.80, -0.35] faster |
| matmul/debug | control | 7.96 | 8.84 | 52.23 | 4.5 | 3.26% [-9.40, 5.58] noise | 0.14% [-0.19, 0.79] noise | 0.68% [-0.68, 2.07] noise |
| sort/debug | base | 9.05 | 9.48 | 63.85 | 4.7 | | | |
| sort/debug | zllvm | 8.89 | 9.17 | 57.12 | 4.6 | -4.28% [-5.23, -1.76] faster | -10.56% [-10.74, -10.31] faster | -3.58% [-4.85, 0.67] noise |
| sort/debug | control | 9.27 | 10.32 | 63.98 | 4.6 | 0.46% [-4.00, 15.82] noise | 0.09% [-1.49, 2.09] noise | -1.99% [-3.88, 2.01] noise |
| hashmap/debug | base | 8.76 | 14.05 | 60.00 | 4.6 | | | |
| hashmap/debug | zllvm | 8.83 | 12.63 | 55.44 | 4.6 | -5.24% [-13.51, 17.03] noise | -7.66% [-8.56, -6.62] faster | 0.99% [-3.95, 2.05] noise |
| hashmap/debug | control | 9.45 | 12.51 | 59.94 | 4.7 | 0.80% [-13.26, 13.44] noise | 0.11% [-1.71, 0.55] noise | 0.68% [-1.32, 3.41] noise |
| containers/debug | base | 62.77 | 62.96 | 686.11 | 18.2 | | | |
| containers/debug | zllvm | 59.82 | 64.66 | 624.40 | 18.1 | -3.10% [-6.73, 4.17] noise | -8.99% [-9.17, -8.89] faster | -0.34% [-3.00, 4.08] noise |
| containers/debug | control | 63.15 | 64.35 | 686.60 | 18.2 | 0.60% [-2.12, 2.82] noise | 0.07% [0.05, 0.16] slower | 0.26% [-3.05, 7.45] noise |
| blake3/debug | base | 322.31 | 372.07 | 3997.30 | 23.8 | | | |
| blake3/debug | zllvm | 151.98 | 158.85 | 1553.22 | 33.7 | -53.90% [-58.22, -52.32] faster | -61.18% [-61.19, -61.08] faster | 41.15% [32.86, 42.37] slower |
| blake3/debug | control | 323.36 | 366.64 | 3994.15 | 25.0 | 0.32% [-2.95, 7.06] noise | -0.08% [-0.20, 0.07] noise | 3.86% [-8.51, 6.89] noise |
| zig_lang/debug | base | 747.33 | 853.62 | 8466.32 | 129.5 | | | |
| zig_lang/debug | zllvm | 763.55 | 836.22 | 8305.31 | 135.1 | 1.85% [-3.03, 3.76] noise | -1.78% [-2.03, -1.74] faster | 4.76% [-0.36, 5.71] noise |
| zig_lang/debug | control | 736.85 | 812.20 | 8454.00 | 124.8 | -2.05% [-5.45, -1.01] faster | -0.10% [-0.26, 0.00] noise | -3.36% [-3.77, 1.50] noise |
| zig_collections/debug | base | 749.92 | 811.41 | 8497.69 | 133.5 | | | |
| zig_collections/debug | zllvm | 775.34 | 1033.31 | 8346.99 | 133.2 | 3.97% [2.85, 32.45] slower | -1.80% [-1.83, -1.58] faster | -0.95% [-2.91, 7.15] noise |
| zig_collections/debug | control | 732.89 | 809.97 | 8500.85 | 130.0 | -1.38% [-2.27, -0.14] faster | 0.06% [-0.04, 0.10] noise | -2.05% [-5.97, 8.38] noise |
| zig_parser/debug | base | 839.51 | 859.60 | 9505.51 | 145.0 | | | |
| zig_parser/debug | zllvm | 842.99 | 860.96 | 9220.55 | 147.9 | 0.41% [-1.44, 3.35] noise | -3.02% [-3.06, -2.88] faster | 0.62% [-0.66, 4.62] noise |
| zig_parser/debug | control | 830.25 | 871.65 | 9503.72 | 143.5 | -0.63% [-2.72, 4.08] noise | 0.02% [-0.09, 0.15] noise | -2.50% [-4.56, 3.55] noise |

## run

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| nbody/debug | base | 80.26 | 80.84 | 1157.64 | 1.3 | | | |
| nbody/debug | zllvm | 81.80 | 82.48 | 1135.21 | 1.3 | 2.09% [0.79, 3.25] slower | -1.93% [-1.94, -1.93] faster | 0.00% [0.00, 0.00] noise |
| nbody/debug | control | 80.99 | 81.44 | 1157.62 | 1.3 | 0.75% [-2.13, 2.22] noise | 0.00% [-0.01, 0.08] noise | -1.20% [-2.41, -1.20] faster |
| perm/debug | base | 244.21 | 248.29 | 2684.59 | 1.3 | | | |
| perm/debug | zllvm | 287.40 | 292.50 | 2682.40 | 1.3 | 18.55% [9.87, 20.37] slower | -0.08% [-0.09, -0.08] faster | 0.00% [0.00, 0.00] noise |
| perm/debug | control | 243.47 | 246.72 | 2684.64 | 1.3 | -0.61% [-2.17, 1.26] noise | 0.01% [-0.01, 0.02] noise | 1.22% [0.00, 1.22] noise |
| mandel/debug | base | 202.58 | 215.31 | 1467.98 | 1.3 | | | |
| mandel/debug | zllvm | 203.66 | 205.11 | 1431.04 | 1.3 | 0.54% [-7.57, 2.94] noise | -2.51% [-2.55, -2.51] faster | 0.00% [-1.22, 0.00] noise |
| mandel/debug | control | 200.82 | 208.20 | 1467.96 | 1.3 | 1.01% [-8.43, 4.22] noise | -0.00% [-0.03, 0.01] noise | 1.22% [-0.00, 1.22] noise |
| sha256/debug | base | 590.79 | 603.99 | 11784.69 | 1.5 | | | |
| sha256/debug | zllvm | 603.98 | 616.07 | 11928.93 | 1.5 | 2.38% [1.17, 2.72] slower | 1.22% [1.22, 1.23] slower | 1.03% [1.03, 2.08] slower |
| sha256/debug | control | 588.40 | 591.42 | 11784.68 | 1.5 | -0.86% [-3.05, 0.22] noise | -0.00% [-0.00, 0.00] noise | 0.00% [0.00, 1.04] noise |
| lz/debug | base | 258.56 | 264.21 | 2241.19 | 53.1 | | | |
| lz/debug | zllvm | 284.59 | 293.26 | 2212.26 | 53.1 | 8.54% [7.78, 14.44] slower | -1.28% [-1.30, -1.18] faster | 0.00% [0.00, 0.03] noise |
| lz/debug | control | 258.76 | 262.47 | 2240.83 | 53.1 | -0.42% [-2.80, 2.24] noise | -0.00% [-0.02, 0.15] noise | 0.00% [0.00, 0.03] noise |
| interp/debug | base | 495.66 | 495.93 | 6527.38 | 1.3 | | | |
| interp/debug | zllvm | 435.73 | 448.79 | 6082.70 | 1.3 | -11.22% [-12.59, -8.65] faster | -6.81% [-6.82, -6.79] faster | 0.00% [-1.16, 1.18] noise |
| interp/debug | control | 499.34 | 508.68 | 6527.13 | 1.3 | 0.72% [0.08, 3.62] slower | 0.00% [-0.01, 0.02] noise | 0.00% [-1.16, 0.00] noise |
| matmul/debug | base | 357.22 | 382.17 | 8363.03 | 1.6 | | | |
| matmul/debug | zllvm | 415.31 | 435.96 | 8151.23 | 1.6 | 17.91% [3.69, 29.02] slower | -2.53% [-2.53, -2.53] faster | 0.00% [0.00, 0.00] noise |
| matmul/debug | control | 339.14 | 353.64 | 8362.94 | 1.6 | -2.28% [-10.20, -0.05] faster | -0.00% [-0.01, 0.00] noise | 0.00% [0.00, 0.00] noise |
| sort/debug | base | 299.71 | 303.10 | 2068.24 | 15.0 | | | |
| sort/debug | zllvm | 327.00 | 329.13 | 1982.78 | 15.1 | 7.67% [6.83, 9.63] slower | -4.16% [-4.20, -4.12] faster | 0.10% [0.00, 0.10] noise |
| sort/debug | control | 296.48 | 303.84 | 2067.54 | 15.1 | -1.37% [-2.38, 1.48] noise | -0.02% [-0.07, 0.03] noise | 0.10% [0.00, 0.10] noise |
| hashmap/debug | base | 584.65 | 605.41 | 4276.07 | 60.2 | | | |
| hashmap/debug | zllvm | 576.91 | 638.42 | 4217.60 | 60.2 | -1.32% [-7.59, 6.91] noise | -1.27% [-1.37, -1.22] faster | 0.00% [-0.05, 0.03] noise |
| hashmap/debug | control | 567.46 | 589.29 | 4271.72 | 60.2 | -2.94% [-7.48, 3.20] noise | -0.01% [-0.15, 0.03] noise | 0.00% [-0.10, 0.05] noise |
| containers/debug | base | 686.77 | 708.28 | 8086.26 | 22.0 | | | |
| containers/debug | zllvm | 698.73 | 720.90 | 7973.32 | 22.0 | 0.79% [-1.54, 5.43] noise | -1.40% [-1.41, -1.37] faster | -0.21% [-2.13, 2.94] noise |
| containers/debug | control | 700.76 | 709.04 | 8085.98 | 21.9 | -0.27% [-1.40, 3.02] noise | -0.00% [-0.03, 0.01] noise | -0.07% [-3.34, 3.24] noise |
| blake3/debug | base | 3379.67 | 4052.13 | 17338.02 | 2.4 | | | |
| blake3/debug | zllvm | 3338.42 | 3380.90 | 16607.42 | 2.3 | -0.26% [-21.26, 0.00] noise | -4.21% [-4.76, -4.19] faster | -0.66% [-0.66, 0.00] noise |
| blake3/debug | control | 3367.85 | 3432.99 | 17336.79 | 2.3 | -0.11% [-18.34, 0.25] noise | -0.01% [-0.55, 0.00] noise | -0.66% [-0.66, -0.66] faster |
| zig_collections/debug | base | 405.67 | 417.48 | 4889.38 | 3.4 | | | |
| zig_collections/debug | zllvm | 394.97 | 415.16 | 4983.33 | 3.4 | -1.97% [-3.02, 0.01] noise | 1.92% [1.92, 1.95] slower | 0.00% [-0.46, 0.00] noise |
| zig_collections/debug | control | 402.37 | 413.85 | 4889.40 | 3.4 | -0.63% [-2.60, 1.53] noise | 0.00% [-0.02, 0.01] noise | -0.46% [-0.91, -0.46] faster |
| zig_parser/debug | base | 361.68 | 367.14 | 4387.49 | 51.0 | | | |
| zig_parser/debug | zllvm | 387.70 | 400.92 | 4496.53 | 51.0 | 7.42% [5.93, 10.01] slower | 2.49% [2.39, 2.49] slower | 0.00% [0.00, 0.03] noise |
| zig_parser/debug | control | 364.08 | 370.38 | 4387.88 | 51.0 | 0.90% [-0.90, 2.08] noise | 0.00% [-0.04, 0.02] noise | 0.00% [0.00, 0.00] noise |

## Sizes in bytes

All sides wrote identical objects for 24 of 48 programs and modes. Text is `__text`.

| program | side | object files | object text | executable | linked text |
|---|---|--:|--:|--:|--:|
| int_arith/debug | base | 17024 | 5472 | 35096 | 5472 |
| int_arith/debug | zllvm | 16648 | 5132 | 35096 | 5132 |
| int_arith/debug | control | 17024 | 5472 | 35096 | 5472 |
| int_arith/release | all | 6104 | 4040 | 33736 | 4040 |
| fp_arith/debug | base | 15296 | 4540 | 34968 | 4540 |
| fp_arith/debug | zllvm | 16048 | 4284 | 34968 | 4284 |
| fp_arith/debug | control | 15296 | 4540 | 34984 | 4540 |
| fp_arith/release | all | 5184 | 3260 | 33640 | 3260 |
| abi/debug | base | 39184 | 10920 | 38560 | 10920 |
| abi/debug | zllvm | 38392 | 10272 | 38592 | 10272 |
| abi/debug | control | 39184 | 10920 | 38568 | 10920 |
| abi/release | all | 16112 | 10048 | 34856 | 10048 |
| control_flow/debug | base | 19008 | 5712 | 36504 | 5712 |
| control_flow/debug | zllvm | 18712 | 5480 | 36512 | 5480 |
| control_flow/debug | control | 19008 | 5712 | 36512 | 5712 |
| control_flow/release | all | 8056 | 4748 | 34224 | 4748 |
| memory/debug | base | 28904 | 9800 | 53192 | 9800 |
| memory/debug | zllvm | 29616 | 9996 | 53144 | 9996 |
| memory/debug | control | 28904 | 9800 | 53192 | 9800 |
| memory/release | all | 14784 | 9348 | 51128 | 9348 |
| link/debug | base | 17648 | 1912 | 53488 | 1944 |
| link/debug | zllvm | 17808 | 1976 | 53496 | 2008 |
| link/debug | control | 17648 | 1912 | 53496 | 1944 |
| link/release | all | 6728 | 1240 | 51064 | 1256 |
| cxx/debug | base | 634464 | 60676 | 278576 | 60840 |
| cxx/debug | zllvm | 632680 | 59140 | 262112 | 59308 |
| cxx/debug | control | 634464 | 60676 | 278584 | 60840 |
| cxx/release | all | 31384 | 15672 | 75256 | 15720 |
| threads/debug | base | 11344 | 1732 | 51768 | 1732 |
| threads/debug | zllvm | 11360 | 1700 | 51768 | 1700 |
| threads/debug | control | 11344 | 1732 | 51784 | 1732 |
| threads/release | all | 4520 | 1592 | 50696 | 1592 |
| vec/debug | base | 20456 | 6584 | 35120 | 6584 |
| vec/debug | zllvm | 19568 | 5740 | 35120 | 5740 |
| vec/debug | control | 20456 | 6584 | 35128 | 6584 |
| vec/release | all | 11528 | 7728 | 33720 | 7728 |
| errors/debug | base | 12312 | 1808 | 35544 | 1808 |
| errors/debug | zllvm | 12312 | 1776 | 35576 | 1776 |
| errors/debug | control | 12312 | 1808 | 35544 | 1808 |
| errors/release | all | 4160 | 1368 | 34296 | 1368 |
| nbody/debug | base | 9352 | 2344 | 34568 | 2344 |
| nbody/debug | zllvm | 9360 | 2236 | 34568 | 2236 |
| nbody/debug | control | 9352 | 2344 | 34568 | 2344 |
| nbody/release | all | 4416 | 2100 | 33704 | 2100 |
| perm/debug | base | 5576 | 1040 | 34048 | 1040 |
| perm/debug | zllvm | 5448 | 960 | 34056 | 960 |
| perm/debug | control | 5576 | 1040 | 34056 | 1040 |
| perm/release | all | 2112 | 884 | 33704 | 884 |
| mandel/debug | base | 5728 | 948 | 34216 | 948 |
| mandel/debug | zllvm | 5640 | 880 | 34216 | 880 |
| mandel/debug | control | 5728 | 948 | 34232 | 948 |
| mandel/release | all | 1392 | 388 | 33512 | 388 |
| sha256/debug | base | 11328 | 2824 | 34808 | 2824 |
| sha256/debug | zllvm | 11328 | 2768 | 34840 | 2768 |
| sha256/debug | control | 11328 | 2824 | 34808 | 2824 |
| sha256/release | all | 4552 | 2456 | 33768 | 2456 |
| lz/debug | base | 11616 | 2424 | 34704 | 2424 |
| lz/debug | zllvm | 11520 | 2352 | 34720 | 2352 |
| lz/debug | control | 11616 | 2424 | 34728 | 2424 |
| lz/release | all | 3992 | 1460 | 33824 | 1460 |
| interp/debug | base | 8328 | 1512 | 34488 | 1512 |
| interp/debug | zllvm | 8264 | 1464 | 34440 | 1464 |
| interp/debug | control | 8328 | 1512 | 34488 | 1512 |
| interp/release | all | 2608 | 736 | 33784 | 736 |
| matmul/debug | base | 8624 | 1720 | 34520 | 1720 |
| matmul/debug | zllvm | 8728 | 1620 | 34520 | 1620 |
| matmul/debug | control | 8624 | 1720 | 34520 | 1720 |
| matmul/release | all | 2744 | 1164 | 33624 | 1164 |
| sort/debug | base | 11696 | 3316 | 35024 | 3316 |
| sort/debug | zllvm | 11408 | 3108 | 35032 | 3108 |
| sort/debug | control | 11696 | 3316 | 35032 | 3316 |
| sort/release | all | 3448 | 2016 | 33768 | 2016 |
| hashmap/debug | base | 10952 | 2756 | 35096 | 2756 |
| hashmap/debug | zllvm | 10840 | 2644 | 35096 | 2644 |
| hashmap/debug | control | 10952 | 2756 | 35096 | 2756 |
| hashmap/release | all | 3944 | 1804 | 33944 | 1804 |
| containers/debug | base | 675728 | 62768 | 275240 | 62768 |
| containers/debug | zllvm | 673544 | 60924 | 275288 | 60924 |
| containers/debug | control | 675728 | 62768 | 275248 | 62768 |
| containers/release | all | 26656 | 14880 | 57464 | 14880 |
| blake3/debug | base | 405672 | 159824 | 203496 | 159824 |
| blake3/debug | zllvm | 406848 | 161384 | 203496 | 161384 |
| blake3/debug | control | 405672 | 159824 | 203512 | 159824 |
| blake3/release | all | 27064 | 19316 | 51512 | 19316 |
| zig_lang/debug | base | 3790112 | 1287920 | 2269880 | 1422460 |
| zig_lang/debug | zllvm | 3788920 | 1292916 | 2269960 | 1427456 |
| zig_lang/debug | control | 3790112 | 1287920 | 2269880 | 1422460 |
| zig_lang/release | all | 2283784 | 261136 | 729720 | 396132 |
| zig_collections/debug | base | 3771080 | 1297364 | 2252784 | 1431904 |
| zig_collections/debug | zllvm | 3772400 | 1304380 | 2252848 | 1438920 |
| zig_collections/debug | control | 3771080 | 1297364 | 2252784 | 1431904 |
| zig_collections/release | all | 2319128 | 260868 | 710704 | 395864 |
| zig_parser/debug | base | 4158408 | 1471620 | 2477704 | 1606160 |
| zig_parser/debug | zllvm | 4161784 | 1480664 | 2494280 | 1615204 |
| zig_parser/debug | control | 4158408 | 1471620 | 2477712 | 1606160 |
| zig_parser/release | all | 2776792 | 304676 | 769032 | 439736 |

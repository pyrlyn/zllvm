# Benchmark run 20261229T132747

`tools/bench.zig`, 7 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: startup,compile,stages.
Commit `7f991d0c4d6274dd3b85626976ded03b9a93d18a`; hashes, host and samples are in `raw.json`. Load 9.6 at the start, 9.6 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `llvm`

Geometric mean over the cases of (median of the side / median of `llvm`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| startup debug | zllvm | wall | 0.770 | 1 | 0 | 0 |
| startup debug | zllvm | instructions | 0.635 | 1 | 0 | 0 |
| startup debug | zllvm | peak memory | 1.011 | 0 | 1 | 0 |
| startup release | zllvm | wall | 0.456 | 1 | 0 | 0 |
| startup release | zllvm | instructions | 0.311 | 1 | 0 | 0 |
| startup release | zllvm | peak memory | 0.954 | 1 | 0 | 0 |
| compile debug | zllvm | wall | 0.886 | 18 | 2 | 1 |
| compile debug | zllvm | instructions | 0.813 | 19 | 0 | 2 |
| compile debug | zllvm | peak memory | 1.014 | 3 | 14 | 4 |
| compile release | zllvm | wall | 0.791 | 21 | 0 | 0 |
| compile release | zllvm | instructions | 0.736 | 21 | 0 | 0 |
| compile release | zllvm | peak memory | 0.945 | 19 | 2 | 0 |

## startup

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| empty/debug | llvm | 6.82 | 7.20 | 53.42 | 2.8 | | | |
| empty/debug | zllvm | 5.25 | 5.71 | 33.91 | 2.8 | -22.80% [-27.85, -17.30] faster | -36.56% [-36.76, -36.13] faster | 0.55% [-1.12, 3.41] noise |
| empty/release | llvm | 12.54 | 13.21 | 120.57 | 3.4 | | | |
| empty/release | zllvm | 5.71 | 5.86 | 37.50 | 3.2 | -53.85% [-55.53, -52.95] faster | -68.89% [-68.97, -68.86] faster | -4.21% [-5.94, -2.75] faster |

## compile

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| int_arith/debug | llvm | 11.17 | 11.44 | 100.58 | 5.1 | | | |
| int_arith/debug | zllvm | 9.92 | 10.22 | 83.78 | 5.1 | -11.21% [-12.69, -5.45] faster | -16.71% [-16.80, -16.54] faster | -0.00% [-0.62, 4.02] noise |
| int_arith/release | llvm | 46.56 | 49.27 | 531.39 | 7.0 | | | |
| int_arith/release | zllvm | 39.11 | 39.77 | 446.83 | 6.6 | -16.49% [-17.39, -15.94] faster | -15.89% [-16.00, -15.88] faster | -5.97% [-7.81, -4.43] faster |
| fp_arith/debug | llvm | 11.23 | 11.41 | 94.62 | 5.0 | | | |
| fp_arith/debug | zllvm | 9.94 | 10.15 | 77.35 | 5.1 | -11.87% [-12.90, -8.70] faster | -18.08% [-18.58, -17.91] faster | 0.95% [-0.30, 3.85] noise |
| fp_arith/release | llvm | 37.19 | 39.37 | 381.67 | 6.9 | | | |
| fp_arith/release | zllvm | 30.51 | 33.25 | 298.53 | 6.7 | -18.72% [-20.33, -15.43] faster | -21.77% [-21.81, -21.73] faster | -4.25% [-6.98, -2.05] faster |
| abi/debug | llvm | 25.87 | 26.59 | 219.75 | 5.6 | | | |
| abi/debug | zllvm | 22.32 | 23.24 | 187.14 | 5.7 | -13.94% [-14.20, -9.96] faster | -14.87% [-14.91, -14.71] faster | 0.82% [0.55, 1.94] slower |
| abi/release | llvm | 109.37 | 112.46 | 1211.30 | 8.3 | | | |
| abi/release | zllvm | 92.93 | 99.23 | 1044.57 | 7.9 | -14.08% [-15.41, -12.10] faster | -13.78% [-13.80, -13.70] faster | -4.93% [-5.26, -3.98] faster |
| control_flow/debug | llvm | 11.77 | 11.93 | 101.81 | 5.1 | | | |
| control_flow/debug | zllvm | 10.29 | 10.62 | 84.73 | 5.2 | -13.09% [-13.52, -9.00] faster | -16.79% [-16.86, -16.56] faster | 0.00% [-1.19, 1.54] noise |
| control_flow/release | llvm | 48.46 | 49.51 | 465.25 | 8.3 | | | |
| control_flow/release | zllvm | 42.41 | 44.26 | 382.44 | 7.9 | -13.02% [-13.54, -12.14] faster | -17.77% [-17.86, -17.72] faster | -4.90% [-5.09, -3.01] faster |
| memory/debug | llvm | 14.54 | 15.09 | 130.69 | 6.2 | | | |
| memory/debug | zllvm | 13.24 | 13.59 | 115.90 | 6.3 | -9.77% [-9.84, -7.51] faster | -11.29% [-11.40, -11.10] faster | 1.75% [1.25, 4.34] slower |
| memory/release | llvm | 110.37 | 122.18 | 1323.24 | 11.4 | | | |
| memory/release | zllvm | 105.93 | 108.88 | 1243.84 | 11.2 | -6.12% [-7.83, -1.13] faster | -5.77% [-6.48, -5.35] faster | -2.60% [-4.90, -0.28] faster |
| link/debug | llvm | 17.22 | 18.50 | 138.03 | 4.5 | | | |
| link/debug | zllvm | 14.87 | 15.52 | 100.08 | 4.5 | -14.17% [-17.67, -9.37] faster | -27.42% [-27.75, -27.33] faster | -1.37% [-3.09, -0.34] faster |
| link/release | llvm | 39.68 | 41.93 | 353.61 | 6.3 | | | |
| link/release | zllvm | 25.22 | 26.94 | 187.80 | 5.8 | -35.93% [-36.71, -34.90] faster | -46.90% [-46.96, -46.87] faster | -7.96% [-11.66, -6.97] faster |
| cxx/debug | llvm | 63.99 | 66.74 | 729.10 | 16.8 | | | |
| cxx/debug | zllvm | 64.56 | 67.21 | 750.00 | 19.9 | 2.47% [-2.85, 3.47] noise | 2.84% [2.77, 2.99] slower | 16.93% [16.56, 19.35] slower |
| cxx/release | llvm | 214.01 | 231.71 | 2055.15 | 17.9 | | | |
| cxx/release | zllvm | 199.47 | 213.26 | 1968.75 | 17.8 | -6.79% [-9.39, -3.33] faster | -4.23% [-4.27, -4.15] faster | -1.22% [-1.43, 0.53] noise |
| threads/debug | llvm | 9.36 | 9.97 | 73.84 | 4.7 | | | |
| threads/debug | zllvm | 8.09 | 8.35 | 54.95 | 4.5 | -17.09% [-19.34, -13.80] faster | -25.52% [-25.67, -25.38] faster | -2.68% [-3.32, -2.01] faster |
| threads/release | llvm | 24.79 | 25.51 | 218.41 | 6.3 | | | |
| threads/release | zllvm | 17.52 | 18.19 | 135.24 | 5.8 | -28.32% [-32.26, -26.57] faster | -38.06% [-38.10, -38.01] faster | -8.76% [-9.16, -7.75] faster |
| vec/debug | llvm | 12.80 | 12.98 | 114.15 | 5.5 | | | |
| vec/debug | zllvm | 11.63 | 11.93 | 97.34 | 5.5 | -8.95% [-9.65, -7.65] faster | -14.70% [-14.86, -14.34] faster | 1.16% [-2.51, 2.86] noise |
| vec/release | llvm | 71.40 | 72.35 | 845.01 | 10.0 | | | |
| vec/release | zllvm | 63.98 | 67.50 | 761.72 | 9.5 | -9.25% [-11.28, -7.54] faster | -9.83% [-9.94, -9.78] faster | -4.40% [-5.12, -1.74] faster |
| errors/debug | llvm | 9.69 | 10.20 | 76.78 | 4.5 | | | |
| errors/debug | zllvm | 8.48 | 9.03 | 58.23 | 4.6 | -14.95% [-17.74, -7.64] faster | -24.12% [-24.17, -23.66] faster | 0.00% [-1.66, 2.75] noise |
| errors/release | llvm | 24.44 | 25.38 | 212.66 | 6.3 | | | |
| errors/release | zllvm | 17.62 | 18.79 | 129.62 | 5.8 | -28.84% [-29.53, -27.32] faster | -39.08% [-39.11, -39.04] faster | -8.35% [-8.87, -7.27] faster |
| nbody/debug | llvm | 9.52 | 10.07 | 78.43 | 4.7 | | | |
| nbody/debug | zllvm | 8.40 | 8.76 | 60.14 | 4.6 | -12.50% [-15.14, -10.92] faster | -23.36% [-23.60, -23.17] faster | -3.31% [-4.65, -1.67] faster |
| nbody/release | llvm | 35.81 | 38.66 | 356.82 | 7.1 | | | |
| nbody/release | zllvm | 27.61 | 28.63 | 273.06 | 6.5 | -20.93% [-25.12, -19.90] faster | -23.41% [-23.49, -23.35] faster | -8.93% [-13.15, -6.61] faster |
| perm/debug | llvm | 8.64 | 9.07 | 67.33 | 4.5 | | | |
| perm/debug | zllvm | 7.15 | 7.47 | 48.26 | 4.4 | -17.22% [-19.41, -9.63] faster | -28.39% [-28.44, -28.28] faster | -3.11% [-4.15, 1.07] noise |
| perm/release | llvm | 26.91 | 28.14 | 227.77 | 6.4 | | | |
| perm/release | zllvm | 19.36 | 20.70 | 144.76 | 6.0 | -28.07% [-30.78, -23.41] faster | -36.46% [-36.56, -36.38] faster | -6.83% [-8.63, -5.15] faster |
| mandel/debug | llvm | 8.72 | 9.44 | 67.61 | 4.4 | | | |
| mandel/debug | zllvm | 7.29 | 8.00 | 48.60 | 4.3 | -15.33% [-21.17, -14.13] faster | -28.16% [-28.41, -28.03] faster | -3.16% [-4.48, 1.10] noise |
| mandel/release | llvm | 19.05 | 20.26 | 164.08 | 5.6 | | | |
| mandel/release | zllvm | 12.31 | 12.97 | 81.33 | 5.1 | -35.38% [-37.70, -34.11] faster | -50.44% [-50.59, -50.38] faster | -9.04% [-10.64, -7.78] faster |
| sha256/debug | llvm | 10.13 | 11.42 | 82.10 | 4.8 | | | |
| sha256/debug | zllvm | 8.44 | 10.81 | 64.15 | 4.8 | -15.32% [-16.76, -10.70] faster | -21.67% [-22.19, -21.63] faster | 0.66% [-0.65, 1.66] noise |
| sha256/release | llvm | 42.79 | 45.47 | 429.47 | 7.5 | | | |
| sha256/release | zllvm | 35.80 | 37.54 | 346.15 | 7.1 | -16.49% [-18.85, -15.74] faster | -19.40% [-19.42, -19.34] faster | -6.26% [-8.45, -1.67] faster |
| lz/debug | llvm | 10.15 | 10.84 | 80.39 | 4.8 | | | |
| lz/debug | zllvm | 8.71 | 22.76 | 62.29 | 4.7 | -15.42% [-16.22, -7.27] faster | -22.60% [-22.79, -22.32] faster | -0.32% [-1.64, 0.32] noise |
| lz/release | llvm | 31.19 | 42.27 | 262.05 | 6.8 | | | |
| lz/release | zllvm | 23.67 | 28.93 | 179.22 | 6.5 | -23.81% [-25.00, -20.69] faster | -31.59% [-31.69, -31.56] faster | -4.34% [-7.78, -2.73] faster |
| interp/debug | llvm | 9.27 | 10.17 | 72.95 | 4.6 | | | |
| interp/debug | zllvm | 7.83 | 8.68 | 54.42 | 4.7 | -13.58% [-17.00, -10.16] faster | -25.39% [-25.74, -24.96] faster | 0.34% [-0.67, 2.03] noise |
| interp/release | llvm | 20.53 | 21.75 | 177.22 | 6.1 | | | |
| interp/release | zllvm | 13.37 | 13.87 | 94.34 | 5.6 | -35.06% [-36.21, -33.80] faster | -46.79% [-46.82, -46.74] faster | -8.97% [-11.45, -7.29] faster |
| matmul/debug | llvm | 9.20 | 10.01 | 73.33 | 4.6 | | | |
| matmul/debug | zllvm | 7.73 | 8.50 | 54.31 | 4.5 | -14.62% [-15.52, -13.46] faster | -25.88% [-26.00, -25.57] faster | -1.31% [-1.70, 1.36] noise |
| matmul/release | llvm | 26.82 | 27.18 | 238.80 | 6.5 | | | |
| matmul/release | zllvm | 19.50 | 21.24 | 157.12 | 6.1 | -26.08% [-28.36, -25.99] faster | -34.19% [-34.33, -34.10] faster | -6.16% [-7.11, -5.53] faster |
| sort/debug | llvm | 10.36 | 10.46 | 85.85 | 4.8 | | | |
| sort/debug | zllvm | 8.99 | 9.31 | 68.27 | 4.8 | -12.28% [-14.13, -9.68] faster | -20.36% [-20.83, -20.22] faster | 0.98% [-1.27, 1.68] noise |
| sort/release | llvm | 39.80 | 42.84 | 352.07 | 7.2 | | | |
| sort/release | zllvm | 32.87 | 35.23 | 268.78 | 6.8 | -20.41% [-23.29, -16.35] faster | -23.65% [-23.68, -23.62] faster | -6.09% [-8.28, -5.19] faster |
| hashmap/debug | llvm | 10.31 | 11.95 | 81.29 | 4.8 | | | |
| hashmap/debug | zllvm | 8.95 | 9.66 | 63.61 | 4.8 | -12.15% [-13.89, -10.82] faster | -21.73% [-22.36, -21.59] faster | -0.96% [-1.62, 0.33] noise |
| hashmap/release | llvm | 34.95 | 36.19 | 297.63 | 7.2 | | | |
| hashmap/release | zllvm | 27.93 | 29.16 | 214.77 | 6.8 | -21.06% [-22.64, -19.44] faster | -27.82% [-27.89, -27.77] faster | -6.09% [-7.84, -4.14] faster |
| containers/debug | llvm | 64.34 | 74.11 | 752.71 | 16.9 | | | |
| containers/debug | zllvm | 65.51 | 75.65 | 776.23 | 20.0 | 4.73% [0.37, 5.39] slower | 3.10% [3.09, 3.27] slower | 18.07% [17.70, 19.37] slower |
| containers/release | llvm | 217.74 | 254.29 | 1968.26 | 17.8 | | | |
| containers/release | zllvm | 202.23 | 221.23 | 1882.70 | 18.0 | -4.29% [-12.24, -3.24] faster | -4.35% [-4.42, -4.29] faster | -0.09% [-1.11, 2.93] noise |
| blake3/debug | llvm | 331.03 | 404.62 | 4170.40 | 23.5 | | | |
| blake3/debug | zllvm | 339.18 | 346.44 | 4162.94 | 24.0 | -0.99% [-5.85, 2.46] noise | -0.18% [-0.20, -0.16] faster | 1.95% [-3.33, 2.98] noise |
| blake3/release | llvm | 253.40 | 255.74 | 2825.49 | 9.8 | | | |
| blake3/release | zllvm | 209.97 | 220.73 | 2407.50 | 9.3 | -15.35% [-17.23, -13.65] faster | -14.78% [-14.85, -14.73] faster | -4.98% [-6.18, -2.44] faster |

## Stages of this build, instr

Millions of instructions retired, p50. `process` is launch, dynamic linking and exit; `emit` is code generation and object writing.

| case | read | parse | verify | target | optimize | emit | cleanup | write | process |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| empty/debug | 0.26 | 0.96 | 0.02 | 0.74 | 0.01 | 2.37 | 0.06 | 0.71 | 28.94 |
| empty/release | 0.26 | 0.97 | 0.02 | 0.74 | 1.14 | 4.90 | 0.06 | 0.70 | 28.93 |
| int_arith/debug | 0.28 | 11.63 | 3.15 | 0.63 | 0.01 | 37.37 | 1.16 | 0.75 | 28.99 |
| int_arith/release | 0.28 | 6.69 | 2.66 | 0.63 | 226.15 | 179.85 | 0.76 | 0.75 | 28.88 |
| fp_arith/debug | 0.28 | 10.01 | 2.63 | 0.63 | 0.01 | 33.02 | 1.00 | 0.84 | 29.02 |
| fp_arith/release | 0.28 | 5.94 | 2.26 | 0.63 | 139.56 | 119.41 | 0.67 | 0.75 | 28.94 |
| abi/debug | 0.56 | 26.47 | 7.23 | 1.26 | 0.01 | 89.70 | 2.53 | 1.52 | 57.95 |
| abi/release | 0.55 | 14.41 | 6.37 | 1.27 | 464.62 | 495.01 | 1.99 | 1.60 | 57.96 |
| control_flow/debug | 0.28 | 11.09 | 2.89 | 0.62 | 0.01 | 38.97 | 1.18 | 0.75 | 29.13 |
| control_flow/release | 0.28 | 6.26 | 2.44 | 0.63 | 196.78 | 145.12 | 0.88 | 0.75 | 28.92 |
| memory/debug | 0.29 | 18.93 | 5.22 | 0.63 | 0.01 | 59.17 | 1.85 | 0.76 | 28.91 |
| memory/release | 0.28 | 10.97 | 4.90 | 0.63 | 832.47 | 366.77 | 1.55 | 0.91 | 28.94 |
| link/debug | 0.54 | 8.42 | 1.46 | 1.26 | 0.02 | 27.97 | 0.94 | 1.56 | 57.91 |
| link/release | 0.54 | 5.22 | 1.57 | 1.27 | 59.89 | 59.58 | 0.69 | 1.43 | 57.94 |
| cxx/debug | 0.80 | 170.66 | 47.11 | 0.62 | 0.01 | 485.82 | 14.94 | 1.31 | 29.06 |
| cxx/release | 0.51 | 69.98 | 40.64 | 0.63 | 1312.42 | 510.57 | 2.87 | 0.78 | 29.02 |
| threads/debug | 0.27 | 5.59 | 1.10 | 0.64 | 0.01 | 17.05 | 0.63 | 0.82 | 29.01 |
| threads/release | 0.27 | 3.37 | 1.18 | 0.63 | 47.85 | 51.99 | 0.45 | 0.75 | 28.84 |
| vec/debug | 0.28 | 13.33 | 3.32 | 0.62 | 0.01 | 48.77 | 1.42 | 0.75 | 28.99 |
| vec/release | 0.28 | 9.64 | 4.19 | 0.63 | 331.03 | 384.26 | 1.46 | 0.84 | 29.03 |
| errors/debug | 0.28 | 6.58 | 1.35 | 0.63 | 0.01 | 18.88 | 0.68 | 0.93 | 28.92 |
| errors/release | 0.27 | 3.84 | 1.33 | 0.64 | 43.73 | 49.73 | 0.43 | 0.74 | 29.05 |
| nbody/debug | 0.28 | 6.52 | 1.44 | 0.63 | 0.01 | 20.88 | 0.71 | 0.84 | 29.12 |
| nbody/release | 0.27 | 4.21 | 1.45 | 0.64 | 132.96 | 103.32 | 0.59 | 0.74 | 29.10 |
| perm/debug | 0.27 | 3.80 | 0.68 | 0.63 | 0.01 | 12.87 | 0.48 | 0.73 | 29.13 |
| perm/release | 0.27 | 2.61 | 0.84 | 0.64 | 50.49 | 59.79 | 0.44 | 0.72 | 28.99 |
| mandel/debug | 0.29 | 3.87 | 0.64 | 0.63 | 0.01 | 13.08 | 0.45 | 0.76 | 29.02 |
| mandel/release | 0.27 | 2.63 | 0.80 | 0.63 | 21.51 | 25.53 | 0.29 | 0.71 | 28.95 |
| sha256/debug | 0.28 | 7.68 | 1.77 | 0.63 | 0.01 | 23.01 | 0.81 | 0.86 | 29.00 |
| sha256/release | 0.28 | 4.70 | 1.69 | 0.63 | 207.13 | 101.34 | 0.74 | 0.76 | 28.97 |
| lz/debug | 0.28 | 7.62 | 1.69 | 0.63 | 0.01 | 21.48 | 0.81 | 0.90 | 29.09 |
| lz/release | 0.27 | 4.60 | 1.70 | 0.64 | 82.93 | 58.70 | 0.54 | 0.71 | 28.95 |
| interp/debug | 0.27 | 5.40 | 1.07 | 0.64 | 0.01 | 16.54 | 0.60 | 0.85 | 28.96 |
| interp/release | 0.27 | 3.55 | 1.14 | 0.64 | 30.25 | 28.47 | 0.40 | 0.72 | 28.99 |
| matmul/debug | 0.27 | 5.04 | 1.04 | 0.64 | 0.01 | 17.11 | 0.59 | 0.90 | 29.02 |
| matmul/release | 0.27 | 3.21 | 1.09 | 0.65 | 61.89 | 59.87 | 0.45 | 0.71 | 29.04 |
| sort/debug | 0.28 | 8.38 | 2.12 | 0.63 | 0.01 | 26.14 | 0.87 | 0.83 | 29.01 |
| sort/release | 0.27 | 5.05 | 2.08 | 0.64 | 119.32 | 110.92 | 0.65 | 0.72 | 28.91 |
| hashmap/debug | 0.28 | 7.63 | 1.83 | 0.63 | 0.01 | 22.58 | 0.78 | 0.82 | 29.00 |
| hashmap/release | 0.27 | 4.72 | 1.79 | 0.63 | 100.97 | 76.11 | 0.54 | 0.72 | 28.92 |
| containers/debug | 0.85 | 177.13 | 49.11 | 0.61 | 0.01 | 501.89 | 15.50 | 1.39 | 29.32 |
| containers/release | 0.52 | 71.31 | 42.45 | 0.63 | 1241.65 | 491.75 | 2.95 | 0.79 | 29.13 |
| blake3/debug | 1.77 | 319.32 | 94.69 | 3.17 | 0.03 | 3557.90 | 35.70 | 4.21 | 145.57 |
| blake3/release | 1.44 | 29.83 | 12.92 | 3.17 | 1241.71 | 965.81 | 3.72 | 3.87 | 145.07 |

## Stages of this build, wall

Milliseconds, p50. `process` is launch, dynamic linking and exit; `emit` is code generation and object writing.

| case | read | parse | verify | target | optimize | emit | cleanup | write | process |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| empty/debug | 0.08 | 0.14 | 0.00 | 0.10 | 0.00 | 0.33 | 0.02 | 0.15 | 4.38 |
| empty/release | 0.07 | 0.13 | 0.00 | 0.10 | 0.19 | 0.65 | 0.01 | 0.15 | 4.36 |
| int_arith/debug | 0.09 | 1.04 | 0.23 | 0.09 | 0.00 | 3.78 | 0.14 | 0.22 | 4.45 |
| int_arith/release | 0.10 | 0.61 | 0.24 | 0.09 | 18.18 | 14.47 | 0.12 | 0.26 | 4.87 |
| fp_arith/debug | 0.09 | 0.94 | 0.19 | 0.09 | 0.00 | 3.39 | 0.12 | 0.21 | 4.81 |
| fp_arith/release | 0.08 | 0.56 | 0.22 | 0.09 | 13.28 | 10.90 | 0.11 | 0.24 | 4.96 |
| abi/debug | 0.18 | 2.37 | 0.54 | 0.18 | 0.00 | 9.29 | 0.32 | 0.45 | 9.33 |
| abi/release | 0.19 | 1.37 | 0.60 | 0.19 | 39.86 | 39.76 | 0.32 | 0.52 | 9.68 |
| control_flow/debug | 0.08 | 1.03 | 0.22 | 0.09 | 0.00 | 3.89 | 0.14 | 0.19 | 4.50 |
| control_flow/release | 0.10 | 0.58 | 0.24 | 0.09 | 20.56 | 14.89 | 0.15 | 0.26 | 4.96 |
| memory/debug | 0.10 | 1.66 | 0.41 | 0.10 | 0.00 | 5.75 | 0.21 | 0.22 | 4.91 |
| memory/release | 0.08 | 0.96 | 0.45 | 0.09 | 66.62 | 31.15 | 0.26 | 0.30 | 5.11 |
| link/debug | 0.17 | 1.02 | 0.12 | 0.18 | 0.00 | 3.49 | 0.15 | 0.36 | 8.77 |
| link/release | 0.16 | 0.66 | 0.20 | 0.18 | 7.63 | 7.30 | 0.14 | 0.44 | 9.10 |
| cxx/debug | 0.20 | 13.08 | 3.92 | 0.13 | 0.00 | 40.12 | 1.50 | 0.37 | 4.99 |
| cxx/release | 0.14 | 5.29 | 3.30 | 0.11 | 134.00 | 48.94 | 0.45 | 0.28 | 5.04 |
| threads/debug | 0.09 | 0.64 | 0.09 | 0.10 | 0.00 | 2.05 | 0.09 | 0.18 | 4.57 |
| threads/release | 0.10 | 0.40 | 0.14 | 0.10 | 6.00 | 6.04 | 0.09 | 0.24 | 4.83 |
| vec/debug | 0.10 | 1.22 | 0.26 | 0.09 | 0.00 | 4.70 | 0.17 | 0.22 | 4.85 |
| vec/release | 0.11 | 0.85 | 0.39 | 0.10 | 28.56 | 28.58 | 0.22 | 0.28 | 5.01 |
| errors/debug | 0.09 | 0.73 | 0.11 | 0.10 | 0.00 | 2.35 | 0.11 | 0.24 | 4.42 |
| errors/release | 0.09 | 0.44 | 0.15 | 0.10 | 5.60 | 5.91 | 0.09 | 0.23 | 4.84 |
| nbody/debug | 0.08 | 0.70 | 0.11 | 0.09 | 0.00 | 2.28 | 0.10 | 0.20 | 4.64 |
| nbody/release | 0.08 | 0.47 | 0.16 | 0.10 | 12.45 | 8.92 | 0.10 | 0.27 | 4.81 |
| perm/debug | 0.09 | 0.45 | 0.06 | 0.09 | 0.00 | 1.67 | 0.08 | 0.16 | 4.43 |
| perm/release | 0.08 | 0.33 | 0.11 | 0.10 | 7.02 | 7.21 | 0.09 | 0.25 | 5.08 |
| mandel/debug | 0.10 | 0.48 | 0.05 | 0.09 | 0.00 | 1.74 | 0.07 | 0.18 | 4.48 |
| mandel/release | 0.08 | 0.32 | 0.10 | 0.09 | 3.28 | 3.40 | 0.06 | 0.20 | 4.81 |
| sha256/debug | 0.08 | 0.79 | 0.13 | 0.09 | 0.00 | 2.55 | 0.11 | 0.21 | 4.61 |
| sha256/release | 0.09 | 0.49 | 0.17 | 0.09 | 18.98 | 10.25 | 0.12 | 0.23 | 4.93 |
| lz/debug | 0.09 | 0.80 | 0.14 | 0.11 | 0.00 | 2.52 | 0.12 | 0.20 | 4.78 |
| lz/release | 0.10 | 0.47 | 0.18 | 0.09 | 10.76 | 6.87 | 0.10 | 0.26 | 4.89 |
| interp/debug | 0.07 | 0.61 | 0.09 | 0.09 | 0.00 | 2.02 | 0.09 | 0.22 | 4.58 |
| interp/release | 0.09 | 0.39 | 0.14 | 0.09 | 4.07 | 3.73 | 0.07 | 0.24 | 4.77 |
| matmul/debug | 0.08 | 0.56 | 0.08 | 0.10 | 0.00 | 2.05 | 0.08 | 0.19 | 4.33 |
| matmul/release | 0.08 | 0.37 | 0.13 | 0.10 | 7.36 | 6.57 | 0.09 | 0.23 | 4.82 |
| sort/debug | 0.10 | 0.84 | 0.17 | 0.10 | 0.00 | 2.76 | 0.11 | 0.22 | 4.65 |
| sort/release | 0.08 | 0.50 | 0.21 | 0.09 | 14.99 | 11.80 | 0.12 | 0.28 | 5.00 |
| hashmap/debug | 0.09 | 0.78 | 0.14 | 0.09 | 0.00 | 2.63 | 0.11 | 0.20 | 4.63 |
| hashmap/release | 0.11 | 0.50 | 0.19 | 0.09 | 12.74 | 8.61 | 0.10 | 0.25 | 4.94 |
| containers/debug | 0.19 | 13.40 | 4.15 | 0.12 | 0.00 | 41.65 | 1.61 | 0.34 | 5.02 |
| containers/release | 0.15 | 5.36 | 3.30 | 0.11 | 129.24 | 49.86 | 0.47 | 0.27 | 5.10 |
| blake3/debug | 0.53 | 24.57 | 8.09 | 0.56 | 0.01 | 266.50 | 3.56 | 1.12 | 23.40 |
| blake3/release | 0.50 | 2.80 | 1.21 | 0.47 | 102.73 | 81.22 | 0.69 | 1.27 | 25.00 |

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

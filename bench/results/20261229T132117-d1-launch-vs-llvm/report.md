# Benchmark run 20261229T132117

`tools/bench.zig`, 7 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: startup,compile,stages.
Commit `cfa141898f2d8082ab8dabec0e627c1060670900`; hashes, host and samples are in `raw.json`. Load 8.0 at the start, 8.0 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `llvm`

Geometric mean over the cases of (median of the side / median of `llvm`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| startup debug | zllvm | wall | 0.822 | 1 | 0 | 0 |
| startup debug | zllvm | instructions | 0.636 | 1 | 0 | 0 |
| startup debug | zllvm | peak memory | 0.984 | 0 | 1 | 0 |
| startup release | zllvm | wall | 0.464 | 1 | 0 | 0 |
| startup release | zllvm | instructions | 0.312 | 1 | 0 | 0 |
| startup release | zllvm | peak memory | 0.954 | 1 | 0 | 0 |
| compile debug | zllvm | wall | 0.894 | 18 | 3 | 0 |
| compile debug | zllvm | instructions | 0.817 | 19 | 0 | 2 |
| compile debug | zllvm | peak memory | 1.052 | 0 | 1 | 20 |
| compile release | zllvm | wall | 0.793 | 20 | 1 | 0 |
| compile release | zllvm | instructions | 0.737 | 21 | 0 | 0 |
| compile release | zllvm | peak memory | 0.995 | 11 | 8 | 2 |

## startup

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| empty/debug | llvm | 7.12 | 7.69 | 53.52 | 2.9 | | | |
| empty/debug | zllvm | 5.85 | 6.21 | 34.05 | 2.8 | -18.57% [-20.24, -15.58] faster | -36.28% [-36.39, -36.12] faster | 0.54% [-2.20, 1.09] noise |
| empty/release | llvm | 12.63 | 12.92 | 120.61 | 3.4 | | | |
| empty/release | zllvm | 5.87 | 6.41 | 37.66 | 3.2 | -53.53% [-54.40, -53.07] faster | -68.74% [-68.85, -68.68] faster | -4.63% [-5.53, -3.77] faster |

## compile

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| int_arith/debug | llvm | 11.47 | 12.22 | 100.54 | 5.1 | | | |
| int_arith/debug | zllvm | 10.11 | 10.67 | 84.09 | 5.3 | -11.89% [-12.42, -10.45] faster | -16.28% [-16.39, -16.24] faster | 3.67% [0.60, 4.31] slower |
| int_arith/release | llvm | 47.16 | 49.52 | 531.33 | 7.1 | | | |
| int_arith/release | zllvm | 39.32 | 42.33 | 448.40 | 7.1 | -15.47% [-17.20, -14.77] faster | -15.62% [-15.66, -15.56] faster | -0.88% [-1.09, 0.89] noise |
| fp_arith/debug | llvm | 11.47 | 11.62 | 94.76 | 5.0 | | | |
| fp_arith/debug | zllvm | 10.21 | 10.63 | 77.73 | 5.1 | -11.00% [-11.28, -8.03] faster | -17.70% [-18.05, -17.63] faster | 3.77% [2.49, 4.70] slower |
| fp_arith/release | llvm | 38.48 | 40.94 | 381.62 | 6.9 | | | |
| fp_arith/release | zllvm | 30.92 | 33.37 | 298.94 | 6.9 | -19.27% [-19.61, -16.11] faster | -21.64% [-21.72, -21.60] faster | 0.23% [-3.13, 1.37] noise |
| abi/debug | llvm | 26.00 | 26.28 | 219.94 | 5.6 | | | |
| abi/debug | zllvm | 23.16 | 23.83 | 188.09 | 5.8 | -10.24% [-11.60, -9.21] faster | -14.58% [-14.67, -14.22] faster | 3.34% [1.65, 4.72] slower |
| abi/release | llvm | 109.57 | 117.76 | 1210.81 | 8.3 | | | |
| abi/release | zllvm | 95.17 | 100.77 | 1045.71 | 8.3 | -13.68% [-15.37, -11.07] faster | -13.62% [-13.66, -13.61] faster | -0.56% [-1.33, 5.13] noise |
| control_flow/debug | llvm | 11.76 | 12.06 | 101.50 | 5.1 | | | |
| control_flow/debug | zllvm | 10.65 | 11.24 | 85.01 | 5.3 | -9.48% [-11.32, -6.75] faster | -16.25% [-16.42, -15.96] faster | 4.32% [4.27, 5.25] slower |
| control_flow/release | llvm | 49.23 | 52.51 | 465.19 | 8.3 | | | |
| control_flow/release | zllvm | 42.14 | 44.63 | 382.82 | 8.3 | -14.62% [-15.17, -13.53] faster | -17.71% [-17.74, -17.64] faster | -0.19% [-1.13, 0.76] noise |
| memory/debug | llvm | 14.65 | 15.32 | 130.79 | 6.3 | | | |
| memory/debug | zllvm | 13.44 | 13.64 | 116.32 | 6.5 | -10.64% [-10.84, -6.65] faster | -11.11% [-11.15, -10.95] faster | 2.97% [2.23, 4.82] slower |
| memory/release | llvm | 114.72 | 120.27 | 1327.13 | 11.2 | | | |
| memory/release | zllvm | 104.52 | 111.48 | 1245.59 | 11.4 | -6.98% [-8.06, -6.47] faster | -6.64% [-6.84, -4.95] faster | 1.25% [-0.14, 3.65] noise |
| link/debug | llvm | 17.43 | 18.44 | 137.88 | 4.5 | | | |
| link/debug | zllvm | 14.89 | 15.75 | 100.58 | 4.7 | -16.11% [-20.34, -8.43] faster | -27.03% [-27.20, -26.97] faster | 3.45% [1.36, 4.50] slower |
| link/release | llvm | 40.96 | 41.24 | 353.69 | 6.3 | | | |
| link/release | zllvm | 26.40 | 28.14 | 188.89 | 6.2 | -34.81% [-35.72, -34.33] faster | -46.61% [-46.66, -46.60] faster | -1.01% [-1.74, -0.50] faster |
| cxx/debug | llvm | 64.87 | 67.92 | 729.09 | 16.9 | | | |
| cxx/debug | zllvm | 65.73 | 68.92 | 752.84 | 20.2 | 4.04% [-3.58, 6.09] noise | 3.29% [3.09, 3.33] slower | 19.91% [19.68, 20.63] slower |
| cxx/release | llvm | 214.72 | 240.63 | 2055.63 | 17.7 | | | |
| cxx/release | zllvm | 201.03 | 231.15 | 1971.09 | 18.5 | -3.56% [-10.77, -2.40] faster | -4.11% [-4.21, -4.07] faster | 3.88% [3.27, 6.51] slower |
| threads/debug | llvm | 9.61 | 9.99 | 73.87 | 4.6 | | | |
| threads/debug | zllvm | 8.24 | 9.45 | 55.39 | 4.7 | -10.79% [-17.55, -9.05] faster | -24.92% [-25.14, -24.70] faster | 2.72% [2.01, 2.76] slower |
| threads/release | llvm | 25.47 | 26.17 | 218.45 | 6.3 | | | |
| threads/release | zllvm | 17.97 | 18.42 | 135.99 | 6.2 | -29.09% [-31.30, -27.95] faster | -37.75% [-37.80, -37.73] faster | -1.25% [-2.49, -0.75] faster |
| vec/debug | llvm | 12.66 | 14.08 | 114.03 | 5.5 | | | |
| vec/debug | zllvm | 11.62 | 12.06 | 97.95 | 5.7 | -9.21% [-13.19, -8.17] faster | -14.20% [-14.27, -13.99] faster | 3.43% [1.68, 4.86] slower |
| vec/release | llvm | 76.17 | 78.29 | 845.23 | 10.0 | | | |
| vec/release | zllvm | 65.78 | 70.32 | 761.99 | 10.0 | -11.18% [-14.66, -10.40] faster | -9.88% [-9.92, -9.78] faster | -0.95% [-2.13, -0.78] faster |
| errors/debug | llvm | 9.87 | 10.17 | 76.94 | 4.6 | | | |
| errors/debug | zllvm | 8.52 | 8.99 | 58.52 | 4.8 | -11.82% [-16.08, -11.22] faster | -23.88% [-24.10, -23.45] faster | 4.11% [3.00, 7.99] slower |
| errors/release | llvm | 24.84 | 25.30 | 212.69 | 6.2 | | | |
| errors/release | zllvm | 17.49 | 18.17 | 130.10 | 6.2 | -29.57% [-30.89, -29.12] faster | -38.84% [-38.89, -38.80] faster | -0.25% [-1.75, 0.50] noise |
| nbody/debug | llvm | 9.73 | 10.51 | 78.37 | 4.7 | | | |
| nbody/debug | zllvm | 8.61 | 8.94 | 60.48 | 4.8 | -12.02% [-14.15, -10.59] faster | -22.84% [-22.86, -22.65] faster | 2.01% [-1.28, 5.03] noise |
| nbody/release | llvm | 34.95 | 36.89 | 356.51 | 7.1 | | | |
| nbody/release | zllvm | 27.83 | 28.52 | 273.37 | 7.0 | -21.81% [-24.15, -18.70] faster | -23.31% [-23.40, -23.23] faster | -2.21% [-3.08, -1.33] faster |
| perm/debug | llvm | 8.81 | 9.10 | 67.25 | 4.4 | | | |
| perm/debug | zllvm | 7.54 | 7.74 | 48.60 | 4.6 | -15.24% [-18.12, -13.44] faster | -27.59% [-28.09, -27.29] faster | 4.64% [3.15, 6.47] slower |
| perm/release | llvm | 26.50 | 27.39 | 227.71 | 6.4 | | | |
| perm/release | zllvm | 19.72 | 20.41 | 145.36 | 6.3 | -25.52% [-27.74, -23.46] faster | -36.21% [-36.29, -36.16] faster | -2.43% [-4.13, -1.95] faster |
| mandel/debug | llvm | 8.67 | 9.22 | 67.59 | 4.3 | | | |
| mandel/debug | zllvm | 7.74 | 7.86 | 48.89 | 4.5 | -14.05% [-14.42, -10.17] faster | -27.82% [-28.00, -27.33] faster | 4.69% [2.79, 5.78] slower |
| mandel/release | llvm | 19.10 | 20.11 | 164.12 | 5.6 | | | |
| mandel/release | zllvm | 12.09 | 12.77 | 81.68 | 5.5 | -36.41% [-37.96, -34.58] faster | -50.30% [-50.34, -50.06] faster | -2.23% [-3.06, -1.40] faster |
| sha256/debug | llvm | 10.08 | 11.44 | 81.95 | 4.9 | | | |
| sha256/debug | zllvm | 8.79 | 9.71 | 64.20 | 5.0 | -13.12% [-16.11, -11.62] faster | -21.63% [-21.68, -21.41] faster | 4.15% [3.19, 4.65] slower |
| sha256/release | llvm | 43.03 | 52.43 | 429.40 | 7.5 | | | |
| sha256/release | zllvm | 36.04 | 41.97 | 346.87 | 7.6 | -17.09% [-17.92, -15.15] faster | -19.24% [-19.30, -19.17] faster | 0.41% [-0.00, 0.83] noise |
| lz/debug | llvm | 10.29 | 10.52 | 80.16 | 4.8 | | | |
| lz/debug | zllvm | 8.62 | 10.46 | 62.54 | 5.0 | -14.71% [-15.98, -11.43] faster | -22.06% [-22.24, -21.91] faster | 3.93% [1.90, 4.95] slower |
| lz/release | llvm | 31.16 | 31.89 | 262.05 | 6.9 | | | |
| lz/release | zllvm | 24.31 | 25.07 | 179.58 | 6.8 | -21.94% [-22.93, -21.65] faster | -31.48% [-31.51, -31.40] faster | -1.37% [-2.91, -0.23] faster |
| interp/debug | llvm | 9.30 | 10.16 | 72.67 | 4.7 | | | |
| interp/debug | zllvm | 8.00 | 8.45 | 54.60 | 4.8 | -14.23% [-18.50, -10.44] faster | -25.08% [-25.29, -24.61] faster | 2.01% [1.33, 4.70] slower |
| interp/release | llvm | 20.78 | 22.04 | 177.25 | 6.1 | | | |
| interp/release | zllvm | 13.52 | 14.02 | 94.76 | 6.0 | -33.81% [-36.34, -32.35] faster | -46.54% [-46.60, -46.46] faster | -3.29% [-4.25, -2.56] faster |
| matmul/debug | llvm | 9.16 | 9.41 | 73.01 | 4.6 | | | |
| matmul/debug | zllvm | 7.95 | 8.53 | 54.64 | 4.8 | -11.90% [-17.70, -9.76] faster | -25.18% [-25.39, -25.01] faster | 4.08% [3.05, 6.55] slower |
| matmul/release | llvm | 26.69 | 27.20 | 238.79 | 6.5 | | | |
| matmul/release | zllvm | 19.73 | 20.54 | 157.50 | 6.3 | -26.76% [-27.68, -23.67] faster | -34.03% [-34.08, -33.98] faster | -2.87% [-3.13, -2.12] faster |
| sort/debug | llvm | 10.19 | 10.34 | 85.69 | 4.7 | | | |
| sort/debug | zllvm | 8.81 | 9.14 | 68.33 | 5.0 | -13.52% [-14.89, -12.41] faster | -20.17% [-20.39, -19.99] faster | 4.95% [2.95, 7.02] slower |
| sort/release | llvm | 39.06 | 40.53 | 351.76 | 7.2 | | | |
| sort/release | zllvm | 31.89 | 33.04 | 269.29 | 7.1 | -17.74% [-18.60, -16.13] faster | -23.44% [-23.49, -23.38] faster | -0.66% [-1.54, -0.65] faster |
| hashmap/debug | llvm | 10.16 | 10.53 | 81.30 | 4.8 | | | |
| hashmap/debug | zllvm | 8.65 | 10.25 | 63.84 | 5.0 | -13.55% [-16.60, -12.05] faster | -21.55% [-21.65, -21.38] faster | 3.90% [3.56, 5.92] slower |
| hashmap/release | llvm | 34.75 | 36.45 | 297.89 | 7.2 | | | |
| hashmap/release | zllvm | 27.53 | 35.93 | 215.18 | 7.1 | -21.20% [-22.59, -18.16] faster | -27.73% [-27.78, -27.66] faster | -1.09% [-4.03, -0.00] faster |
| containers/debug | llvm | 63.42 | 71.21 | 753.15 | 17.0 | | | |
| containers/debug | zllvm | 66.58 | 72.61 | 777.89 | 20.4 | 3.11% [-0.52, 5.35] noise | 3.28% [3.19, 3.39] slower | 20.68% [19.52, 21.30] slower |
| containers/release | llvm | 203.94 | 222.68 | 1969.31 | 17.8 | | | |
| containers/release | zllvm | 198.47 | 207.50 | 1882.51 | 18.5 | -5.50% [-10.43, 1.44] noise | -4.42% [-4.49, -4.36] faster | 4.05% [3.12, 4.88] slower |
| blake3/debug | llvm | 339.02 | 355.18 | 4169.99 | 23.4 | | | |
| blake3/debug | zllvm | 330.16 | 343.63 | 4164.12 | 24.3 | -0.59% [-5.14, 0.20] noise | -0.15% [-0.17, -0.10] faster | 4.01% [3.47, 8.45] slower |
| blake3/release | llvm | 248.07 | 256.59 | 2825.15 | 9.7 | | | |
| blake3/release | zllvm | 217.60 | 228.55 | 2410.71 | 9.8 | -12.13% [-14.22, -9.77] faster | -14.68% [-14.75, -14.62] faster | 0.48% [0.00, 3.36] noise |

## Stages of this build, instr

Millions of instructions retired, p50. `process` is launch, dynamic linking and exit; `emit` is code generation and object writing.

| case | read | parse | verify | target | optimize | emit | cleanup | write | process |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| empty/debug | 0.26 | 0.94 | 0.02 | 0.77 | 0.01 | 2.37 | 0.07 | 0.71 | 29.16 |
| empty/release | 0.26 | 0.94 | 0.02 | 0.77 | 1.21 | 4.89 | 0.07 | 0.70 | 29.00 |
| int_arith/debug | 0.28 | 11.64 | 3.15 | 0.66 | 0.01 | 37.46 | 1.22 | 0.71 | 29.06 |
| int_arith/release | 0.28 | 6.71 | 2.64 | 0.68 | 227.54 | 180.24 | 0.80 | 0.74 | 29.01 |
| fp_arith/debug | 0.28 | 10.09 | 2.63 | 0.66 | 0.01 | 33.23 | 1.06 | 0.81 | 29.13 |
| fp_arith/release | 0.28 | 5.97 | 2.24 | 0.68 | 140.12 | 119.58 | 0.72 | 0.74 | 29.10 |
| abi/debug | 0.57 | 26.70 | 7.27 | 1.31 | 0.01 | 90.04 | 2.68 | 1.46 | 58.11 |
| abi/release | 0.56 | 14.49 | 6.35 | 1.35 | 466.25 | 495.63 | 2.10 | 1.52 | 58.15 |
| control_flow/debug | 0.28 | 11.19 | 2.89 | 0.65 | 0.01 | 39.12 | 1.25 | 0.73 | 28.99 |
| control_flow/release | 0.29 | 6.28 | 2.42 | 0.67 | 197.35 | 145.20 | 0.93 | 0.73 | 29.00 |
| memory/debug | 0.29 | 19.04 | 5.28 | 0.66 | 0.01 | 59.34 | 1.92 | 0.72 | 29.04 |
| memory/release | 0.28 | 11.02 | 4.86 | 0.66 | 831.36 | 367.24 | 1.62 | 0.74 | 28.98 |
| link/debug | 0.54 | 8.47 | 1.47 | 1.32 | 0.03 | 28.37 | 1.02 | 1.50 | 58.04 |
| link/release | 0.54 | 5.22 | 1.55 | 1.33 | 60.72 | 59.66 | 0.78 | 1.41 | 57.92 |
| cxx/debug | 0.80 | 172.02 | 47.47 | 0.64 | 0.01 | 486.48 | 15.08 | 1.35 | 29.18 |
| cxx/release | 0.50 | 70.32 | 40.64 | 0.65 | 1315.11 | 510.94 | 2.93 | 0.73 | 29.10 |
| threads/debug | 0.27 | 5.65 | 1.12 | 0.66 | 0.01 | 17.26 | 0.69 | 0.80 | 29.08 |
| threads/release | 0.27 | 3.40 | 1.17 | 0.66 | 48.26 | 52.01 | 0.50 | 0.72 | 28.98 |
| vec/debug | 0.28 | 13.47 | 3.32 | 0.65 | 0.01 | 48.94 | 1.48 | 0.74 | 29.00 |
| vec/release | 0.28 | 9.68 | 4.17 | 0.67 | 332.33 | 384.33 | 1.51 | 0.81 | 29.18 |
| errors/debug | 0.28 | 6.66 | 1.35 | 0.66 | 0.01 | 19.12 | 0.73 | 0.87 | 29.04 |
| errors/release | 0.27 | 3.89 | 1.31 | 0.66 | 44.04 | 49.78 | 0.49 | 0.72 | 28.98 |
| nbody/debug | 0.27 | 6.57 | 1.46 | 0.66 | 0.01 | 21.11 | 0.76 | 0.79 | 29.00 |
| nbody/release | 0.27 | 4.21 | 1.45 | 0.67 | 133.37 | 103.36 | 0.64 | 0.77 | 29.00 |
| perm/debug | 0.27 | 3.77 | 0.68 | 0.66 | 0.01 | 12.97 | 0.53 | 0.70 | 29.03 |
| perm/release | 0.27 | 2.59 | 0.82 | 0.67 | 50.95 | 59.92 | 0.48 | 0.71 | 28.99 |
| mandel/debug | 0.29 | 3.86 | 0.65 | 0.68 | 0.01 | 13.23 | 0.49 | 0.72 | 29.00 |
| mandel/release | 0.27 | 2.63 | 0.79 | 0.67 | 21.89 | 25.54 | 0.34 | 0.75 | 29.07 |
| sha256/debug | 0.30 | 7.74 | 1.77 | 0.65 | 0.01 | 23.21 | 0.86 | 0.75 | 29.04 |
| sha256/release | 0.27 | 4.70 | 1.67 | 0.66 | 207.84 | 101.41 | 0.78 | 0.73 | 29.05 |
| lz/debug | 0.30 | 7.68 | 1.70 | 0.66 | 0.01 | 21.57 | 0.86 | 0.75 | 29.03 |
| lz/release | 0.27 | 4.59 | 1.69 | 0.67 | 83.45 | 58.77 | 0.59 | 0.72 | 29.04 |
| interp/debug | 0.27 | 5.40 | 1.08 | 0.67 | 0.01 | 16.77 | 0.65 | 0.79 | 29.09 |
| interp/release | 0.27 | 3.55 | 1.13 | 0.67 | 30.64 | 28.53 | 0.44 | 0.70 | 28.94 |
| matmul/debug | 0.27 | 5.07 | 1.02 | 0.66 | 0.01 | 17.29 | 0.64 | 0.75 | 29.05 |
| matmul/release | 0.27 | 3.23 | 1.08 | 0.68 | 62.38 | 59.87 | 0.49 | 0.72 | 28.92 |
| sort/debug | 0.28 | 8.42 | 2.12 | 0.66 | 0.01 | 26.30 | 0.94 | 0.77 | 29.03 |
| sort/release | 0.27 | 5.07 | 2.05 | 0.67 | 119.90 | 111.17 | 0.70 | 0.72 | 28.96 |
| hashmap/debug | 0.28 | 7.66 | 1.83 | 0.66 | 0.01 | 22.83 | 0.83 | 0.78 | 29.03 |
| hashmap/release | 0.27 | 4.73 | 1.77 | 0.67 | 101.46 | 76.23 | 0.59 | 0.73 | 29.11 |
| containers/debug | 0.84 | 178.35 | 49.89 | 0.64 | 0.01 | 502.52 | 15.63 | 1.48 | 29.23 |
| containers/release | 0.52 | 71.41 | 42.32 | 0.66 | 1245.74 | 491.90 | 3.01 | 0.79 | 29.00 |
| blake3/debug | 1.73 | 319.91 | 95.46 | 3.30 | 0.03 | 3559.08 | 36.03 | 4.17 | 145.42 |
| blake3/release | 1.38 | 29.85 | 12.84 | 3.34 | 1245.58 | 966.71 | 3.95 | 3.82 | 145.19 |

## Stages of this build, wall

Milliseconds, p50. `process` is launch, dynamic linking and exit; `emit` is code generation and object writing.

| case | read | parse | verify | target | optimize | emit | cleanup | write | process |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| empty/debug | 0.09 | 0.14 | 0.00 | 0.11 | 0.00 | 0.34 | 0.02 | 0.16 | 4.52 |
| empty/release | 0.09 | 0.14 | 0.00 | 0.10 | 0.20 | 0.65 | 0.02 | 0.15 | 4.53 |
| int_arith/debug | 0.11 | 1.07 | 0.23 | 0.10 | 0.00 | 3.81 | 0.15 | 0.21 | 4.80 |
| int_arith/release | 0.09 | 0.61 | 0.25 | 0.11 | 19.21 | 14.78 | 0.13 | 0.27 | 5.13 |
| fp_arith/debug | 0.09 | 0.97 | 0.20 | 0.11 | 0.00 | 3.45 | 0.13 | 0.21 | 4.82 |
| fp_arith/release | 0.09 | 0.56 | 0.22 | 0.10 | 13.44 | 11.78 | 0.14 | 0.26 | 4.98 |
| abi/debug | 0.18 | 2.46 | 0.54 | 0.20 | 0.00 | 9.42 | 0.33 | 0.44 | 9.43 |
| abi/release | 0.19 | 1.34 | 0.58 | 0.20 | 40.79 | 40.37 | 0.34 | 0.56 | 9.92 |
| control_flow/debug | 0.12 | 1.04 | 0.22 | 0.10 | 0.00 | 3.96 | 0.15 | 0.21 | 4.76 |
| control_flow/release | 0.11 | 0.61 | 0.24 | 0.10 | 20.91 | 15.53 | 0.16 | 0.24 | 4.92 |
| memory/debug | 0.10 | 1.67 | 0.41 | 0.11 | 0.00 | 5.97 | 0.23 | 0.20 | 4.71 |
| memory/release | 0.09 | 1.03 | 0.45 | 0.10 | 67.43 | 30.35 | 0.26 | 0.27 | 5.12 |
| link/debug | 0.18 | 1.03 | 0.12 | 0.19 | 0.01 | 3.57 | 0.16 | 0.36 | 8.85 |
| link/release | 0.19 | 0.66 | 0.20 | 0.20 | 7.93 | 7.42 | 0.15 | 0.47 | 9.33 |
| cxx/debug | 0.20 | 13.34 | 4.02 | 0.14 | 0.00 | 41.40 | 1.59 | 0.35 | 5.03 |
| cxx/release | 0.14 | 5.36 | 3.26 | 0.13 | 137.54 | 49.54 | 0.51 | 0.29 | 5.15 |
| threads/debug | 0.09 | 0.66 | 0.10 | 0.10 | 0.00 | 2.19 | 0.10 | 0.20 | 4.83 |
| threads/release | 0.08 | 0.40 | 0.15 | 0.09 | 6.14 | 6.00 | 0.10 | 0.22 | 4.82 |
| vec/debug | 0.10 | 1.25 | 0.25 | 0.10 | 0.00 | 4.74 | 0.18 | 0.20 | 4.72 |
| vec/release | 0.11 | 0.89 | 0.41 | 0.10 | 29.63 | 30.38 | 0.25 | 0.27 | 5.15 |
| errors/debug | 0.09 | 0.72 | 0.11 | 0.10 | 0.00 | 2.35 | 0.10 | 0.21 | 4.68 |
| errors/release | 0.09 | 0.43 | 0.15 | 0.09 | 5.84 | 5.97 | 0.10 | 0.27 | 4.92 |
| nbody/debug | 0.10 | 0.73 | 0.12 | 0.10 | 0.00 | 2.38 | 0.10 | 0.19 | 4.74 |
| nbody/release | 0.10 | 0.46 | 0.16 | 0.10 | 12.57 | 8.93 | 0.11 | 0.27 | 4.98 |
| perm/debug | 0.09 | 0.46 | 0.06 | 0.09 | 0.00 | 1.64 | 0.08 | 0.18 | 4.54 |
| perm/release | 0.09 | 0.31 | 0.10 | 0.09 | 7.13 | 7.01 | 0.09 | 0.24 | 4.89 |
| mandel/debug | 0.09 | 0.47 | 0.05 | 0.09 | 0.00 | 1.75 | 0.08 | 0.16 | 4.52 |
| mandel/release | 0.09 | 0.33 | 0.10 | 0.10 | 3.37 | 3.54 | 0.07 | 0.22 | 4.86 |
| sha256/debug | 0.10 | 0.82 | 0.14 | 0.10 | 0.00 | 2.67 | 0.12 | 0.21 | 4.68 |
| sha256/release | 0.09 | 0.49 | 0.18 | 0.10 | 19.32 | 10.38 | 0.14 | 0.25 | 5.02 |
| lz/debug | 0.08 | 0.78 | 0.14 | 0.10 | 0.00 | 2.50 | 0.12 | 0.19 | 4.59 |
| lz/release | 0.08 | 0.48 | 0.18 | 0.09 | 10.77 | 6.80 | 0.11 | 0.25 | 4.85 |
| interp/debug | 0.09 | 0.62 | 0.09 | 0.10 | 0.00 | 2.03 | 0.09 | 0.19 | 4.70 |
| interp/release | 0.08 | 0.39 | 0.13 | 0.10 | 4.07 | 3.62 | 0.08 | 0.22 | 4.74 |
| matmul/debug | 0.08 | 0.56 | 0.08 | 0.09 | 0.00 | 2.06 | 0.09 | 0.20 | 4.50 |
| matmul/release | 0.10 | 0.37 | 0.13 | 0.10 | 7.38 | 6.43 | 0.10 | 0.29 | 4.96 |
| sort/debug | 0.10 | 0.82 | 0.17 | 0.09 | 0.00 | 2.75 | 0.11 | 0.19 | 4.50 |
| sort/release | 0.09 | 0.49 | 0.20 | 0.10 | 14.61 | 11.72 | 0.13 | 0.25 | 4.86 |
| hashmap/debug | 0.10 | 0.76 | 0.14 | 0.10 | 0.00 | 2.60 | 0.11 | 0.20 | 4.84 |
| hashmap/release | 0.10 | 0.49 | 0.19 | 0.09 | 12.82 | 8.63 | 0.12 | 0.24 | 4.96 |
| containers/debug | 0.20 | 13.86 | 4.15 | 0.14 | 0.00 | 42.03 | 1.62 | 0.38 | 5.11 |
| containers/release | 0.14 | 5.43 | 3.36 | 0.12 | 133.65 | 49.77 | 0.46 | 0.29 | 5.27 |
| blake3/debug | 0.54 | 24.58 | 7.89 | 0.60 | 0.01 | 272.78 | 3.71 | 1.29 | 24.45 |
| blake3/release | 0.49 | 2.83 | 1.22 | 0.51 | 103.27 | 80.95 | 0.73 | 1.33 | 24.84 |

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

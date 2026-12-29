# Benchmark run 20261229T131211

`tools/bench.zig`, 5 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: link,run.
Commit `7585f6078fdeaef6f882a801353943f858ea1bc6`; hashes, host and samples are in `raw.json`. Load 9.3 at the start, 9.3 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `llvm`

Geometric mean over the cases of (median of the side / median of `llvm`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| link debug | zllvm | wall | 1.005 | 0 | 19 | 2 |
| link debug | zllvm | instructions | 1.000 | 0 | 19 | 2 |
| link debug | zllvm | peak memory | 1.001 | 0 | 21 | 0 |
| link release | zllvm | wall | 1.003 | 1 | 20 | 0 |
| link release | zllvm | instructions | 1.000 | 0 | 19 | 2 |
| link release | zllvm | peak memory | 1.001 | 0 | 21 | 0 |
| run release | zllvm | wall | 0.995 | 0 | 11 | 0 |
| run release | zllvm | instructions | 1.000 | 0 | 11 | 0 |
| run release | zllvm | peak memory | 0.998 | 5 | 3 | 3 |

## link

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| int_arith/debug | llvm | 22.57 | 23.61 | 313.94 | 23.4 | | | |
| int_arith/debug | zllvm | 22.53 | 23.69 | 313.21 | 23.4 | -0.15% [-7.20, 10.59] noise | -0.31% [-0.47, 0.37] noise | 0.20% [-0.86, 1.15] noise |
| int_arith/release | llvm | 22.45 | 23.32 | 313.34 | 23.3 | | | |
| int_arith/release | zllvm | 21.60 | 24.46 | 313.22 | 23.5 | -2.01% [-9.71, 10.88] noise | -0.04% [-0.11, 0.10] noise | 0.54% [-0.40, 1.08] noise |
| fp_arith/debug | llvm | 21.63 | 30.20 | 313.61 | 23.3 | | | |
| fp_arith/debug | zllvm | 22.10 | 26.10 | 313.24 | 23.4 | -0.93% [-15.11, 3.37] noise | -0.01% [-0.41, 0.32] noise | 0.13% [-1.19, 2.14] noise |
| fp_arith/release | llvm | 21.30 | 21.39 | 313.54 | 23.4 | | | |
| fp_arith/release | zllvm | 21.51 | 23.50 | 313.34 | 23.4 | 0.52% [-2.72, 10.88] noise | -0.04% [-0.25, 0.21] noise | 0.34% [-1.91, 1.80] noise |
| abi/debug | llvm | 22.23 | 22.95 | 315.13 | 23.5 | | | |
| abi/debug | zllvm | 21.65 | 22.25 | 314.11 | 23.5 | -3.25% [-5.66, 1.31] noise | -0.42% [-0.50, 0.03] noise | -0.53% [-0.99, 0.20] noise |
| abi/release | llvm | 21.55 | 22.66 | 314.31 | 23.5 | | | |
| abi/release | zllvm | 22.05 | 22.71 | 314.32 | 23.5 | 2.33% [-3.22, 9.51] noise | -0.01% [-0.13, 0.37] noise | 0.33% [-0.33, 0.87] noise |
| control_flow/debug | llvm | 21.50 | 23.49 | 313.83 | 23.5 | | | |
| control_flow/debug | zllvm | 22.51 | 23.48 | 313.40 | 23.4 | 2.19% [-2.52, 9.55] noise | -0.14% [-0.52, 0.22] noise | -0.20% [-1.14, 0.60] noise |
| control_flow/release | llvm | 21.73 | 21.98 | 313.26 | 23.5 | | | |
| control_flow/release | zllvm | 22.45 | 23.12 | 313.38 | 23.3 | 3.88% [-4.89, 7.16] noise | 0.13% [-0.61, 0.20] noise | -0.66% [-1.00, 0.74] noise |
| memory/debug | llvm | 22.42 | 23.02 | 314.15 | 23.6 | | | |
| memory/debug | zllvm | 22.13 | 22.65 | 314.02 | 23.5 | -3.03% [-4.75, 4.16] noise | -0.10% [-0.28, 0.87] noise | -0.79% [-1.64, 0.87] noise |
| memory/release | llvm | 21.33 | 22.82 | 314.42 | 23.7 | | | |
| memory/release | zllvm | 21.64 | 22.60 | 314.17 | 23.5 | 0.99% [-8.32, 6.49] noise | -0.14% [-0.32, 0.12] noise | -0.73% [-0.99, 0.07] noise |
| link/debug | llvm | 21.87 | 23.90 | 314.66 | 23.4 | | | |
| link/debug | zllvm | 22.14 | 23.27 | 315.04 | 23.6 | 0.93% [-3.13, 2.02] noise | -0.08% [-0.34, 0.62] noise | 0.67% [-1.05, 1.27] noise |
| link/release | llvm | 22.26 | 22.41 | 314.29 | 23.7 | | | |
| link/release | zllvm | 22.65 | 25.20 | 314.19 | 23.4 | 1.02% [-1.73, 16.03] noise | 0.09% [-0.53, 0.54] noise | -0.66% [-1.78, 0.40] noise |
| cxx/debug | llvm | 23.14 | 24.18 | 360.12 | 26.5 | | | |
| cxx/debug | zllvm | 24.05 | 24.46 | 360.38 | 26.5 | 3.90% [-0.34, 6.19] noise | 0.21% [-0.46, 0.53] noise | -0.29% [-1.82, 0.95] noise |
| cxx/release | llvm | 22.98 | 23.29 | 350.14 | 25.8 | | | |
| cxx/release | zllvm | 22.60 | 23.71 | 350.34 | 25.8 | 0.34% [-5.82, 4.26] noise | 0.15% [-0.33, 0.25] noise | 0.12% [-0.55, 1.16] noise |
| threads/debug | llvm | 22.76 | 25.19 | 313.63 | 23.5 | | | |
| threads/debug | zllvm | 22.36 | 22.86 | 313.96 | 23.6 | -3.04% [-12.32, 4.68] noise | 0.19% [-0.35, 0.48] noise | 0.40% [-0.27, 1.94] noise |
| threads/release | llvm | 22.19 | 23.08 | 313.92 | 23.5 | | | |
| threads/release | zllvm | 22.62 | 23.28 | 313.89 | 23.6 | -0.57% [-4.41, 7.74] noise | 0.03% [-1.11, 0.11] noise | 0.67% [-0.86, 1.33] noise |
| vec/debug | llvm | 21.37 | 23.30 | 313.24 | 23.5 | | | |
| vec/debug | zllvm | 22.98 | 23.43 | 313.16 | 23.5 | 5.27% [-2.01, 11.89] noise | -0.03% [-0.91, 0.38] noise | -0.20% [-0.40, 0.47] noise |
| vec/release | llvm | 23.35 | 24.24 | 313.32 | 23.3 | | | |
| vec/release | zllvm | 21.37 | 22.47 | 313.39 | 23.4 | -4.72% [-13.06, -0.19] faster | -0.01% [-0.29, 0.15] noise | 0.40% [-0.60, 1.34] noise |
| errors/debug | llvm | 21.79 | 22.67 | 313.97 | 23.6 | | | |
| errors/debug | zllvm | 22.26 | 23.16 | 314.15 | 23.5 | 0.89% [-0.47, 7.97] noise | 0.06% [-0.15, 1.82] noise | 0.27% [-1.32, 3.58] noise |
| errors/release | llvm | 21.30 | 22.13 | 313.56 | 23.4 | | | |
| errors/release | zllvm | 21.04 | 22.66 | 314.53 | 23.4 | -0.26% [-5.65, 8.04] noise | 0.17% [0.07, 0.34] slower | 0.13% [-0.73, 0.27] noise |
| nbody/debug | llvm | 21.22 | 21.70 | 312.98 | 23.5 | | | |
| nbody/debug | zllvm | 21.61 | 22.86 | 313.66 | 23.5 | 2.02% [0.42, 11.41] slower | 0.29% [0.06, 0.37] slower | 0.40% [-1.52, 1.48] noise |
| nbody/release | llvm | 21.22 | 22.24 | 313.23 | 23.4 | | | |
| nbody/release | zllvm | 20.99 | 22.90 | 313.60 | 23.5 | -0.37% [-6.73, 7.25] noise | 0.11% [-0.27, 0.42] noise | -0.40% [-0.86, 0.60] noise |

## run

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| nbody/release | llvm | 18.57 | 19.02 | 274.62 | 1.3 | | | |
| nbody/release | zllvm | 18.70 | 18.99 | 274.69 | 1.3 | 0.08% [-0.62, 0.96] noise | 0.02% [-0.07, 0.03] noise | -1.20% [-1.20, -1.20] faster |

## link

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| perm/debug | llvm | 21.92 | 22.01 | 312.55 | 23.3 | | | |
| perm/debug | zllvm | 21.85 | 22.54 | 313.12 | 23.5 | 1.56% [-2.26, 2.73] noise | 0.21% [0.03, 0.43] slower | 0.47% [-0.27, 2.08] noise |
| perm/release | llvm | 21.47 | 23.21 | 313.03 | 23.3 | | | |
| perm/release | zllvm | 22.55 | 22.91 | 313.64 | 23.6 | -0.02% [-2.31, 12.63] noise | 0.13% [0.09, 0.34] slower | 0.88% [-0.60, 2.28] noise |

## run

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| perm/release | llvm | 160.41 | 171.36 | 1159.56 | 1.3 | | | |
| perm/release | zllvm | 161.11 | 162.50 | 1159.90 | 1.3 | 1.46% [-7.14, 2.15] noise | 0.02% [-0.03, 0.04] noise | -1.20% [-1.20, -1.20] faster |

## link

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| mandel/debug | llvm | 22.71 | 22.99 | 312.49 | 23.4 | | | |
| mandel/debug | zllvm | 21.31 | 22.75 | 312.68 | 23.3 | -6.96% [-7.47, 9.24] noise | -0.07% [-0.16, 0.76] noise | -0.13% [-0.80, 2.59] noise |
| mandel/release | llvm | 21.73 | 23.36 | 313.06 | 23.3 | | | |
| mandel/release | zllvm | 21.50 | 22.21 | 312.85 | 23.4 | -0.37% [-8.89, 2.37] noise | -0.01% [-0.15, 0.39] noise | 0.47% [-2.05, 0.94] noise |

## run

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| mandel/release | llvm | 87.01 | 91.93 | 472.85 | 1.3 | | | |
| mandel/release | zllvm | 86.50 | 92.65 | 473.01 | 1.3 | 0.17% [-1.49, 1.03] noise | 0.00% [-0.07, 0.23] noise | 1.22% [1.22, 1.22] slower |

## link

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| sha256/debug | llvm | 22.07 | 22.66 | 313.07 | 23.3 | | | |
| sha256/debug | zllvm | 22.30 | 23.99 | 312.98 | 23.4 | -1.72% [-2.85, 9.81] noise | -0.08% [-0.14, 0.54] noise | 0.33% [-2.54, 2.02] noise |
| sha256/release | llvm | 21.56 | 21.81 | 313.42 | 23.3 | | | |
| sha256/release | zllvm | 21.96 | 22.44 | 313.20 | 23.4 | 1.86% [-4.51, 4.33] noise | -0.11% [-0.45, 0.03] noise | 0.67% [-0.60, 0.94] noise |

## run

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| sha256/release | llvm | 128.79 | 149.60 | 2029.18 | 1.5 | | | |
| sha256/release | zllvm | 131.14 | 133.59 | 2029.28 | 1.5 | 0.72% [-13.40, 3.74] noise | 0.01% [-0.01, 0.02] noise | -1.02% [-1.02, -1.02] faster |

## link

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| lz/debug | llvm | 22.15 | 22.84 | 313.33 | 23.4 | | | |
| lz/debug | zllvm | 22.73 | 78.18 | 312.97 | 23.3 | 3.20% [0.94, 301.00] slower | -0.12% [-0.40, 0.03] noise | -1.12% [-4.08, 0.33] noise |
| lz/release | llvm | 21.91 | 35.88 | 313.42 | 23.3 | | | |
| lz/release | zllvm | 22.14 | 23.25 | 312.91 | 23.4 | 1.43% [-40.39, 2.16] noise | -0.00% [-0.37, 0.26] noise | 0.00% [-1.32, 2.46] noise |

## run

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| lz/release | llvm | 152.24 | 155.32 | 870.91 | 53.1 | | | |
| lz/release | zllvm | 150.05 | 156.92 | 871.15 | 53.1 | -0.23% [-1.78, 1.47] noise | 0.03% [-0.00, 0.03] noise | -0.03% [-0.06, -0.03] faster |

## link

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| interp/debug | llvm | 22.52 | 22.89 | 314.90 | 23.4 | | | |
| interp/debug | zllvm | 22.08 | 24.52 | 313.15 | 23.4 | 5.15% [-6.19, 7.60] noise | -0.10% [-0.87, 0.39] noise | -0.07% [-2.07, 1.48] noise |
| interp/release | llvm | 21.62 | 24.75 | 313.57 | 23.5 | | | |
| interp/release | zllvm | 21.41 | 39.33 | 313.43 | 23.4 | 1.58% [-1.87, 70.77] noise | -0.05% [-0.87, 0.31] noise | -0.20% [-2.60, 0.07] noise |

## run

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| interp/release | llvm | 343.03 | 345.43 | 3007.95 | 1.3 | | | |
| interp/release | zllvm | 340.69 | 344.52 | 3007.47 | 1.3 | -0.35% [-2.23, 0.67] noise | -0.01% [-0.03, 0.13] noise | -1.16% [-1.16, -1.16] faster |

## link

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| matmul/debug | llvm | 22.90 | 28.86 | 314.20 | 23.3 | | | |
| matmul/debug | zllvm | 23.05 | 23.29 | 314.66 | 23.4 | 0.51% [-22.99, 5.27] noise | -0.11% [-0.55, 0.72] noise | 0.47% [-0.40, 1.14] noise |
| matmul/release | llvm | 22.67 | 24.08 | 312.67 | 23.5 | | | |
| matmul/release | zllvm | 23.35 | 27.96 | 313.67 | 23.4 | 0.91% [-0.45, 19.98] noise | 0.42% [-0.92, 0.64] noise | 0.13% [-1.12, 1.30] noise |

## run

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| matmul/release | llvm | 121.05 | 140.56 | 2308.97 | 1.6 | | | |
| matmul/release | zllvm | 122.87 | 127.66 | 2309.01 | 1.6 | -0.34% [-10.07, 1.50] noise | 0.00% [-0.04, 0.08] noise | 0.99% [0.99, 0.99] slower |

## link

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| sort/debug | llvm | 22.90 | 25.27 | 313.00 | 23.4 | | | |
| sort/debug | zllvm | 21.81 | 29.56 | 313.91 | 23.4 | -1.82% [-6.21, 21.32] noise | 0.07% [-0.10, 0.96] noise | 0.88% [-0.27, 2.53] noise |
| sort/release | llvm | 21.96 | 23.61 | 313.42 | 23.4 | | | |
| sort/release | zllvm | 21.61 | 23.82 | 313.61 | 23.6 | 0.16% [-2.16, 2.44] noise | 0.06% [-0.29, 0.27] noise | 0.80% [-1.00, 1.53] noise |

## run

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| sort/release | llvm | 155.83 | 156.91 | 928.84 | 15.1 | | | |
| sort/release | zllvm | 153.03 | 167.87 | 928.78 | 15.1 | -1.50% [-1.85, 9.17] noise | -0.01% [-0.01, 0.01] noise | 0.00% [-0.10, 0.10] noise |

## link

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| hashmap/debug | llvm | 23.60 | 36.15 | 313.45 | 23.2 | | | |
| hashmap/debug | zllvm | 23.22 | 30.29 | 313.45 | 23.3 | -2.75% [-36.23, 8.78] noise | -0.07% [-0.66, 0.47] noise | -0.73% [-1.78, 0.94] noise |
| hashmap/release | llvm | 21.74 | 26.42 | 313.62 | 23.3 | | | |
| hashmap/release | zllvm | 22.26 | 25.49 | 313.12 | 23.4 | -1.91% [-4.89, 10.57] noise | -0.10% [-0.45, 0.27] noise | 0.40% [-0.80, 1.28] noise |

## run

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| hashmap/release | llvm | 522.86 | 577.41 | 3457.30 | 60.2 | | | |
| hashmap/release | zllvm | 515.63 | 599.35 | 3457.47 | 60.2 | 0.37% [-11.52, 14.10] noise | 0.00% [-0.11, 0.01] noise | 0.00% [-0.13, 0.08] noise |

## link

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| containers/debug | llvm | 23.78 | 94.14 | 359.65 | 26.3 | | | |
| containers/debug | zllvm | 23.71 | 42.16 | 359.47 | 26.4 | -0.30% [-58.06, 2.52] noise | -0.11% [-0.58, 0.47] noise | -0.24% [-1.85, 0.78] noise |
| containers/release | llvm | 22.35 | 31.13 | 349.03 | 25.7 | | | |
| containers/release | zllvm | 22.20 | 68.64 | 348.97 | 25.6 | -0.65% [-32.64, 226.35] noise | -0.00% [-0.42, 0.17] noise | -0.24% [-1.15, 0.00] noise |

## run

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| containers/release | llvm | 88.78 | 91.99 | 612.58 | 22.0 | | | |
| containers/release | zllvm | 87.23 | 92.42 | 612.51 | 21.9 | -1.58% [-3.94, 3.02] noise | -0.04% [-0.14, 0.02] noise | -0.21% [-0.43, 0.07] noise |

## link

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| blake3/debug | llvm | 22.57 | 23.25 | 317.68 | 23.7 | | | |
| blake3/debug | zllvm | 23.50 | 24.64 | 317.38 | 23.7 | 2.81% [-1.69, 7.60] noise | -0.08% [-0.30, 0.77] noise | -0.20% [-3.21, 1.54] noise |
| blake3/release | llvm | 22.56 | 23.83 | 316.79 | 23.5 | | | |
| blake3/release | zllvm | 22.98 | 24.04 | 316.22 | 23.5 | -2.31% [-7.15, 5.61] noise | -0.13% [-0.37, 0.34] noise | 0.47% [-1.51, 0.94] noise |

## run

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| blake3/release | llvm | 128.82 | 129.85 | 1143.64 | 2.3 | | | |
| blake3/release | zllvm | 126.33 | 132.40 | 1143.69 | 2.3 | 0.08% [-2.76, 3.24] noise | 0.01% [-0.01, 0.02] noise | 0.69% [0.69, 0.69] slower |

## Sizes in bytes

All sides wrote identical objects for 42 of 42 programs and modes. Text is `__text`.

| program | side | object files | object text | executable | linked text |
|---|---|--:|--:|--:|--:|
| int_arith/debug | all | 17024 | 5472 | 35112 | 5472 |
| int_arith/release | all | 6104 | 4040 | 33736 | 4040 |
| fp_arith/debug | all | 15296 | 4540 | 34984 | 4540 |
| fp_arith/release | all | 5184 | 3260 | 33640 | 3260 |
| abi/debug | all | 39184 | 10920 | 38576 | 10920 |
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
| sort/debug | all | 11696 | 3316 | 35040 | 3316 |
| sort/release | all | 3448 | 2016 | 33768 | 2016 |
| hashmap/debug | all | 10952 | 2756 | 35096 | 2756 |
| hashmap/release | all | 3944 | 1804 | 33944 | 1804 |
| containers/debug | all | 675728 | 62768 | 275240 | 62768 |
| containers/release | all | 26656 | 14880 | 57464 | 14880 |
| blake3/debug | all | 405672 | 159824 | 203544 | 159824 |
| blake3/release | all | 27064 | 19316 | 51512 | 19316 |

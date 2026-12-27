# Benchmark run 2026-12-26T23:34:59+00:00

- Host: Mac15,9, Apple M3 Max, 16 cores, 64 GiB, macOS 27.0.1 26A434
- Xcode: Xcode 27.3, Build version 27C47; SDK: `/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX27.3.sdk`; system linker: @(#)PROGRAM:ld PROJECT:ld-27200
- Repository commit: `9fdb4b7a0a37e83728a9a4111888554979bf60b3` (with uncommitted changes)
- LLVM pin: llvmorg-23.1.8 `8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3`
- Toolchain `base`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-release/bin`; clang sha256 `f53d56c7b4edda8d`
- Toolchain `cand`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-candidate/bin`; clang sha256 `635f1980ca795834`
- Protocol: 5 measured rounds after 1 warm-up round; process-cold, page-cache-warm; suites: tu,phases
- 1-minute load average: 41.1 at start, 19.7 at end, peak 41.1

> **Contended run.** Load exceeded 4 on 16 cores, so wall-clock and CPU-time figures are inflated and
> are not a clean baseline. Instructions retired and peak memory are still comparable between runs.

Units: wall and CPU in milliseconds, instructions in millions, peak memory footprint in MiB. `noise` is the median
absolute deviation of wall time as a percentage of its median.

## tu-compile

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 585.96 | 869.13 | 562.11 | 4.1% | 541.97 | 4223.62 | 74.1 |
| APInt/O2 | 5 | 1296.34 | 2113.40 | 1233.07 | 4.9% | 1233.23 | 10391.65 | 91.0 |
| CommandLine/O0g | 5 | 1089.31 | 1986.67 | 1071.27 | 1.7% | 1025.02 | 8418.19 | 136.6 |
| CommandLine/O2 | 5 | 1682.58 | 2791.95 | 1649.58 | 0.2% | 1638.95 | 13591.12 | 145.1 |
| Verifier/O0g | 5 | 2827.19 | 4025.30 | 2758.54 | 1.8% | 2740.49 | 22767.15 | 340.8 |
| Verifier/O2 | 5 | 4528.16 | 8335.40 | 4369.86 | 3.5% | 4361.53 | 37677.23 | 327.1 |
| DAGCombiner/O0g | 5 | 4390.24 | 5005.33 | 4356.57 | 0.8% | 4289.80 | 37686.05 | 529.2 |
| DAGCombiner/O2 | 5 | 8669.46 | 10042.31 | 8549.65 | 0.7% | 8546.25 | 73841.83 | 448.7 |

Toolchain `cand`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 665.28 | 823.11 | 562.23 | 14.0% | 552.96 | 4243.35 | 74.2 |
| APInt/O2 | 5 | 1339.08 | 2899.87 | 1261.25 | 5.8% | 1273.79 | 10393.22 | 90.9 |
| CommandLine/O0g | 5 | 1083.58 | 1471.57 | 1067.70 | 1.5% | 1037.85 | 8416.88 | 136.0 |
| CommandLine/O2 | 5 | 1703.46 | 2534.23 | 1648.56 | 3.2% | 1648.23 | 13617.20 | 146.0 |
| Verifier/O0g | 5 | 2871.51 | 4805.05 | 2721.21 | 2.6% | 2725.95 | 22783.08 | 339.0 |
| Verifier/O2 | 5 | 4544.41 | 6298.46 | 4385.81 | 2.9% | 4371.93 | 37664.01 | 326.7 |
| DAGCombiner/O0g | 5 | 4570.52 | 6148.25 | 4370.26 | 4.4% | 4430.51 | 37617.75 | 528.1 |
| DAGCombiner/O2 | 5 | 8704.81 | 9123.73 | 8490.45 | 1.9% | 8576.99 | 73836.38 | 448.0 |

Paired `cand` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| APInt/O0g | -0.52% [-6.22, +17.85] noise | +0.50% [-0.15, +0.91] noise | +0.15% [-3.38, +0.95] noise |
| APInt/O2 | +3.30% [+2.29, +38.86] slower | +0.07% [-0.08, +0.09] noise | +0.71% [-1.51, +1.10] noise |
| CommandLine/O0g | -0.33% [-47.81, +1.59] noise | +0.03% [-0.17, +0.12] noise | -0.54% [-1.82, -0.24] faster |
| CommandLine/O2 | +0.52% [-11.30, +6.03] noise | +0.10% [-0.16, +0.22] noise | +0.78% [-1.21, +1.10] noise |
| Verifier/O0g | +4.10% [-3.26, +22.20] noise | +0.07% [-0.27, +0.15] noise | -0.48% [-0.82, +0.04] noise |
| Verifier/O2 | -0.07% [-25.34, +3.18] noise | +0.14% [-0.11, +0.37] noise | +0.15% [-0.57, +0.33] noise |
| DAGCombiner/O0g | +4.90% [-0.43, +27.24] noise | -0.07% [-0.24, +0.11] noise | -0.20% [-1.20, +0.39] noise |
| DAGCombiner/O2 | -0.69% [-11.43, +2.32] noise | +0.03% [-0.07, +0.19] noise | -0.03% [-0.54, +0.86] noise |

## tu-backend

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 112.99 | 684.22 | 64.35 | 39.4% | 74.98 | 703.23 | 15.0 |
| APInt/O2 | 5 | 362.72 | 457.68 | 325.65 | 10.2% | 343.66 | 3250.55 | 33.2 |
| CommandLine/O0g | 5 | 207.52 | 266.08 | 198.76 | 1.1% | 198.40 | 2304.84 | 39.5 |
| CommandLine/O2 | 5 | 297.37 | 345.89 | 291.46 | 2.0% | 294.09 | 2770.69 | 38.0 |
| Verifier/O0g | 5 | 626.29 | 703.39 | 598.58 | 2.2% | 609.57 | 6979.50 | 124.2 |
| Verifier/O2 | 5 | 778.61 | 1040.54 | 770.95 | 1.0% | 775.39 | 8005.72 | 80.7 |
| DAGCombiner/O0g | 5 | 1235.84 | 1364.07 | 1201.99 | 1.4% | 1203.82 | 13788.27 | 199.9 |
| DAGCombiner/O2 | 5 | 2105.58 | 2561.04 | 2063.70 | 2.0% | 2097.93 | 20044.18 | 183.8 |

Toolchain `cand`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 153.60 | 769.88 | 71.79 | 5.6% | 77.37 | 757.06 | 14.7 |
| APInt/O2 | 5 | 358.26 | 804.70 | 342.82 | 4.3% | 341.05 | 3249.40 | 33.6 |
| CommandLine/O0g | 5 | 206.30 | 233.70 | 200.03 | 1.5% | 196.44 | 2302.78 | 39.7 |
| CommandLine/O2 | 5 | 289.63 | 352.22 | 286.83 | 1.0% | 285.43 | 2771.41 | 38.1 |
| Verifier/O0g | 5 | 619.39 | 636.22 | 608.09 | 1.5% | 604.52 | 6984.30 | 124.3 |
| Verifier/O2 | 5 | 774.34 | 1067.16 | 764.07 | 1.3% | 767.83 | 8019.18 | 80.9 |
| DAGCombiner/O0g | 5 | 1235.31 | 1306.00 | 1203.28 | 2.2% | 1200.90 | 13778.75 | 201.7 |
| DAGCombiner/O2 | 5 | 2114.57 | 2198.33 | 2075.73 | 1.8% | 2097.46 | 20044.87 | 183.5 |

Paired `cand` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| APInt/O0g | +12.55% [+4.81, +129.28] slower | +0.46% [+0.09, +13.25] slower | -2.18% [-2.30, +2.13] noise |
| APInt/O2 | +0.12% [-2.62, +106.56] noise | -0.04% [-0.17, +0.76] noise | +1.65% [-2.13, +2.25] noise |
| CommandLine/O0g | -2.07% [-14.38, +5.11] noise | -0.10% [-0.42, +0.13] noise | +0.44% [-1.33, +3.36] noise |
| CommandLine/O2 | -2.18% [-4.07, +3.10] noise | +0.03% [-0.02, +0.04] noise | +0.08% [-0.65, +0.53] noise |
| Verifier/O0g | -2.91% [-11.28, +3.48] noise | +0.07% [-0.22, +0.16] noise | -0.03% [-2.10, +1.36] noise |
| Verifier/O2 | +0.17% [-3.32, +3.84] noise | +0.10% [+0.03, +1.27] slower | +1.27% [-2.94, +1.68] noise |
| DAGCombiner/O0g | -2.63% [-5.02, +2.77] noise | -0.12% [-0.32, +0.14] noise | +1.03% [-2.74, +2.22] noise |
| DAGCombiner/O2 | +0.43% [-18.14, +1.04] noise | -0.02% [-0.07, +0.03] noise | -0.31% [-1.54, +0.93] noise |

## phase-syntax

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 484.80 | 487.32 | 474.24 | 0.6% | 445.88 | 3443.01 | 63.9 |
| APInt/O2 | 5 | 487.72 | 660.71 | 463.66 | 4.9% | 435.77 | 3432.29 | 64.3 |
| CommandLine/O0g | 5 | 768.07 | 1281.16 | 748.21 | 2.3% | 719.20 | 5512.22 | 101.8 |
| CommandLine/O2 | 5 | 754.14 | 1580.10 | 711.69 | 5.6% | 727.03 | 5522.00 | 101.7 |
| Verifier/O0g | 5 | 1849.21 | 3478.82 | 1820.70 | 1.5% | 1816.69 | 13926.15 | 237.8 |
| Verifier/O2 | 5 | 3560.22 | 3783.52 | 1812.97 | 7.1% | 1977.35 | 13991.90 | 237.8 |
| DAGCombiner/O0g | 5 | 2774.65 | 4152.10 | 2626.94 | 5.3% | 2707.99 | 21074.98 | 344.4 |
| DAGCombiner/O2 | 5 | 3005.63 | 4097.48 | 2680.74 | 8.6% | 2742.82 | 21125.81 | 343.6 |

Toolchain `cand`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 488.88 | 495.72 | 474.91 | 1.4% | 435.04 | 3468.90 | 64.5 |
| APInt/O2 | 5 | 465.09 | 992.55 | 457.60 | 1.6% | 437.60 | 3430.96 | 64.2 |
| CommandLine/O0g | 5 | 778.43 | 1265.44 | 762.78 | 1.0% | 717.07 | 5510.18 | 102.1 |
| CommandLine/O2 | 5 | 779.20 | 1292.74 | 705.77 | 9.4% | 723.36 | 5511.72 | 101.9 |
| Verifier/O0g | 5 | 1869.90 | 2795.39 | 1848.29 | 1.2% | 1793.86 | 13925.12 | 238.2 |
| Verifier/O2 | 5 | 2029.73 | 4337.54 | 1854.57 | 8.6% | 1913.91 | 13940.06 | 237.8 |
| DAGCombiner/O0g | 5 | 3242.62 | 3775.85 | 2648.03 | 16.6% | 2735.72 | 21113.43 | 344.5 |
| DAGCombiner/O2 | 5 | 3649.85 | 4964.44 | 2672.66 | 24.7% | 2894.08 | 21187.58 | 343.8 |

Paired `cand` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| APInt/O0g | +1.96% [-2.04, +4.25] noise | +0.93% [-1.36, +1.03] noise | +0.88% [-0.15, +4.06] noise |
| APInt/O2 | -1.43% [-11.38, +60.80] noise | +0.07% [-0.37, +0.12] noise | -0.56% [-2.84, -0.02] faster |
| CommandLine/O0g | +1.35% [-1.94, +4.71] noise | -0.04% [-0.17, +0.15] noise | +0.21% [-2.62, +0.63] noise |
| CommandLine/O2 | -0.83% [-19.91, +3.32] noise | -0.04% [-0.28, +0.14] noise | +0.14% [-1.28, +1.86] noise |
| Verifier/O0g | -0.05% [-21.87, +1.90] noise | +0.11% [-0.33, +0.19] noise | +0.11% [+0.01, +0.31] slower |
| Verifier/O2 | +0.92% [-46.74, +28.70] noise | -0.18% [-0.37, +0.37] noise | -0.05% [-0.59, +0.48] noise |
| DAGCombiner/O0g | -4.34% [-10.11, +16.87] noise | +0.00% [-0.22, +0.47] noise | +0.10% [-0.25, +0.45] noise |
| DAGCombiner/O2 | +0.09% [-1.48, +59.24] noise | +0.18% [-0.02, +0.29] noise | +0.06% [-1.31, +0.65] noise |

## phase-irgen

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 527.67 | 539.20 | 510.16 | 0.2% | 484.67 | 3735.31 | 71.9 |
| APInt/O2 | 5 | 520.05 | 969.61 | 489.45 | 5.5% | 474.06 | 3649.11 | 67.8 |
| CommandLine/O0g | 5 | 903.04 | 1656.48 | 886.28 | 1.1% | 862.87 | 6698.61 | 127.7 |
| CommandLine/O2 | 5 | 858.68 | 1217.02 | 846.14 | 1.5% | 828.94 | 6418.63 | 114.8 |
| Verifier/O0g | 5 | 2307.88 | 4090.53 | 2240.96 | 2.9% | 2231.22 | 17782.44 | 325.9 |
| Verifier/O2 | 5 | 3357.81 | 4105.77 | 2129.93 | 22.8% | 2336.84 | 16502.67 | 277.2 |
| DAGCombiner/O0g | 5 | 3575.43 | 5048.01 | 3450.04 | 3.5% | 3504.62 | 27485.77 | 501.4 |
| DAGCombiner/O2 | 5 | 4314.85 | 4931.90 | 3103.85 | 16.2% | 3365.94 | 25455.14 | 412.7 |

Toolchain `cand`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 523.07 | 1419.72 | 483.28 | 2.9% | 472.12 | 3736.87 | 71.8 |
| APInt/O2 | 5 | 521.35 | 1526.24 | 491.65 | 1.3% | 472.28 | 3652.92 | 68.1 |
| CommandLine/O0g | 5 | 901.58 | 1654.87 | 873.14 | 1.5% | 861.93 | 6698.64 | 127.9 |
| CommandLine/O2 | 5 | 876.08 | 1438.78 | 849.51 | 3.0% | 827.95 | 6420.48 | 114.7 |
| Verifier/O0g | 5 | 2311.53 | 3307.45 | 2293.26 | 0.8% | 2267.60 | 17767.20 | 325.8 |
| Verifier/O2 | 5 | 3423.54 | 4019.19 | 2091.67 | 20.8% | 2434.86 | 16502.31 | 278.0 |
| DAGCombiner/O0g | 5 | 3466.28 | 5002.44 | 3434.12 | 0.9% | 3425.13 | 27435.49 | 501.5 |
| DAGCombiner/O2 | 5 | 3791.49 | 5780.30 | 3102.21 | 18.2% | 3491.87 | 25469.55 | 412.0 |

Paired `cand` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| APInt/O0g | +2.02% [-8.55, +202.66] noise | +0.07% [-0.11, +1.17] noise | -0.09% [-0.35, +0.46] noise |
| APInt/O2 | +6.52% [-6.44, +64.32] noise | +0.10% [-1.15, +0.29] noise | +0.53% [+0.11, +4.12] slower |
| CommandLine/O0g | -0.03% [-4.35, +1.32] noise | +0.05% [-0.19, +0.20] noise | +0.13% [-0.95, +1.29] noise |
| CommandLine/O2 | +2.07% [-1.07, +20.98] noise | +0.01% [-0.23, +0.19] noise | +0.04% [-0.42, +1.08] noise |
| Verifier/O0g | +0.11% [-21.28, +2.33] noise | -0.07% [-0.40, +0.23] noise | +0.10% [-0.36, +0.20] noise |
| Verifier/O2 | -1.03% [-17.00, +5.64] noise | +0.02% [-0.16, +0.07] noise | +0.10% [-0.37, +0.30] noise |
| DAGCombiner/O0g | -0.90% [-3.68, +6.54] noise | -0.15% [-0.18, +0.39] noise | -0.11% [-0.83, +0.29] noise |
| DAGCombiner/O2 | -0.05% [-12.13, +29.03] noise | +0.18% [-0.16, +0.36] noise | -0.40% [-1.63, +1.15] noise |

## phase-iropt

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 528.80 | 1084.60 | 516.50 | 1.7% | 472.21 | 3736.60 | 70.7 |
| APInt/O2 | 5 | 927.36 | 1919.42 | 871.53 | 2.6% | 881.46 | 7281.52 | 74.7 |
| CommandLine/O0g | 5 | 925.07 | 1897.03 | 885.11 | 3.2% | 860.21 | 6710.92 | 129.0 |
| CommandLine/O2 | 5 | 1401.70 | 2241.98 | 1389.09 | 0.9% | 1356.44 | 10949.00 | 124.6 |
| Verifier/O0g | 5 | 2353.08 | 3963.28 | 2278.93 | 3.2% | 2292.35 | 17849.55 | 326.2 |
| Verifier/O2 | 5 | 4643.21 | 5462.95 | 3644.58 | 21.1% | 4001.91 | 29977.77 | 284.6 |
| DAGCombiner/O0g | 5 | 3663.63 | 5269.95 | 3363.88 | 8.2% | 3572.40 | 27593.46 | 501.0 |
| DAGCombiner/O2 | 5 | 6569.95 | 9269.10 | 6536.78 | 0.5% | 6523.73 | 54716.04 | 449.1 |

Toolchain `cand`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 536.11 | 996.68 | 484.72 | 0.6% | 484.14 | 3741.71 | 71.8 |
| APInt/O2 | 5 | 920.35 | 1741.11 | 873.88 | 1.4% | 878.16 | 7278.38 | 74.4 |
| CommandLine/O0g | 5 | 898.79 | 1617.21 | 860.82 | 4.2% | 872.87 | 6722.30 | 128.9 |
| CommandLine/O2 | 5 | 1388.73 | 2200.90 | 1358.50 | 2.2% | 1333.86 | 10939.64 | 124.1 |
| Verifier/O0g | 5 | 2353.32 | 3825.88 | 2266.22 | 3.7% | 2285.43 | 17814.99 | 326.6 |
| Verifier/O2 | 5 | 4909.17 | 5578.37 | 3622.17 | 16.0% | 3943.50 | 29992.96 | 283.6 |
| DAGCombiner/O0g | 5 | 3649.63 | 6585.31 | 3409.75 | 6.6% | 3551.98 | 27577.83 | 502.1 |
| DAGCombiner/O2 | 5 | 6632.57 | 9202.00 | 6444.22 | 2.8% | 6548.15 | 54595.28 | 448.5 |

Paired `cand` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| APInt/O0g | -0.38% [-9.06, +3.80] noise | +0.01% [-0.20, +0.93] noise | +1.53% [-0.33, +3.26] noise |
| APInt/O2 | -2.57% [-10.17, +7.10] noise | -0.09% [-0.30, +0.18] noise | -0.15% [-0.78, +0.63] noise |
| CommandLine/O0g | -2.74% [-16.39, +0.36] noise | +0.22% [-0.35, +0.90] noise | -0.21% [-1.55, +0.57] noise |
| CommandLine/O2 | -1.81% [-2.20, +0.02] noise | -0.09% [-0.18, +0.01] noise | -0.48% [-2.90, +2.39] noise |
| Verifier/O0g | -0.56% [-22.72, +27.60] noise | +0.06% [-0.75, +0.46] noise | +0.34% [-0.84, +0.89] noise |
| Verifier/O2 | -0.56% [-9.33, +19.70] noise | +0.05% [-0.21, +0.19] noise | -0.48% [-1.00, +0.52] noise |
| DAGCombiner/O0g | +1.36% [-0.47, +26.23] noise | -0.02% [-0.25, +0.73] noise | -0.06% [-0.92, +1.00] noise |
| DAGCombiner/O2 | +0.11% [-13.20, +4.85] noise | -0.16% [-0.27, +0.05] noise | -0.20% [-1.64, +0.10] noise |

## Phase breakdown, toolchain `base`

Instructions retired (millions, p50) by differences between truncated pipelines of the same command.
Process startup is part of the first column; compare it with `startup/clang-empty-O0`.

| case | total | startup + parse + sema | IR generation | IR passes | code generation + object |
|---|--:|--:|--:|--:|--:|
| APInt/O0g | 4224 | 3443 (82%) | 292 (7%) | 1 (0%) | 487 (12%) |
| APInt/O2 | 10392 | 3432 (33%) | 217 (2%) | 3632 (35%) | 3110 (30%) |
| CommandLine/O0g | 8418 | 5512 (65%) | 1186 (14%) | 12 (0%) | 1707 (20%) |
| CommandLine/O2 | 13591 | 5522 (41%) | 897 (7%) | 4530 (33%) | 2642 (19%) |
| Verifier/O0g | 22767 | 13926 (61%) | 3856 (17%) | 67 (0%) | 4918 (22%) |
| Verifier/O2 | 37677 | 13992 (37%) | 2511 (7%) | 13475 (36%) | 7699 (20%) |
| DAGCombiner/O0g | 37686 | 21075 (56%) | 6411 (17%) | 108 (0%) | 10093 (27%) |
| DAGCombiner/O2 | 73842 | 21126 (29%) | 4329 (6%) | 29261 (40%) | 19126 (26%) |

## Phase breakdown, toolchain `cand`

Instructions retired (millions, p50) by differences between truncated pipelines of the same command.
Process startup is part of the first column; compare it with `startup/clang-empty-O0`.

| case | total | startup + parse + sema | IR generation | IR passes | code generation + object |
|---|--:|--:|--:|--:|--:|
| APInt/O0g | 4243 | 3469 (82%) | 268 (6%) | 5 (0%) | 502 (12%) |
| APInt/O2 | 10393 | 3431 (33%) | 222 (2%) | 3625 (35%) | 3115 (30%) |
| CommandLine/O0g | 8417 | 5510 (65%) | 1188 (14%) | 24 (0%) | 1695 (20%) |
| CommandLine/O2 | 13617 | 5512 (40%) | 909 (7%) | 4519 (33%) | 2678 (20%) |
| Verifier/O0g | 22783 | 13925 (61%) | 3842 (17%) | 48 (0%) | 4968 (22%) |
| Verifier/O2 | 37664 | 13940 (37%) | 2562 (7%) | 13491 (36%) | 7671 (20%) |
| DAGCombiner/O0g | 37618 | 21113 (56%) | 6322 (17%) | 142 (0%) | 10040 (27%) |
| DAGCombiner/O2 | 73836 | 21188 (29%) | 4282 (6%) | 29126 (39%) | 19241 (26%) |

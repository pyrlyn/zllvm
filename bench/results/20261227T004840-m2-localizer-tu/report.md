# Benchmark run 2026-12-27T00:48:40+00:00

- Host: Mac15,9, Apple M3 Max, 16 cores, 64 GiB, macOS 27.0.1 26A434
- Xcode: Xcode 27.3, Build version 27C47; SDK: `/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX27.3.sdk`; system linker: @(#)PROGRAM:ld PROJECT:ld-27200
- Repository commit: `962c73bea42e2cfabb91c86d88b71c6ade1001ff` (with uncommitted changes)
- LLVM pin: llvmorg-23.1.8 `8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3`
- Toolchain `base`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-release/bin`; clang sha256 `f53d56c7b4edda8d`
- Toolchain `cand`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-candidate/bin`; clang sha256 `17bdd2b4c2085b73`
- Toolchain `control`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-control/bin`; clang sha256 `f75f3aac6ed99481`
- Protocol: 5 measured rounds after 1 warm-up round; process-cold, page-cache-warm; suites: tu,phases
- 1-minute load average: 9.8 at start, 11.4 at end, peak 30.2

> **Contended run.** Load exceeded 4 on 16 cores, so wall-clock and CPU-time figures are inflated and
> are not a clean baseline. Instructions retired and peak memory are still comparable between runs.

Units: wall and CPU in milliseconds, instructions in millions, peak memory footprint in MiB. `noise` is the median
absolute deviation of wall time as a percentage of its median.

## Verdicts against `base`

Cases by verdict of the paired comparison. A control (`toolchain/control.sh`) is the baseline's code under another
code signature: what a control shows too is not an effect of a change.

| toolchain | metric | cases | faster | noise | slower |
|---|---|--:|--:|--:|--:|
| cand | wall | 40 | 2 | 36 | 2 |
| cand | instructions | 40 | 0 | 39 | 1 |
| cand | peak memory | 40 | 2 | 34 | 4 |
| control | wall | 40 | 2 | 36 | 2 |
| control | instructions | 40 | 1 | 38 | 1 |
| control | peak memory | 40 | 2 | 38 | 0 |

## tu-compile

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 619.29 | 3265.81 | 573.29 | 7.4% | 565.57 | 4253.42 | 74.2 |
| APInt/O2 | 5 | 2347.06 | 4021.50 | 1240.57 | 45.5% | 1595.75 | 10421.18 | 91.0 |
| CommandLine/O0g | 5 | 2415.39 | 3764.04 | 1069.05 | 55.4% | 1338.72 | 8423.74 | 136.0 |
| CommandLine/O2 | 5 | 1966.42 | 2620.47 | 1711.09 | 13.0% | 1808.50 | 13606.19 | 145.9 |
| Verifier/O0g | 5 | 4690.99 | 6329.52 | 2899.85 | 35.4% | 3400.70 | 22787.02 | 341.3 |
| Verifier/O2 | 5 | 6492.54 | 8124.41 | 4497.56 | 27.0% | 5192.34 | 37668.80 | 326.0 |
| DAGCombiner/O0g | 5 | 7079.93 | 7417.20 | 4448.77 | 4.8% | 5403.15 | 37842.52 | 528.2 |
| DAGCombiner/O2 | 5 | 12333.55 | 14110.77 | 8872.98 | 15.2% | 10697.93 | 73915.44 | 445.0 |

Toolchain `cand`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 592.63 | 3026.57 | 582.82 | 1.7% | 549.21 | 4244.66 | 74.1 |
| APInt/O2 | 5 | 2120.27 | 4067.96 | 1283.06 | 39.5% | 1601.89 | 10418.71 | 91.5 |
| CommandLine/O0g | 5 | 1435.85 | 2558.68 | 1096.79 | 23.6% | 1174.27 | 8412.55 | 136.6 |
| CommandLine/O2 | 5 | 1989.72 | 4407.90 | 1688.49 | 13.1% | 1805.85 | 13636.34 | 144.8 |
| Verifier/O0g | 5 | 2860.32 | 6224.73 | 2829.29 | 1.1% | 2774.64 | 22777.06 | 340.5 |
| Verifier/O2 | 5 | 5252.73 | 10339.11 | 4427.56 | 15.7% | 4833.59 | 37688.48 | 326.7 |
| DAGCombiner/O0g | 5 | 7073.37 | 8600.63 | 4466.83 | 23.4% | 5322.47 | 37773.57 | 530.0 |
| DAGCombiner/O2 | 5 | 12810.56 | 14255.17 | 8823.72 | 12.2% | 10700.39 | 74004.99 | 450.0 |

Toolchain `control`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 629.48 | 3735.10 | 530.25 | 15.8% | 551.84 | 4246.30 | 73.8 |
| APInt/O2 | 5 | 2665.43 | 4225.13 | 1254.04 | 50.2% | 1629.28 | 10428.37 | 90.7 |
| CommandLine/O0g | 5 | 1912.94 | 2871.60 | 1035.59 | 43.4% | 1322.47 | 8428.83 | 137.1 |
| CommandLine/O2 | 5 | 1868.96 | 4967.47 | 1710.84 | 8.5% | 1727.12 | 13632.60 | 145.2 |
| Verifier/O0g | 5 | 4464.35 | 7031.01 | 2764.67 | 6.7% | 3379.63 | 22806.79 | 339.8 |
| Verifier/O2 | 5 | 6947.58 | 9244.36 | 4452.15 | 22.1% | 5257.71 | 37693.56 | 324.1 |
| DAGCombiner/O0g | 5 | 6919.42 | 7706.87 | 4458.12 | 11.5% | 5367.89 | 37805.61 | 528.1 |
| DAGCombiner/O2 | 5 | 12633.93 | 13507.67 | 8852.35 | 6.9% | 10623.87 | 73919.35 | 442.7 |

Paired `cand` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| APInt/O0g | -4.23% [-10.89, +26.23] noise | -0.09% [-0.23, +0.81] noise | -0.13% [-3.33, +2.53] noise |
| APInt/O2 | +1.13% [-9.66, +3.43] noise | -0.02% [-0.50, +0.15] noise | +0.67% [-0.58, +0.83] noise |
| CommandLine/O0g | -2.30% [-40.55, +5.27] noise | +0.07% [-0.27, +0.18] noise | +0.57% [-1.16, +1.34] noise |
| CommandLine/O2 | -1.32% [-6.22, +83.42] noise | +0.09% [-0.12, +0.46] noise | -0.93% [-1.25, -0.31] faster |
| Verifier/O0g | -6.53% [-42.82, +3.64] noise | -0.04% [-0.31, +0.09] noise | -0.25% [-0.46, +0.06] noise |
| Verifier/O2 | +2.20% [-31.31, +36.50] noise | +0.07% [-0.01, +0.09] noise | +0.11% [-0.34, +1.00] noise |
| DAGCombiner/O0g | +2.00% [-0.61, +17.62] noise | -0.18% [-0.28, +0.28] noise | +0.25% [+0.07, +1.19] slower |
| DAGCombiner/O2 | -0.56% [-6.56, +11.83] noise | +0.10% [-0.10, +0.37] noise | +0.44% [-0.09, +1.46] noise |

Paired `control` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| APInt/O0g | -2.33% [-12.92, +16.15] noise | +0.13% [-0.19, +0.51] noise | -0.17% [-0.80, +0.13] noise |
| APInt/O2 | +1.09% [-9.15, +13.56] noise | +0.12% [-0.44, +0.20] noise | -0.52% [-1.64, +1.09] noise |
| CommandLine/O0g | -3.81% [-52.89, +23.63] noise | +0.06% [-0.36, +0.31] noise | +0.36% [-0.42, +2.14] noise |
| CommandLine/O2 | -0.01% [-15.92, +105.14] noise | +0.22% [-0.15, +1.78] noise | -0.49% [-0.79, +0.45] noise |
| Verifier/O0g | -4.83% [-28.66, +53.57] noise | -0.04% [-0.45, +0.51] noise | -0.55% [-0.68, +0.19] noise |
| Verifier/O2 | +7.01% [-2.00, +20.39] noise | +0.02% [-0.32, +0.11] noise | -0.57% [-1.99, +1.12] noise |
| DAGCombiner/O0g | +1.89% [-2.27, +4.22] noise | -0.10% [-0.30, +0.05] noise | +0.00% [-0.52, +1.14] noise |
| DAGCombiner/O2 | -1.46% [-5.02, +2.44] noise | +0.01% [-0.10, +0.06] noise | -1.51% [-2.61, +1.42] noise |

## tu-backend

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 109.31 | 220.45 | 62.40 | 36.7% | 73.61 | 714.27 | 15.0 |
| APInt/O2 | 5 | 465.16 | 528.22 | 343.89 | 15.4% | 425.32 | 3251.82 | 33.1 |
| CommandLine/O0g | 5 | 221.64 | 260.35 | 206.58 | 6.8% | 206.03 | 2303.39 | 39.8 |
| CommandLine/O2 | 5 | 313.71 | 460.87 | 297.03 | 5.3% | 300.36 | 2771.22 | 38.3 |
| Verifier/O0g | 5 | 722.73 | 811.94 | 599.87 | 14.0% | 706.80 | 6961.46 | 123.7 |
| Verifier/O2 | 5 | 930.23 | 1108.84 | 782.81 | 15.3% | 908.90 | 8009.55 | 80.8 |
| DAGCombiner/O0g | 5 | 1608.61 | 2265.87 | 1238.78 | 9.6% | 1493.45 | 13796.36 | 201.9 |
| DAGCombiner/O2 | 5 | 2321.29 | 3870.05 | 2148.33 | 7.5% | 2203.58 | 20198.20 | 182.4 |

Toolchain `cand`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 120.66 | 253.83 | 61.83 | 48.8% | 77.34 | 713.90 | 15.0 |
| APInt/O2 | 5 | 410.78 | 786.31 | 352.55 | 14.2% | 402.76 | 3250.73 | 33.4 |
| CommandLine/O0g | 5 | 210.16 | 271.38 | 201.41 | 4.2% | 201.93 | 2311.02 | 40.0 |
| CommandLine/O2 | 5 | 354.86 | 940.84 | 301.35 | 14.8% | 313.06 | 2772.97 | 38.3 |
| Verifier/O0g | 5 | 700.83 | 1539.57 | 617.31 | 11.3% | 676.05 | 6961.72 | 123.7 |
| Verifier/O2 | 5 | 979.76 | 1249.64 | 780.81 | 19.9% | 931.26 | 8010.08 | 80.3 |
| DAGCombiner/O0g | 5 | 1639.12 | 1872.87 | 1228.16 | 12.3% | 1491.87 | 13818.63 | 202.5 |
| DAGCombiner/O2 | 5 | 2262.16 | 3572.21 | 2148.41 | 5.0% | 2171.62 | 20172.10 | 184.0 |

Toolchain `control`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 98.56 | 209.11 | 61.58 | 37.5% | 75.55 | 709.71 | 15.0 |
| APInt/O2 | 5 | 444.37 | 557.37 | 342.86 | 20.0% | 417.56 | 3245.44 | 32.6 |
| CommandLine/O0g | 5 | 214.01 | 271.35 | 204.10 | 4.6% | 201.02 | 2307.70 | 39.8 |
| CommandLine/O2 | 5 | 349.86 | 627.40 | 291.61 | 16.6% | 316.57 | 2772.08 | 38.2 |
| Verifier/O0g | 5 | 726.70 | 898.43 | 606.72 | 16.5% | 713.22 | 6965.03 | 123.8 |
| Verifier/O2 | 5 | 998.04 | 1431.19 | 770.17 | 22.2% | 940.61 | 8007.63 | 80.3 |
| DAGCombiner/O0g | 5 | 1620.69 | 1810.25 | 1263.19 | 6.5% | 1507.55 | 13835.25 | 201.2 |
| DAGCombiner/O2 | 5 | 2635.64 | 3911.19 | 2224.39 | 13.4% | 2530.05 | 20177.54 | 182.3 |

Paired `cand` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| APInt/O0g | +10.39% [-3.78, +33.61] noise | +0.25% [-0.05, +1.95] noise | -0.31% [-4.57, +1.69] noise |
| APInt/O2 | -0.18% [-11.69, +73.43] noise | +0.15% [-0.31, +0.31] noise | +1.09% [-0.38, +3.15] noise |
| CommandLine/O0g | -2.50% [-5.18, +5.64] noise | -0.18% [-0.69, +0.33] noise | +0.74% [-1.40, +1.22] noise |
| CommandLine/O2 | +1.83% [-0.42, +122.19] noise | +0.05% [-0.03, +0.25] noise | +0.12% [-1.43, +0.52] noise |
| Verifier/O0g | +3.58% [-3.03, +108.40] noise | +0.13% [-0.21, +0.79] noise | +0.45% [-2.43, +2.65] noise |
| Verifier/O2 | -0.25% [-1.96, +15.98] noise | +0.01% [-0.04, +1.48] noise | -0.46% [-1.60, +2.46] noise |
| DAGCombiner/O0g | +1.27% [-23.30, +8.72] noise | -0.06% [-0.19, +0.41] noise | +0.01% [-0.86, +1.82] noise |
| DAGCombiner/O2 | -3.12% [-14.01, +7.62] noise | +0.00% [-0.60, +0.49] noise | +0.20% [-0.17, +1.18] noise |

Paired `control` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| APInt/O0g | -5.67% [-9.83, -1.31] faster | -0.53% [-0.64, +0.13] noise | +0.31% [-2.94, +1.58] noise |
| APInt/O2 | -0.30% [-4.88, +7.91] noise | -0.08% [-0.20, +0.19] noise | -0.48% [-4.07, +5.28] noise |
| CommandLine/O0g | -3.66% [-7.91, +9.04] noise | +0.18% [-0.38, +0.19] noise | -0.82% [-1.68, +1.46] noise |
| CommandLine/O2 | -0.98% [-1.87, +66.81] noise | -0.02% [-0.06, +0.16] noise | -1.14% [-1.21, +0.74] noise |
| Verifier/O0g | +1.14% [-1.15, +20.34] noise | -0.02% [-0.33, +0.18] noise | -0.24% [-3.31, +2.49] noise |
| Verifier/O2 | -1.72% [-5.75, +63.64] noise | -0.02% [-0.03, +0.01] noise | -0.33% [-1.62, +2.25] noise |
| DAGCombiner/O0g | +1.97% [-28.09, +13.85] noise | +0.07% [-0.76, +0.28] noise | +0.19% [-1.48, +1.51] noise |
| DAGCombiner/O2 | +0.31% [-25.94, +23.83] noise | -0.07% [-0.17, +0.10] noise | -0.53% [-0.99, +0.46] noise |

## phase-syntax

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 814.85 | 1528.06 | 495.44 | 39.2% | 543.74 | 3500.81 | 64.2 |
| APInt/O2 | 5 | 718.89 | 1874.45 | 470.55 | 34.5% | 605.31 | 3483.24 | 62.3 |
| CommandLine/O0g | 5 | 917.58 | 2248.07 | 750.25 | 18.2% | 853.55 | 5564.26 | 102.0 |
| CommandLine/O2 | 5 | 1042.95 | 3048.72 | 783.40 | 24.5% | 917.84 | 5561.73 | 102.7 |
| Verifier/O0g | 5 | 3762.09 | 4482.58 | 1902.52 | 19.3% | 2409.53 | 13982.37 | 238.3 |
| Verifier/O2 | 5 | 1937.22 | 5859.20 | 1787.01 | 7.8% | 1885.95 | 13969.01 | 237.3 |
| DAGCombiner/O0g | 5 | 4836.18 | 8652.36 | 2773.19 | 34.5% | 3406.76 | 21126.49 | 343.7 |
| DAGCombiner/O2 | 5 | 4908.62 | 7166.31 | 2728.22 | 44.3% | 3353.18 | 21169.20 | 344.0 |

Toolchain `cand`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 797.29 | 2814.70 | 465.47 | 37.8% | 534.95 | 3505.56 | 64.0 |
| APInt/O2 | 5 | 633.88 | 1785.46 | 499.68 | 12.9% | 572.89 | 3477.73 | 64.2 |
| CommandLine/O0g | 5 | 861.68 | 1442.86 | 746.08 | 13.4% | 823.36 | 5582.29 | 102.0 |
| CommandLine/O2 | 5 | 2359.58 | 3957.43 | 850.64 | 6.4% | 961.15 | 5589.13 | 101.9 |
| Verifier/O0g | 5 | 4337.83 | 5464.61 | 1857.10 | 30.2% | 2402.95 | 13994.34 | 239.0 |
| Verifier/O2 | 5 | 1938.52 | 7071.33 | 1839.30 | 5.1% | 1896.73 | 13953.94 | 237.5 |
| DAGCombiner/O0g | 5 | 4577.91 | 7477.92 | 2803.92 | 38.8% | 3362.29 | 21169.82 | 342.8 |
| DAGCombiner/O2 | 5 | 4443.03 | 6441.38 | 2648.26 | 38.1% | 3258.92 | 21135.36 | 343.1 |

Toolchain `control`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 646.42 | 1636.58 | 477.42 | 26.1% | 521.37 | 3493.19 | 64.1 |
| APInt/O2 | 5 | 744.65 | 2126.05 | 500.49 | 32.8% | 635.05 | 3490.03 | 64.3 |
| CommandLine/O0g | 5 | 809.32 | 2222.27 | 750.88 | 7.2% | 783.34 | 5568.28 | 100.8 |
| CommandLine/O2 | 5 | 1659.06 | 2103.34 | 818.72 | 11.9% | 1015.19 | 5578.01 | 101.9 |
| Verifier/O0g | 5 | 3741.94 | 3821.85 | 1892.60 | 2.3% | 2330.51 | 13975.64 | 237.4 |
| Verifier/O2 | 5 | 1904.05 | 9062.72 | 1888.34 | 0.8% | 1827.05 | 13951.08 | 237.4 |
| DAGCombiner/O0g | 5 | 4330.44 | 6039.89 | 2765.98 | 33.2% | 3471.67 | 21145.84 | 343.4 |
| DAGCombiner/O2 | 5 | 4292.20 | 6455.01 | 2716.66 | 36.1% | 3297.34 | 21141.56 | 343.4 |

Paired `cand` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| APInt/O0g | -2.15% [-33.98, +107.37] noise | -0.53% [-4.41, +0.17] noise | -0.22% [-3.56, +0.10] noise |
| APInt/O2 | -1.41% [-31.39, +17.75] noise | -0.16% [-1.11, +0.08] noise | +0.19% [-0.39, +3.75] noise |
| CommandLine/O0g | -6.09% [-41.08, +6.12] noise | +0.16% [-0.33, +0.32] noise | -0.15% [-1.67, +0.25] noise |
| CommandLine/O2 | +98.01% [+8.02, +201.20] slower | +0.14% [-0.20, +0.49] noise | -0.49% [-1.71, +0.02] noise |
| Verifier/O0g | +6.07% [-3.05, +25.84] noise | +0.09% [-0.21, +0.13] noise | +0.37% [-0.65, +1.04] noise |
| Verifier/O2 | +0.35% [-2.48, +24.70] noise | -0.11% [-0.15, +0.19] noise | +0.05% [-0.86, +0.45] noise |
| DAGCombiner/O0g | +1.11% [-18.06, +16.62] noise | +0.15% [-0.88, +0.49] noise | -0.35% [-0.90, +0.13] noise |
| DAGCombiner/O2 | -5.99% [-22.35, -2.01] faster | -0.15% [-0.64, +0.11] noise | -0.04% [-0.83, -0.01] faster |

Paired `control` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| APInt/O0g | +2.20% [-25.94, +22.82] noise | -0.60% [-3.25, +0.70] noise | +0.00% [-3.78, +1.61] noise |
| APInt/O2 | +6.81% [+3.58, +13.63] slower | -0.04% [-0.64, +0.19] noise | +0.88% [-0.44, +3.47] noise |
| CommandLine/O0g | +0.08% [-31.33, +22.62] noise | +0.07% [-0.27, +0.43] noise | -1.32% [-1.86, -0.26] faster |
| CommandLine/O2 | +48.95% [-52.59, +176.39] noise | -0.00% [-0.27, +0.45] noise | -1.27% [-3.20, +0.11] noise |
| Verifier/O0g | -1.20% [-15.50, +0.11] noise | -0.02% [-0.05, +0.24] noise | -0.01% [-0.73, +0.46] noise |
| Verifier/O2 | -1.71% [-10.74, +66.21] noise | -0.13% [-1.11, -0.01] faster | -0.06% [-0.75, +1.49] noise |
| DAGCombiner/O0g | -0.85% [-35.13, +3.04] noise | +0.20% [-1.26, +0.42] noise | -0.08% [-0.35, +0.35] noise |
| DAGCombiner/O2 | -2.86% [-40.28, -0.42] faster | -0.16% [-0.86, +0.07] noise | -0.06% [-0.30, +0.07] noise |

## phase-irgen

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 650.55 | 1670.07 | 538.89 | 17.2% | 539.45 | 3791.46 | 71.9 |
| APInt/O2 | 5 | 759.61 | 1509.61 | 542.09 | 28.3% | 599.31 | 3712.39 | 66.6 |
| CommandLine/O0g | 5 | 1060.27 | 2338.03 | 899.91 | 15.1% | 1001.95 | 6769.62 | 128.9 |
| CommandLine/O2 | 5 | 1668.81 | 2243.45 | 921.55 | 37.0% | 1069.48 | 6461.29 | 114.8 |
| Verifier/O0g | 5 | 2926.00 | 3472.81 | 2342.02 | 18.6% | 2816.62 | 17824.07 | 327.2 |
| Verifier/O2 | 5 | 2477.36 | 5475.01 | 2115.79 | 14.6% | 2408.81 | 16489.76 | 277.1 |
| DAGCombiner/O0g | 5 | 6230.61 | 8779.39 | 3456.57 | 42.3% | 4254.36 | 27500.23 | 501.7 |
| DAGCombiner/O2 | 5 | 5291.02 | 6197.17 | 3157.25 | 21.1% | 3909.63 | 25472.28 | 410.8 |

Toolchain `cand`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 577.70 | 1149.59 | 514.20 | 11.0% | 532.47 | 3772.34 | 71.8 |
| APInt/O2 | 5 | 782.77 | 1977.97 | 499.93 | 31.0% | 634.51 | 3712.56 | 68.5 |
| CommandLine/O0g | 5 | 1967.29 | 2564.98 | 896.54 | 31.1% | 1092.79 | 6762.96 | 128.1 |
| CommandLine/O2 | 5 | 2061.14 | 2455.30 | 884.69 | 23.4% | 1079.69 | 6471.25 | 114.5 |
| Verifier/O0g | 5 | 3609.27 | 3861.65 | 2318.91 | 8.1% | 2819.49 | 17826.99 | 327.9 |
| Verifier/O2 | 5 | 2513.08 | 4534.25 | 2064.16 | 17.9% | 2327.15 | 16513.67 | 276.5 |
| DAGCombiner/O0g | 5 | 6014.66 | 8106.94 | 3580.04 | 37.9% | 4312.91 | 27506.58 | 502.2 |
| DAGCombiner/O2 | 5 | 4841.83 | 8248.68 | 3188.47 | 33.4% | 3881.95 | 25476.13 | 411.3 |

Toolchain `control`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 624.78 | 1923.51 | 512.86 | 17.9% | 557.73 | 3784.75 | 71.7 |
| APInt/O2 | 5 | 702.33 | 2579.65 | 514.73 | 26.7% | 641.80 | 3677.82 | 68.0 |
| CommandLine/O0g | 5 | 2073.76 | 2481.22 | 885.24 | 20.8% | 1130.75 | 6768.82 | 128.5 |
| CommandLine/O2 | 5 | 1816.99 | 2159.11 | 894.00 | 21.7% | 1068.27 | 6454.52 | 114.9 |
| Verifier/O0g | 5 | 3123.72 | 4286.97 | 2306.39 | 26.2% | 2909.76 | 17833.67 | 326.5 |
| Verifier/O2 | 5 | 2712.74 | 4855.18 | 2118.15 | 21.9% | 2379.89 | 16534.37 | 277.2 |
| DAGCombiner/O0g | 5 | 5407.91 | 7617.27 | 3480.58 | 33.0% | 4423.93 | 27539.48 | 501.3 |
| DAGCombiner/O2 | 5 | 5361.04 | 6606.07 | 3193.90 | 27.9% | 3960.19 | 25489.05 | 411.6 |

Paired `cand` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| APInt/O0g | -8.46% [-45.63, -1.62] faster | +0.10% [-0.81, +0.40] noise | -0.24% [-3.13, +0.41] noise |
| APInt/O2 | -0.75% [-43.08, +145.43] noise | +0.02% [-0.24, +0.28] noise | +2.98% [+0.53, +3.62] slower |
| CommandLine/O0g | -0.38% [-13.70, +143.23] noise | -0.34% [-0.77, +0.80] noise | -0.44% [-1.91, +0.90] noise |
| CommandLine/O2 | +3.67% [-9.86, +25.80] noise | -0.03% [-0.23, +0.26] noise | -0.24% [-2.75, +0.92] noise |
| Verifier/O0g | +3.97% [-12.21, +33.33] noise | +0.12% [-0.57, +0.70] noise | -0.21% [-0.39, +0.87] noise |
| Verifier/O2 | +0.90% [-28.58, +5.11] noise | +0.18% [-0.20, +0.40] noise | +0.11% [-0.39, +0.26] noise |
| DAGCombiner/O0g | +3.57% [-10.84, +12.68] noise | +0.26% [-0.15, +0.70] noise | -0.41% [-0.98, +2.64] noise |
| DAGCombiner/O2 | +0.99% [-9.66, +39.62] noise | +0.06% [+0.02, +0.14] slower | +0.02% [-2.01, +0.45] noise |

Paired `control` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| APInt/O0g | -1.89% [-4.83, +28.31] noise | +0.08% [-0.73, +1.32] noise | -0.30% [-3.97, +0.00] noise |
| APInt/O2 | -2.90% [-57.67, +260.25] noise | -0.11% [-0.93, +0.12] noise | -0.02% [-0.32, +2.89] noise |
| CommandLine/O0g | +4.82% [-7.54, +95.59] noise | +0.01% [-0.82, +0.15] noise | +0.25% [-0.39, +1.06] noise |
| CommandLine/O2 | +1.43% [-14.72, +8.88] noise | -0.08% [-0.15, +0.14] noise | -0.04% [-1.77, +0.35] noise |
| Verifier/O0g | +6.76% [-9.46, +25.09] noise | +0.08% [-0.63, +0.27] noise | -0.04% [-0.62, +0.76] noise |
| Verifier/O2 | +4.08% [-21.69, +11.95] noise | +0.27% [+0.12, +1.19] slower | +0.45% [-0.57, +0.73] noise |
| DAGCombiner/O0g | +0.69% [-23.46, +23.96] noise | +0.22% [-0.09, +0.39] noise | +0.33% [-1.16, +0.36] noise |
| DAGCombiner/O2 | +2.89% [+1.16, +7.02] slower | +0.09% [-0.16, +0.37] noise | +0.13% [-0.30, +0.62] noise |

## phase-iropt

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 971.87 | 1984.63 | 500.07 | 48.5% | 702.90 | 3794.74 | 72.0 |
| APInt/O2 | 5 | 1157.16 | 2340.39 | 939.29 | 17.0% | 1096.93 | 7340.62 | 74.2 |
| CommandLine/O0g | 5 | 2102.88 | 2540.57 | 910.77 | 24.7% | 1227.18 | 6784.24 | 128.4 |
| CommandLine/O2 | 5 | 2324.53 | 2894.65 | 1427.04 | 28.4% | 1659.31 | 11013.72 | 124.7 |
| Verifier/O0g | 5 | 3082.94 | 6126.93 | 2286.69 | 25.8% | 2869.40 | 17881.48 | 326.3 |
| Verifier/O2 | 5 | 6096.83 | 10076.56 | 3582.01 | 39.7% | 4633.44 | 30019.44 | 284.5 |
| DAGCombiner/O0g | 5 | 5492.52 | 8737.86 | 3525.48 | 32.6% | 4247.76 | 27679.10 | 499.6 |
| DAGCombiner/O2 | 5 | 6998.52 | 11525.05 | 6585.30 | 5.9% | 6857.59 | 54716.86 | 449.2 |

Toolchain `cand`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 659.09 | 1820.72 | 544.73 | 17.4% | 579.24 | 3793.57 | 72.1 |
| APInt/O2 | 5 | 1060.77 | 2610.64 | 936.16 | 11.7% | 1010.14 | 7333.69 | 74.3 |
| CommandLine/O0g | 5 | 2147.35 | 3336.36 | 912.55 | 56.6% | 1113.87 | 6791.11 | 129.0 |
| CommandLine/O2 | 5 | 1953.06 | 3495.74 | 1378.03 | 29.4% | 1600.95 | 11007.67 | 124.8 |
| Verifier/O0g | 5 | 3266.68 | 4852.37 | 2317.36 | 24.1% | 2772.90 | 17887.25 | 326.5 |
| Verifier/O2 | 5 | 5757.65 | 10881.82 | 3545.46 | 34.8% | 4634.38 | 30084.10 | 284.3 |
| DAGCombiner/O0g | 5 | 5745.06 | 8485.60 | 3560.38 | 38.0% | 4417.66 | 27596.80 | 501.1 |
| DAGCombiner/O2 | 5 | 6777.85 | 10401.19 | 6602.89 | 2.6% | 6691.20 | 54728.23 | 450.1 |

Toolchain `control`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| APInt/O0g | 5 | 746.99 | 1823.64 | 504.23 | 30.3% | 633.88 | 3793.93 | 71.6 |
| APInt/O2 | 5 | 1411.02 | 2147.99 | 908.07 | 30.8% | 1192.49 | 7348.90 | 74.4 |
| CommandLine/O0g | 5 | 1998.75 | 2372.90 | 930.43 | 21.9% | 1150.81 | 6783.05 | 128.8 |
| CommandLine/O2 | 5 | 2727.51 | 3169.17 | 1413.59 | 19.3% | 1683.69 | 11019.76 | 124.4 |
| Verifier/O0g | 5 | 3000.90 | 4660.41 | 2331.28 | 22.3% | 2864.30 | 17900.94 | 326.4 |
| Verifier/O2 | 5 | 5356.52 | 10910.63 | 3590.88 | 33.0% | 4205.67 | 30129.17 | 282.5 |
| DAGCombiner/O0g | 5 | 5560.51 | 7462.17 | 3530.34 | 35.9% | 4323.35 | 27614.03 | 501.2 |
| DAGCombiner/O2 | 5 | 7018.32 | 11649.56 | 6572.31 | 6.4% | 6797.48 | 54727.38 | 444.2 |

Paired `cand` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| APInt/O0g | -1.44% [-60.16, +11.56] noise | -0.03% [-0.38, +0.04] noise | +0.04% [-3.38, +0.50] noise |
| APInt/O2 | +0.56% [-8.33, +33.53] noise | -0.09% [-0.35, +0.39] noise | +0.08% [-2.43, +2.24] noise |
| CommandLine/O0g | +2.11% [+0.01, +35.63] slower | -0.02% [-0.56, +0.48] noise | +0.33% [+0.13, +1.62] slower |
| CommandLine/O2 | +7.99% [-34.56, +45.59] noise | +0.00% [-0.05, +0.22] noise | +0.40% [-0.25, +0.91] noise |
| Verifier/O0g | -8.78% [-28.82, +8.51] noise | -0.03% [-1.88, +0.39] noise | +0.03% [-0.11, +0.50] noise |
| Verifier/O2 | -1.02% [-8.36, +10.99] noise | -0.03% [-0.22, +0.22] noise | -0.11% [-0.93, +0.59] noise |
| DAGCombiner/O0g | +1.20% [-11.01, +40.02] noise | -0.16% [-0.39, +0.12] noise | +0.17% [-0.99, +1.26] noise |
| DAGCombiner/O2 | -3.15% [-13.86, +0.27] noise | +0.03% [-0.12, +0.32] noise | +0.26% [+0.14, +1.48] slower |

Paired `control` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| APInt/O0g | -4.12% [-54.85, +4.18] noise | +0.20% [-0.02, +0.43] noise | -0.43% [-3.25, -0.04] faster |
| APInt/O2 | -3.32% [-9.85, +21.97] noise | -0.09% [-0.85, +0.11] noise | +0.74% [-1.56, +2.93] noise |
| CommandLine/O0g | -4.17% [-7.11, +2.79] noise | -0.02% [-0.43, +0.12] noise | +0.17% [-1.09, +1.43] noise |
| CommandLine/O2 | +11.84% [-8.62, +39.94] noise | -0.00% [-0.06, +0.13] noise | -0.23% [-0.70, +0.66] noise |
| Verifier/O0g | -6.45% [-51.87, +32.56] noise | -0.09% [-1.46, +0.11] noise | +0.02% [-0.44, +0.14] noise |
| Verifier/O2 | -0.08% [-12.14, +10.96] noise | -0.16% [-0.28, +0.57] noise | -0.84% [-1.63, +0.36] noise |
| DAGCombiner/O0g | +0.14% [-18.45, +9.20] noise | +0.02% [-0.24, +0.45] noise | +0.50% [-0.29, +1.14] noise |
| DAGCombiner/O2 | +0.28% [-6.94, +3.02] noise | -0.04% [-0.07, +0.27] noise | -0.78% [-2.81, +0.23] noise |

## Phase breakdown, toolchain `base`

Instructions retired (millions, p50) by differences between truncated pipelines of the same command.
Process startup is part of the first column; compare it with `startup/clang-empty-O0`.

| case | total | startup + parse + sema | IR generation | IR passes | code generation + object |
|---|--:|--:|--:|--:|--:|
| APInt/O0g | 4253 | 3501 (82%) | 291 (7%) | 3 (0%) | 459 (11%) |
| APInt/O2 | 10421 | 3483 (33%) | 229 (2%) | 3628 (35%) | 3081 (30%) |
| CommandLine/O0g | 8424 | 5564 (66%) | 1205 (14%) | 15 (0%) | 1639 (19%) |
| CommandLine/O2 | 13606 | 5562 (41%) | 900 (7%) | 4552 (33%) | 2592 (19%) |
| Verifier/O0g | 22787 | 13982 (61%) | 3842 (17%) | 57 (0%) | 4906 (22%) |
| Verifier/O2 | 37669 | 13969 (37%) | 2521 (7%) | 13530 (36%) | 7649 (20%) |
| DAGCombiner/O0g | 37843 | 21126 (56%) | 6374 (17%) | 179 (0%) | 10163 (27%) |
| DAGCombiner/O2 | 73915 | 21169 (29%) | 4303 (6%) | 29245 (40%) | 19199 (26%) |

## Phase breakdown, toolchain `cand`

Instructions retired (millions, p50) by differences between truncated pipelines of the same command.
Process startup is part of the first column; compare it with `startup/clang-empty-O0`.

| case | total | startup + parse + sema | IR generation | IR passes | code generation + object |
|---|--:|--:|--:|--:|--:|
| APInt/O0g | 4245 | 3506 (83%) | 267 (6%) | 21 (1%) | 451 (11%) |
| APInt/O2 | 10419 | 3478 (33%) | 235 (2%) | 3621 (35%) | 3085 (30%) |
| CommandLine/O0g | 8413 | 5582 (66%) | 1181 (14%) | 28 (0%) | 1621 (19%) |
| CommandLine/O2 | 13636 | 5589 (41%) | 882 (6%) | 4536 (33%) | 2629 (19%) |
| Verifier/O0g | 22777 | 13994 (61%) | 3833 (17%) | 60 (0%) | 4890 (21%) |
| Verifier/O2 | 37688 | 13954 (37%) | 2560 (7%) | 13570 (36%) | 7604 (20%) |
| DAGCombiner/O0g | 37774 | 21170 (56%) | 6337 (17%) | 90 (0%) | 10177 (27%) |
| DAGCombiner/O2 | 74005 | 21135 (29%) | 4341 (6%) | 29252 (40%) | 19277 (26%) |

## Phase breakdown, toolchain `control`

Instructions retired (millions, p50) by differences between truncated pipelines of the same command.
Process startup is part of the first column; compare it with `startup/clang-empty-O0`.

| case | total | startup + parse + sema | IR generation | IR passes | code generation + object |
|---|--:|--:|--:|--:|--:|
| APInt/O0g | 4246 | 3493 (82%) | 292 (7%) | 9 (0%) | 452 (11%) |
| APInt/O2 | 10428 | 3490 (33%) | 188 (2%) | 3671 (35%) | 3079 (30%) |
| CommandLine/O0g | 8429 | 5568 (66%) | 1201 (14%) | 14 (0%) | 1646 (20%) |
| CommandLine/O2 | 13633 | 5578 (41%) | 877 (6%) | 4565 (33%) | 2613 (19%) |
| Verifier/O0g | 22807 | 13976 (61%) | 3858 (17%) | 67 (0%) | 4906 (22%) |
| Verifier/O2 | 37694 | 13951 (37%) | 2583 (7%) | 13595 (36%) | 7564 (20%) |
| DAGCombiner/O0g | 37806 | 21146 (56%) | 6394 (17%) | 75 (0%) | 10192 (27%) |
| DAGCombiner/O2 | 73919 | 21142 (29%) | 4347 (6%) | 29238 (40%) | 19192 (26%) |

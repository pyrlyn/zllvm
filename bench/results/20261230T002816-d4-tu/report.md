# Benchmark run 20261230T002816

`tools/bench.zig`, 5 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: tu.
Commit `afd060911e277598a9ee5aa0ab118d5b8008a74c`; hashes, host and samples are in `raw.json`. Load 71.2 at the start, 71.2 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `base`

Geometric mean over the cases of (median of the side / median of `base`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| tu debug | zllvm | wall | 0.970 | 0 | 4 | 0 |
| tu debug | zllvm | instructions | 0.982 | 3 | 1 | 0 |
| tu debug | zllvm | peak memory | 0.857 | 4 | 0 | 0 |
| tu debug | control | wall | 0.973 | 0 | 4 | 0 |
| tu debug | control | instructions | 1.000 | 1 | 3 | 0 |
| tu debug | control | peak memory | 1.000 | 0 | 4 | 0 |
| tu release | zllvm | wall | 0.963 | 0 | 4 | 0 |
| tu release | zllvm | instructions | 0.997 | 3 | 1 | 0 |
| tu release | zllvm | peak memory | 0.948 | 4 | 0 | 0 |
| tu release | control | wall | 0.919 | 0 | 4 | 0 |
| tu release | control | instructions | 0.999 | 1 | 3 | 0 |
| tu release | control | peak memory | 1.055 | 0 | 3 | 1 |

## tu

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| APInt/debug | base | 65.09 | 144.85 | 618.06 | 16.5 | | | |
| APInt/debug | zllvm | 64.82 | 116.84 | 609.32 | 14.8 | 7.32% [-60.49, 87.75] noise | -1.67% [-13.22, 11.28] noise | -10.60% [-13.04, -6.82] faster |
| APInt/debug | control | 61.52 | 75.71 | 619.26 | 16.6 | -1.82% [-53.39, 11.62] noise | -0.07% [-11.19, 0.19] noise | -0.09% [-0.93, 3.03] noise |
| APInt/release | base | 1040.19 | 1101.61 | 7407.35 | 39.6 | | | |
| APInt/release | zllvm | 904.58 | 1108.27 | 7382.41 | 38.8 | -0.36% [-14.58, 7.36] noise | -0.29% [-1.03, 0.33] noise | -1.97% [-3.72, -0.56] faster |
| APInt/release | control | 885.87 | 1071.04 | 7401.25 | 40.0 | -2.63% [-16.66, 0.18] noise | -0.06% [-0.62, -0.03] faster | 2.01% [-3.21, 3.17] noise |
| CommandLine/debug | base | 197.87 | 211.20 | 2168.82 | 49.1 | | | |
| CommandLine/debug | zllvm | 203.48 | 314.16 | 2133.89 | 42.3 | -0.70% [-3.62, 65.36] noise | -1.72% [-1.93, -1.34] faster | -14.41% [-15.56, -11.45] faster |
| CommandLine/debug | control | 223.23 | 337.92 | 2171.30 | 49.4 | 4.92% [-1.53, 80.50] noise | 0.11% [-0.16, 0.39] noise | -0.28% [-1.81, 0.73] noise |
| CommandLine/release | base | 1067.95 | 1205.17 | 7719.22 | 58.8 | | | |
| CommandLine/release | zllvm | 1050.91 | 1150.08 | 7699.35 | 56.3 | -0.48% [-10.34, 4.76] noise | -0.27% [-0.29, -0.19] faster | -3.74% [-8.88, -2.73] faster |
| CommandLine/release | control | 928.48 | 1136.52 | 7711.72 | 58.9 | -2.34% [-20.79, 0.75] noise | -0.05% [-0.29, 0.01] noise | -1.25% [-3.26, 2.75] noise |
| Verifier/debug | base | 647.90 | 728.68 | 6627.62 | 162.6 | | | |
| Verifier/debug | zllvm | 609.75 | 816.83 | 6479.85 | 136.3 | -5.37% [-15.48, 17.03] noise | -2.23% [-2.49, -1.51] faster | -16.06% [-16.93, -14.09] faster |
| Verifier/debug | control | 625.82 | 738.55 | 6610.24 | 162.1 | -6.30% [-14.33, 21.94] noise | -0.19% [-0.29, -0.09] faster | -1.76% [-2.88, 3.13] noise |
| Verifier/release | base | 2513.01 | 3742.96 | 21224.50 | 107.2 | | | |
| Verifier/release | zllvm | 2516.79 | 3921.31 | 21179.03 | 98.3 | 0.29% [-0.47, 5.60] noise | -0.19% [-0.23, -0.12] faster | -8.70% [-9.41, -6.91] faster |
| Verifier/release | control | 2457.06 | 3832.59 | 21218.83 | 130.4 | 1.21% [-2.27, 8.43] noise | -0.03% [-0.07, 0.08] noise | 21.56% [2.26, 23.60] slower |
| DAGCombiner/debug | base | 1407.22 | 1704.47 | 13196.99 | 255.8 | | | |
| DAGCombiner/debug | zllvm | 1291.14 | 1990.04 | 12964.93 | 213.5 | -0.97% [-10.49, 26.78] noise | -1.72% [-1.76, -1.46] faster | -16.16% [-17.09, -15.75] faster |
| DAGCombiner/debug | control | 1223.76 | 1827.07 | 13201.14 | 254.6 | -3.17% [-13.04, 10.73] noise | -0.04% [-0.30, 0.12] noise | -0.46% [-0.52, 0.53] noise |
| DAGCombiner/release | base | 7050.89 | 10254.06 | 52917.01 | 233.3 | | | |
| DAGCombiner/release | zllvm | 7081.70 | 9103.76 | 52751.73 | 219.3 | -3.35% [-12.86, 0.44] noise | -0.32% [-0.57, -0.06] faster | -6.28% [-7.63, -3.71] faster |
| DAGCombiner/release | control | 6939.09 | 8635.22 | 52900.87 | 234.8 | -1.59% [-32.28, 3.07] noise | -0.01% [-0.25, 0.24] noise | -0.27% [-1.07, 5.67] noise |

## Sizes in bytes

All sides wrote identical objects for 8 of 8 programs and modes. Text is `__text`.

| program | side | object files | object text | executable | linked text |
|---|---|--:|--:|--:|--:|
| APInt/debug | all | 393416 | 66052 | 0 | 0 |
| APInt/release | all | 119752 | 94796 | 0 | 0 |
| CommandLine/debug | all | 1797888 | 211088 | 0 | 0 |
| CommandLine/release | all | 215232 | 96728 | 0 | 0 |
| Verifier/debug | all | 6709616 | 602788 | 0 | 0 |
| Verifier/release | all | 503392 | 243908 | 0 | 0 |
| DAGCombiner/debug | all | 11043248 | 1509652 | 0 | 0 |
| DAGCombiner/release | all | 1007000 | 677608 | 0 | 0 |

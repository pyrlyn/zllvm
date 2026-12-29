# Benchmark run 20261229T175725

`tools/bench.zig`, 5 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: tu.
Commit `4c766ff39ea218cc9949e3972cc9ea5dd57a4635`; hashes, host and samples are in `raw.json`. Load 3.8 at the start, 3.8 at most, on 16 cores.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `base`

Geometric mean over the cases of (median of the side / median of `base`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| tu debug | zllvm | wall | 0.963 | 1 | 3 | 0 |
| tu debug | zllvm | instructions | 0.961 | 4 | 0 | 0 |
| tu debug | zllvm | peak memory | 0.993 | 1 | 3 | 0 |
| tu debug | control | wall | 0.994 | 0 | 4 | 0 |
| tu debug | control | instructions | 1.000 | 0 | 4 | 0 |
| tu debug | control | peak memory | 0.999 | 0 | 4 | 0 |
| tu release | zllvm | wall | 0.978 | 2 | 2 | 0 |
| tu release | zllvm | instructions | 0.945 | 4 | 0 | 0 |
| tu release | zllvm | peak memory | 1.004 | 0 | 3 | 1 |
| tu release | control | wall | 1.007 | 0 | 4 | 0 |
| tu release | control | instructions | 1.000 | 0 | 4 | 0 |
| tu release | control | peak memory | 0.983 | 0 | 4 | 0 |

## tu

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| APInt/debug | base | 51.99 | 57.55 | 639.95 | 16.4 | | | |
| APInt/debug | zllvm | 50.55 | 57.77 | 616.49 | 16.4 | -2.39% [-4.32, 1.12] noise | -3.65% [-3.82, -3.27] faster | -1.31% [-2.20, 0.19] noise |
| APInt/debug | control | 51.63 | 61.01 | 640.11 | 16.4 | 0.29% [-2.03, 7.44] noise | 0.04% [-0.10, 0.15] noise | -0.10% [-4.49, 0.56] noise |
| APInt/release | base | 775.95 | 787.76 | 7832.67 | 37.7 | | | |
| APInt/release | zllvm | 742.42 | 764.33 | 7396.81 | 37.6 | -2.68% [-6.15, -0.34] faster | -5.55% [-5.61, -5.53] faster | -2.04% [-3.06, 2.08] noise |
| APInt/release | control | 773.23 | 798.57 | 7832.63 | 36.9 | 1.90% [-1.93, 3.87] noise | -0.01% [-0.04, 0.05] noise | -3.32% [-4.92, 6.96] noise |
| CommandLine/debug | base | 179.60 | 183.77 | 2265.22 | 48.3 | | | |
| CommandLine/debug | zllvm | 171.13 | 176.46 | 2164.74 | 48.2 | -4.39% [-7.60, -0.13] faster | -4.47% [-4.70, -4.00] faster | 0.16% [-0.78, 2.62] noise |
| CommandLine/debug | control | 179.16 | 186.66 | 2263.07 | 48.2 | -1.34% [-5.21, 5.25] noise | -0.10% [-0.30, 0.07] noise | -0.32% [-1.01, 0.91] noise |
| CommandLine/release | base | 803.99 | 845.42 | 8216.17 | 57.1 | | | |
| CommandLine/release | zllvm | 794.06 | 823.14 | 7701.60 | 56.9 | -0.15% [-8.22, 1.83] noise | -6.26% [-6.39, -6.16] faster | 0.55% [-6.33, 4.16] noise |
| CommandLine/release | control | 840.63 | 882.14 | 8216.00 | 56.7 | 2.15% [-1.37, 7.37] noise | -0.01% [-0.12, 0.04] noise | -0.42% [-4.82, 2.84] noise |
| Verifier/debug | base | 543.29 | 576.05 | 6880.21 | 160.8 | | | |
| Verifier/debug | zllvm | 512.97 | 534.36 | 6598.00 | 158.0 | -7.47% [-11.74, 1.99] noise | -4.09% [-4.19, -3.99] faster | -0.36% [-2.74, 0.13] noise |
| Verifier/debug | control | 523.15 | 561.46 | 6873.28 | 160.7 | -4.03% [-8.51, 2.43] noise | -0.10% [-0.16, 0.14] noise | 0.89% [-1.59, 1.46] noise |
| Verifier/release | base | 2108.11 | 2263.56 | 22521.66 | 107.0 | | | |
| Verifier/release | zllvm | 2132.18 | 2258.36 | 21193.72 | 109.1 | -1.65% [-4.21, 6.80] noise | -5.90% [-5.93, -5.88] faster | 3.11% [1.33, 4.29] slower |
| Verifier/release | control | 2112.05 | 2214.69 | 22527.10 | 103.7 | -0.21% [-3.18, 3.12] noise | 0.02% [-0.04, 0.04] noise | -3.09% [-4.19, 2.43] noise |
| DAGCombiner/debug | base | 1077.95 | 1107.63 | 13645.13 | 253.6 | | | |
| DAGCombiner/debug | zllvm | 1060.78 | 1139.99 | 13160.82 | 251.9 | -3.68% [-5.67, 7.60] noise | -3.54% [-3.63, -3.48] faster | -1.25% [-2.09, -0.19] faster |
| DAGCombiner/debug | control | 1100.96 | 1189.43 | 13645.74 | 253.6 | 0.75% [-0.24, 11.61] noise | -0.07% [-0.16, 0.13] noise | 0.44% [-1.50, 1.19] noise |
| DAGCombiner/release | base | 5659.27 | 5763.38 | 55116.57 | 237.9 | | | |
| DAGCombiner/release | zllvm | 5413.40 | 5491.44 | 52821.69 | 239.3 | -4.59% [-6.41, -2.54] faster | -4.14% [-4.23, -4.07] faster | 1.97% [-1.53, 3.54] noise |
| DAGCombiner/release | control | 5568.62 | 6041.52 | 55106.94 | 236.1 | -2.88% [-3.15, 8.70] noise | -0.01% [-0.10, 0.07] noise | -0.52% [-4.01, 4.83] noise |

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

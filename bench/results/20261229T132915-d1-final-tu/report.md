# Benchmark run 20261229T132915

`tools/bench.zig`, 3 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: tu.
Commit `7f991d0c4d6274dd3b85626976ded03b9a93d18a`; hashes, host and samples are in `raw.json`. Load 10.4 at the start, 10.4 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `base`

Geometric mean over the cases of (median of the side / median of `base`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| tu debug | zllvm | wall | 0.950 | 4 | 0 | 0 |
| tu debug | zllvm | instructions | 0.949 | 4 | 0 | 0 |
| tu debug | zllvm | peak memory | 0.985 | 2 | 2 | 0 |
| tu debug | control | wall | 1.022 | 0 | 3 | 1 |
| tu debug | control | instructions | 0.999 | 1 | 2 | 1 |
| tu debug | control | peak memory | 0.995 | 1 | 2 | 1 |
| tu release | zllvm | wall | 0.996 | 0 | 2 | 2 |
| tu release | zllvm | instructions | 0.987 | 4 | 0 | 0 |
| tu release | zllvm | peak memory | 0.982 | 2 | 2 | 0 |
| tu release | control | wall | 0.994 | 0 | 4 | 0 |
| tu release | control | instructions | 1.000 | 0 | 2 | 2 |
| tu release | control | peak memory | 0.990 | 2 | 2 | 0 |

## tu

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| APInt/debug | base | 71.18 | 72.03 | 784.45 | 17.2 | | | |
| APInt/debug | zllvm | 61.51 | 62.78 | 685.29 | 16.3 | -11.61% [-14.72, -10.44] faster | -12.64% [-12.81, -12.29] faster | -5.09% [-6.36, -2.51] faster |
| APInt/debug | control | 67.53 | 70.06 | 783.04 | 16.9 | -2.47% [-5.14, 1.01] noise | 0.00% [-0.22, 0.04] noise | -0.73% [-2.63, 0.37] noise |
| APInt/release | base | 813.91 | 825.41 | 7969.22 | 39.3 | | | |
| APInt/release | zllvm | 821.45 | 826.20 | 7832.04 | 38.2 | 0.93% [0.01, 2.10] slower | -1.72% [-1.72, -1.71] faster | -3.13% [-4.25, -1.37] faster |
| APInt/release | control | 815.37 | 847.55 | 7971.06 | 40.0 | 1.95% [-3.36, 4.57] noise | 0.03% [0.02, 0.04] slower | 1.55% [-4.21, 5.56] noise |
| CommandLine/debug | base | 203.87 | 207.40 | 2528.26 | 48.8 | | | |
| CommandLine/debug | zllvm | 193.97 | 196.18 | 2417.81 | 47.8 | -4.24% [-6.65, -3.65] faster | -4.32% [-4.39, -4.31] faster | -2.06% [-2.18, -1.89] faster |
| CommandLine/debug | control | 225.65 | 226.16 | 2525.40 | 48.8 | 8.59% [1.43, 10.96] slower | -0.08% [-0.11, 0.14] noise | 0.00% [-1.21, 2.76] noise |
| CommandLine/release | base | 864.45 | 869.40 | 8367.46 | 59.7 | | | |
| CommandLine/release | zllvm | 846.87 | 857.15 | 8214.36 | 57.4 | -0.71% [-2.79, 1.31] noise | -1.83% [-1.83, -1.73] faster | -5.27% [-7.25, -0.38] faster |
| CommandLine/release | control | 861.51 | 889.01 | 8365.47 | 57.3 | 3.06% [-1.22, 3.19] noise | -0.02% [-0.05, 0.03] noise | -3.80% [-4.05, -2.49] faster |
| Verifier/debug | base | 616.00 | 665.90 | 7473.10 | 161.2 | | | |
| Verifier/debug | zllvm | 614.49 | 632.45 | 7343.25 | 161.0 | -1.32% [-5.51, -0.25] faster | -1.81% [-4.26, -1.66] faster | -0.18% [-3.19, 0.73] noise |
| Verifier/debug | control | 627.52 | 634.59 | 7451.71 | 160.8 | 3.15% [-7.45, 4.28] noise | -0.22% [-2.90, -0.21] faster | -0.39% [-2.80, -0.27] faster |
| Verifier/release | base | 2276.33 | 2280.31 | 22746.81 | 107.9 | | | |
| Verifier/release | zllvm | 2292.99 | 2308.85 | 22524.29 | 106.6 | 0.54% [0.16, 1.51] slower | -1.00% [-1.01, -0.98] faster | -1.00% [-3.72, 0.22] noise |
| Verifier/release | control | 2275.02 | 2303.95 | 22765.25 | 104.6 | -0.25% [-1.82, 2.38] noise | 0.08% [0.06, 0.08] slower | -2.86% [-5.40, -0.01] faster |
| DAGCombiner/debug | base | 1238.56 | 1280.91 | 14718.42 | 253.1 | | | |
| DAGCombiner/debug | zllvm | 1228.24 | 1266.28 | 14569.09 | 255.9 | -1.18% [-2.30, -0.83] faster | -1.00% [-1.01, -0.91] faster | 1.00% [-0.38, 1.09] noise |
| DAGCombiner/debug | control | 1265.60 | 1291.67 | 14722.06 | 253.9 | -1.56% [-1.94, 4.52] noise | 0.03% [0.02, 0.09] slower | 0.30% [0.03, 1.74] slower |
| DAGCombiner/release | base | 5986.30 | 6104.14 | 55475.65 | 235.7 | | | |
| DAGCombiner/release | zllvm | 5909.53 | 6025.88 | 55127.35 | 237.6 | -2.14% [-3.40, 0.88] noise | -0.63% [-0.64, -0.52] faster | 1.94% [-0.53, 3.02] noise |
| DAGCombiner/release | control | 5861.85 | 6120.82 | 55473.72 | 239.8 | -2.47% [-4.17, 2.98] noise | 0.03% [-0.06, 0.05] noise | 1.68% [-1.24, 3.90] noise |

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

# Benchmark run 20261229T171518

`tools/bench.zig`, 5 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: tu.
Commit `2bea2161fa3eab3346ac057cbe1994a52ecaba44`; hashes, host and samples are in `raw.json`. Load 61.3 at the start, 61.3 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `base`

Geometric mean over the cases of (median of the side / median of `base`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| tu debug | zllvm | wall | 0.985 | 0 | 4 | 0 |
| tu debug | zllvm | instructions | 0.952 | 4 | 0 | 0 |
| tu debug | zllvm | peak memory | 0.989 | 0 | 4 | 0 |
| tu debug | control | wall | 1.026 | 0 | 4 | 0 |
| tu debug | control | instructions | 1.000 | 1 | 3 | 0 |
| tu debug | control | peak memory | 0.995 | 0 | 4 | 0 |
| tu release | zllvm | wall | 0.963 | 0 | 4 | 0 |
| tu release | zllvm | instructions | 0.937 | 4 | 0 | 0 |
| tu release | zllvm | peak memory | 1.072 | 0 | 3 | 1 |
| tu release | control | wall | 0.979 | 0 | 4 | 0 |
| tu release | control | instructions | 1.000 | 2 | 2 | 0 |
| tu release | control | peak memory | 0.998 | 2 | 2 | 0 |

## tu

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| APInt/debug | base | 76.24 | 80.71 | 642.19 | 16.6 | | | |
| APInt/debug | zllvm | 73.43 | 115.04 | 613.79 | 16.6 | -7.75% [-9.21, 63.00] noise | -4.44% [-4.66, -4.02] faster | -1.21% [-2.44, 2.73] noise |
| APInt/debug | control | 76.93 | 87.30 | 643.05 | 16.4 | -3.08% [-5.98, 14.85] noise | 0.05% [-0.17, 0.37] noise | 0.48% [-2.41, 1.72] noise |
| APInt/release | base | 1194.02 | 1358.49 | 7845.28 | 38.5 | | | |
| APInt/release | zllvm | 1154.03 | 1423.42 | 7361.82 | 39.3 | -7.72% [-12.99, 23.78] noise | -6.17% [-6.23, -6.15] faster | 3.20% [-2.03, 4.57] noise |
| APInt/release | control | 1335.84 | 2343.92 | 7840.83 | 38.6 | -2.64% [-9.16, 154.71] noise | -0.05% [-0.08, -0.00] faster | -0.40% [-2.10, 3.80] noise |
| CommandLine/debug | base | 256.80 | 469.52 | 2276.10 | 49.4 | | | |
| CommandLine/debug | zllvm | 268.24 | 311.75 | 2153.88 | 48.4 | 0.92% [-38.27, 4.45] noise | -5.21% [-5.62, -5.20] faster | -1.65% [-3.96, 2.12] noise |
| CommandLine/debug | control | 263.69 | 430.25 | 2271.03 | 49.9 | 2.68% [-11.06, 20.60] noise | -0.18% [-0.32, -0.04] faster | 0.85% [-1.25, 3.61] noise |
| CommandLine/release | base | 1330.44 | 1571.10 | 8234.50 | 58.6 | | | |
| CommandLine/release | zllvm | 1321.69 | 1859.18 | 7637.96 | 59.9 | -3.19% [-13.63, 22.99] noise | -7.26% [-7.31, -7.03] faster | 1.88% [-0.75, 3.96] noise |
| CommandLine/release | control | 1200.30 | 1956.03 | 8228.45 | 57.7 | -8.42% [-14.84, 59.57] noise | -0.09% [-0.23, -0.03] faster | -1.52% [-1.67, -0.24] faster |
| Verifier/debug | base | 830.31 | 1016.35 | 6910.37 | 164.7 | | | |
| Verifier/debug | zllvm | 774.13 | 1048.02 | 6554.10 | 161.7 | 1.64% [-7.83, 16.77] noise | -5.04% [-5.25, -4.97] faster | -0.08% [-2.03, 0.43] noise |
| Verifier/debug | control | 798.06 | 1143.59 | 6899.86 | 161.7 | 7.65% [-9.39, 13.49] noise | -0.15% [-0.36, 0.04] noise | -1.82% [-4.05, 0.63] noise |
| Verifier/release | base | 3389.83 | 4207.94 | 22557.51 | 104.4 | | | |
| Verifier/release | zllvm | 3315.26 | 4603.63 | 21002.32 | 131.9 | -2.20% [-11.70, 9.73] noise | -6.89% [-6.92, -6.50] faster | 25.77% [21.80, 28.56] slower |
| Verifier/release | control | 3259.17 | 5191.23 | 22543.94 | 105.7 | -0.12% [-18.23, 31.50] noise | -0.03% [-0.08, 0.18] noise | 1.29% [-3.27, 3.85] noise |
| DAGCombiner/debug | base | 1685.02 | 2136.32 | 13672.77 | 254.4 | | | |
| DAGCombiner/debug | zllvm | 1687.95 | 2327.14 | 13083.12 | 253.6 | 12.59% [-28.20, 22.88] noise | -4.22% [-4.58, -4.16] faster | -0.43% [-0.61, 1.80] noise |
| DAGCombiner/debug | control | 1878.12 | 2715.63 | 13679.76 | 254.8 | 24.26% [-5.23, 27.80] noise | 0.06% [-0.25, 0.23] noise | 0.16% [-1.04, 1.38] noise |
| DAGCombiner/release | base | 9549.42 | 11280.21 | 55155.53 | 235.7 | | | |
| DAGCombiner/release | zllvm | 8730.33 | 9631.13 | 52434.75 | 236.0 | -12.66% [-18.72, 3.03] noise | -4.97% [-5.04, -4.92] faster | -1.14% [-1.55, 2.56] noise |
| DAGCombiner/release | control | 9053.42 | 11147.02 | 55167.08 | 233.9 | 1.09% [-16.80, 10.97] noise | -0.00% [-0.09, 0.08] noise | -0.80% [-1.45, -0.44] faster |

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

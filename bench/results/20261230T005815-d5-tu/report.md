# Benchmark run 20261230T005815

`tools/bench.zig`, 5 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: tu.
Commit `2913ddb881495013f3c0a555bfdf5823a35ffbc9`; hashes, host and samples are in `raw.json`. Load 25.3 at the start, 25.3 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `base`

Geometric mean over the cases of (median of the side / median of `base`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| tu debug | zllvm | wall | 0.723 | 4 | 0 | 0 |
| tu debug | zllvm | instructions | 0.711 | 4 | 0 | 0 |
| tu debug | zllvm | peak memory | 1.005 | 0 | 4 | 0 |
| tu debug | control | wall | 0.989 | 0 | 4 | 0 |
| tu debug | control | instructions | 1.000 | 0 | 4 | 0 |
| tu debug | control | peak memory | 1.003 | 0 | 4 | 0 |
| tu release | zllvm | wall | 0.766 | 4 | 0 | 0 |
| tu release | zllvm | instructions | 0.741 | 4 | 0 | 0 |
| tu release | zllvm | peak memory | 0.998 | 0 | 3 | 1 |
| tu release | control | wall | 1.001 | 0 | 4 | 0 |
| tu release | control | instructions | 1.000 | 1 | 3 | 0 |
| tu release | control | peak memory | 1.015 | 0 | 3 | 1 |

## tu

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| APInt/debug | base | 49.30 | 51.16 | 605.36 | 14.8 | | | |
| APInt/debug | zllvm | 37.60 | 38.16 | 439.98 | 14.9 | -24.02% [-26.01, -21.94] faster | -27.29% [-27.49, -27.24] faster | 0.74% [-0.31, 1.51] noise |
| APInt/debug | control | 49.20 | 49.40 | 605.54 | 14.9 | -0.27% [-4.18, 0.65] noise | 0.07% [-0.19, 0.15] noise | 1.15% [-0.64, 2.05] noise |
| APInt/release | base | 761.52 | 888.31 | 7376.75 | 37.4 | | | |
| APInt/release | zllvm | 576.32 | 615.04 | 5377.07 | 36.2 | -26.22% [-35.89, -19.98] faster | -27.11% [-27.12, -27.09] faster | -3.22% [-5.40, 1.01] noise |
| APInt/release | control | 752.84 | 783.70 | 7373.82 | 37.1 | 2.09% [-16.39, 3.91] noise | -0.02% [-0.07, -0.01] faster | -1.65% [-5.89, 1.45] noise |
| CommandLine/debug | base | 167.08 | 192.75 | 2127.55 | 41.1 | | | |
| CommandLine/debug | zllvm | 116.29 | 138.24 | 1500.26 | 41.7 | -29.23% [-31.95, -20.70] faster | -29.48% [-29.58, -29.20] faster | 0.64% [-0.15, 3.09] noise |
| CommandLine/debug | control | 162.48 | 192.62 | 2127.44 | 41.3 | -0.53% [-5.10, 4.40] noise | -0.03% [-0.10, 0.10] noise | -0.23% [-1.13, 2.86] noise |
| CommandLine/release | base | 785.96 | 803.95 | 7688.07 | 54.1 | | | |
| CommandLine/release | zllvm | 594.92 | 632.16 | 5749.01 | 54.7 | -24.02% [-26.39, -17.39] faster | -25.22% [-25.31, -25.16] faster | 1.10% [-4.36, 4.60] noise |
| CommandLine/release | control | 798.09 | 849.15 | 7686.98 | 54.9 | 1.05% [-2.80, 11.33] noise | -0.01% [-0.01, 0.02] noise | 1.44% [-2.20, 6.66] noise |
| Verifier/debug | base | 503.79 | 519.14 | 6468.13 | 135.5 | | | |
| Verifier/debug | zllvm | 350.97 | 390.89 | 4508.48 | 135.7 | -29.54% [-32.43, -21.97] faster | -30.30% [-30.49, -30.23] faster | 0.20% [-2.59, 2.42] noise |
| Verifier/debug | control | 497.10 | 525.15 | 6470.90 | 135.6 | -0.14% [-5.15, 7.15] noise | 0.05% [-0.01, 0.09] noise | 0.06% [-0.72, 2.42] noise |
| Verifier/release | base | 2049.02 | 2063.48 | 21148.06 | 97.6 | | | |
| Verifier/release | zllvm | 1558.76 | 1574.56 | 15713.22 | 98.4 | -23.68% [-24.54, -23.06] faster | -25.69% [-25.73, -25.68] faster | 0.72% [0.08, 1.61] slower |
| Verifier/release | control | 2045.51 | 2073.28 | 21141.15 | 101.8 | -0.21% [-1.17, 1.69] noise | -0.02% [-0.13, 0.04] noise | 3.66% [-1.08, 28.72] noise |
| DAGCombiner/debug | base | 1020.93 | 1023.00 | 12926.10 | 210.3 | | | |
| DAGCombiner/debug | zllvm | 756.37 | 765.37 | 9234.14 | 211.0 | -25.91% [-28.82, -22.95] faster | -28.56% [-28.71, -28.53] faster | -0.01% [-0.65, 2.69] noise |
| DAGCombiner/debug | control | 1019.74 | 1027.11 | 12928.13 | 210.8 | 0.44% [-2.67, 2.52] noise | 0.01% [-0.07, 0.13] noise | 0.19% [-0.72, 1.47] noise |
| DAGCombiner/release | base | 5368.95 | 5374.47 | 52677.68 | 224.5 | | | |
| DAGCombiner/release | zllvm | 4230.68 | 4239.46 | 39230.11 | 225.3 | -21.27% [-21.48, -20.89] faster | -25.52% [-25.54, -25.46] faster | 0.14% [-0.86, 3.78] noise |
| DAGCombiner/release | control | 5371.21 | 5390.87 | 52658.03 | 227.0 | -0.03% [-0.13, 0.44] noise | -0.04% [-0.07, 0.02] noise | 1.11% [0.75, 4.94] slower |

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

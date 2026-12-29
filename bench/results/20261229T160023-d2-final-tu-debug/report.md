# Benchmark run 20261229T160023

`tools/bench.zig`, 5 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: tu; cases containing debug.
Commit `83fdc0733c5fed1bb520fb07d8bb16d65076a784`; hashes, host and samples are in `raw.json`. Load 59.0 at the start, 59.0 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `base`

Geometric mean over the cases of (median of the side / median of `base`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| tu debug | zllvm | wall | 0.965 | 0 | 4 | 0 |
| tu debug | zllvm | instructions | 0.936 | 4 | 0 | 0 |
| tu debug | zllvm | peak memory | 0.987 | 1 | 3 | 0 |
| tu debug | control | wall | 1.008 | 0 | 4 | 0 |
| tu debug | control | instructions | 0.999 | 0 | 4 | 0 |
| tu debug | control | peak memory | 0.993 | 0 | 4 | 0 |

## tu

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| APInt/debug | base | 98.62 | 124.18 | 687.57 | 16.8 | | | |
| APInt/debug | zllvm | 98.42 | 102.46 | 644.33 | 16.6 | -6.82% [-21.18, 17.87] noise | -6.34% [-6.51, -5.88] faster | 0.57% [-5.92, 2.21] noise |
| APInt/debug | control | 103.23 | 127.66 | 686.83 | 16.5 | 4.67% [-4.64, 16.81] noise | 0.03% [-0.27, 0.21] noise | -3.04% [-6.55, 3.06] noise |
| CommandLine/debug | base | 303.57 | 311.97 | 2430.93 | 49.4 | | | |
| CommandLine/debug | zllvm | 318.14 | 372.99 | 2275.98 | 48.7 | 4.80% [-17.84, 29.73] noise | -6.46% [-6.61, -6.04] faster | -0.63% [-3.51, 2.35] noise |
| CommandLine/debug | control | 287.98 | 354.39 | 2430.07 | 49.5 | -5.14% [-15.88, 40.44] noise | -0.10% [-0.24, 0.32] noise | 0.60% [-0.13, 0.88] noise |
| Verifier/debug | base | 856.01 | 1300.66 | 7368.79 | 162.9 | | | |
| Verifier/debug | zllvm | 871.86 | 898.96 | 6905.66 | 159.5 | 1.85% [-34.84, 3.02] noise | -6.27% [-6.65, -6.13] faster | -0.76% [-3.78, -0.20] faster |
| Verifier/debug | control | 845.51 | 992.88 | 7365.56 | 161.5 | -0.99% [-28.93, 4.72] noise | -0.12% [-0.26, 0.10] noise | -0.18% [-2.68, 1.33] noise |
| DAGCombiner/debug | base | 2020.21 | 2252.65 | 14646.14 | 253.5 | | | |
| DAGCombiner/debug | zllvm | 1641.93 | 2080.59 | 13697.62 | 253.2 | -21.46% [-28.81, 21.53] noise | -6.46% [-6.54, -6.32] faster | -0.23% [-0.53, 1.57] noise |
| DAGCombiner/debug | control | 2129.62 | 2277.14 | 14639.77 | 253.5 | -2.98% [-17.14, 20.59] noise | -0.07% [-0.18, 0.21] noise | -0.36% [-0.75, 1.79] noise |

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

# Benchmark run 20261229T133234

`tools/bench.zig`, 30 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: tu; cases containing APInt/release.
Commit `7f991d0c4d6274dd3b85626976ded03b9a93d18a`; hashes, host and samples are in `raw.json`. Load 7.4 at the start, 7.4 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `base`

Geometric mean over the cases of (median of the side / median of `base`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| tu release | zllvm | wall | 0.978 | 1 | 0 | 0 |
| tu release | zllvm | instructions | 0.983 | 1 | 0 | 0 |
| tu release | zllvm | peak memory | 0.981 | 1 | 0 | 0 |
| tu release | control | wall | 0.993 | 0 | 1 | 0 |
| tu release | control | instructions | 1.000 | 0 | 1 | 0 |
| tu release | control | peak memory | 0.993 | 0 | 1 | 0 |

## tu

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| APInt/release | base | 837.65 | 897.15 | 7969.98 | 39.4 | | | |
| APInt/release | zllvm | 818.88 | 879.35 | 7835.21 | 38.6 | -2.05% [-3.51, -0.95] faster | -1.69% [-1.73, -1.67] faster | -1.62% [-2.89, -0.42] faster |
| APInt/release | control | 831.64 | 894.42 | 7971.48 | 39.1 | -1.12% [-2.01, 0.36] noise | 0.02% [-0.00, 0.04] noise | 0.39% [-1.03, 0.85] noise |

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

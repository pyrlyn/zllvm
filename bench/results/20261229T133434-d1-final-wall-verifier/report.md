# Benchmark run 20261229T133434

`tools/bench.zig`, 15 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: tu; cases containing Verifier/release.
Commit `7f991d0c4d6274dd3b85626976ded03b9a93d18a`; hashes, host and samples are in `raw.json`. Load 7.2 at the start, 7.2 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `base`

Geometric mean over the cases of (median of the side / median of `base`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| tu release | zllvm | wall | 0.992 | 0 | 1 | 0 |
| tu release | zllvm | instructions | 0.990 | 1 | 0 | 0 |
| tu release | zllvm | peak memory | 0.995 | 0 | 1 | 0 |
| tu release | control | wall | 1.016 | 0 | 1 | 0 |
| tu release | control | instructions | 1.001 | 0 | 1 | 0 |
| tu release | control | peak memory | 0.989 | 0 | 1 | 0 |

## tu

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| Verifier/release | base | 2140.16 | 2280.44 | 22747.42 | 106.9 | | | |
| Verifier/release | zllvm | 2123.45 | 2199.49 | 22521.76 | 106.3 | -0.61% [-2.41, 0.24] noise | -0.98% [-1.02, -0.97] faster | -0.86% [-1.58, 0.30] noise |
| Verifier/release | control | 2173.49 | 2283.23 | 22763.37 | 105.7 | 0.87% [-0.06, 2.66] noise | 0.06% [-0.00, 0.08] noise | -1.80% [-2.84, 0.79] noise |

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

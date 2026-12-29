# Benchmark run 20261229T180237

`tools/bench.zig`, 25 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: tu; cases containing Verifier/release.
Commit `4c766ff39ea218cc9949e3972cc9ea5dd57a4635`; hashes, host and samples are in `raw.json`. Load 3.8 at the start, 3.8 at most, on 16 cores.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `base`

Geometric mean over the cases of (median of the side / median of `base`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| tu release | zllvm | wall | 0.973 | 1 | 0 | 0 |
| tu release | zllvm | instructions | 0.941 | 1 | 0 | 0 |
| tu release | zllvm | peak memory | 0.990 | 0 | 1 | 0 |
| tu release | control | wall | 1.004 | 0 | 1 | 0 |
| tu release | control | instructions | 1.000 | 0 | 1 | 0 |
| tu release | control | peak memory | 0.985 | 1 | 0 | 0 |

## tu

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| Verifier/release | base | 2135.28 | 2305.92 | 22525.42 | 107.5 | | | |
| Verifier/release | zllvm | 2076.94 | 2180.33 | 21195.38 | 106.4 | -2.89% [-4.69, -1.55] faster | -5.92% [-5.93, -5.90] faster | -1.16% [-1.93, 0.43] noise |
| Verifier/release | control | 2143.80 | 2251.51 | 22524.37 | 105.9 | 0.24% [-0.90, 1.22] noise | -0.02% [-0.04, 0.01] noise | -1.22% [-2.98, -0.37] faster |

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

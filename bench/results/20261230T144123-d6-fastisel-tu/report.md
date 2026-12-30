# Benchmark run 20261230T144123

`tools/bench.zig`, 3 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: tu; cases containing debug.
Commit `7580f25b88baedeabf9bdf2d23e03440c3966a2a`; hashes, host and samples are in `raw.json`. Load 46.2 at the start, 46.2 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `base`

Geometric mean over the cases of (median of the side / median of `base`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| tu debug | zllvm | wall | 1.058 | 1 | 2 | 1 |
| tu debug | zllvm | instructions | 0.923 | 3 | 0 | 1 |
| tu debug | zllvm | peak memory | 1.002 | 0 | 3 | 1 |
| tu debug | control | wall | 1.129 | 0 | 4 | 0 |
| tu debug | control | instructions | 0.999 | 1 | 3 | 0 |
| tu debug | control | peak memory | 0.988 | 1 | 3 | 0 |

## tu

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| APInt/debug | base | 72.38 | 138.42 | 609.63 | 15.1 | | | |
| APInt/debug | zllvm | 89.63 | 190.28 | 513.40 | 15.4 | 23.83% [-12.07, 38.22] noise | -15.78% [-16.03, -15.52] faster | 1.25% [0.72, 3.00] slower |
| APInt/debug | control | 79.06 | 84.10 | 608.67 | 14.8 | 7.25% [-41.92, 9.24] noise | -0.12% [-0.45, 0.03] noise | -1.77% [-2.77, 3.10] noise |
| CommandLine/debug | base | 268.47 | 422.48 | 2139.67 | 43.4 | | | |
| CommandLine/debug | zllvm | 235.33 | 277.76 | 1985.11 | 43.5 | -12.35% [-35.74, -2.36] faster | -7.24% [-7.26, -6.02] faster | 2.01% [-1.87, 2.50] noise |
| CommandLine/debug | control | 338.88 | 365.92 | 2137.50 | 42.7 | -1.14% [-16.08, 26.22] noise | -0.10% [-0.15, -0.05] faster | -1.37% [-5.36, 3.48] noise |
| Verifier/debug | base | 622.09 | 715.16 | 6508.21 | 136.8 | | | |
| Verifier/debug | zllvm | 690.83 | 752.83 | 5703.52 | 136.4 | 4.72% [-10.93, 16.58] noise | -12.35% [-12.45, -12.25] faster | -0.25% [-0.47, 0.60] noise |
| Verifier/debug | control | 785.28 | 837.56 | 6516.55 | 136.5 | 8.24% [-5.02, 42.33] noise | 0.05% [-0.21, 0.68] noise | -0.49% [-1.05, 2.05] noise |
| DAGCombiner/debug | base | 1290.42 | 2076.69 | 13005.59 | 213.6 | | | |
| DAGCombiner/debug | zllvm | 1343.62 | 2446.12 | 13756.30 | 212.3 | 5.16% [4.12, 18.69] slower | 5.81% [5.68, 5.97] slower | 0.14% [-0.71, 0.59] noise |
| DAGCombiner/debug | control | 1202.80 | 1885.67 | 12990.69 | 212.0 | -9.36% [-11.92, 0.91] noise | 0.07% [-0.27, 0.09] noise | -0.16% [-0.82, -0.09] faster |

## Sizes in bytes

All sides wrote identical objects for 4 of 8 programs and modes. Text is `__text`.

| program | side | object files | object text | executable | linked text |
|---|---|--:|--:|--:|--:|
| APInt/debug | base | 393416 | 66052 | 0 | 0 |
| APInt/debug | zllvm | 388008 | 61380 | 0 | 0 |
| APInt/debug | control | 393416 | 66052 | 0 | 0 |
| APInt/release | all | 119752 | 94796 | 0 | 0 |
| CommandLine/debug | base | 1797888 | 211088 | 0 | 0 |
| CommandLine/debug | zllvm | 1790832 | 204656 | 0 | 0 |
| CommandLine/debug | control | 1797888 | 211088 | 0 | 0 |
| CommandLine/release | all | 215232 | 96728 | 0 | 0 |
| Verifier/debug | base | 6709616 | 602788 | 0 | 0 |
| Verifier/debug | zllvm | 6676432 | 578744 | 0 | 0 |
| Verifier/debug | control | 6709616 | 602788 | 0 | 0 |
| Verifier/release | all | 503392 | 243908 | 0 | 0 |
| DAGCombiner/debug | base | 11043248 | 1509652 | 0 | 0 |
| DAGCombiner/debug | zllvm | 10970120 | 1444896 | 0 | 0 |
| DAGCombiner/debug | control | 11043248 | 1509652 | 0 | 0 |
| DAGCombiner/release | all | 1007000 | 677608 | 0 | 0 |

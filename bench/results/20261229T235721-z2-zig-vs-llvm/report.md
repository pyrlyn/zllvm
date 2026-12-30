# Benchmark run 20261229T235721

`tools/bench.zig`, 5 measured rounds after a warm-up round, process-cold with a warm page cache. Suites: compile; cases containing zig_.
Commit `a8ecec080cf8c828231b94e926996b5f98b6a488`; hashes, host and samples are in `raw.json`. Load 82.8 at the start, 82.8 at most, on 16 cores.

> **Contended run.** Wall and CPU time are not a clean baseline; instructions and peak memory are still comparable.

Wall time in ms, instructions in millions, peak footprint in MiB. A difference is the median of paired
differences with a bootstrap 95% interval; it counts only if the interval does not contain zero.

## Ratios to `llvm`

Geometric mean over the cases of (median of the side / median of `llvm`), and the cases by verdict.

| group | side | metric | ratio | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| compile debug | zllvm | wall | 0.922 | 1 | 2 | 0 |
| compile debug | zllvm | instructions | 0.965 | 3 | 0 | 0 |
| compile debug | zllvm | peak memory | 1.104 | 0 | 0 | 3 |
| compile release | zllvm | wall | 1.018 | 0 | 3 | 0 |
| compile release | zllvm | instructions | 0.942 | 3 | 0 | 0 |
| compile release | zllvm | peak memory | 1.154 | 0 | 0 | 3 |

## compile

| case | side | wall p50 | wall p95 | instr p50 | peak p50 | wall | instructions | peak memory |
|---|---|--:|--:|--:|--:|---|---|---|
| zig_lang/debug | llvm | 1186.30 | 1916.33 | 8946.57 | 130.0 | | | |
| zig_lang/debug | zllvm | 862.90 | 1032.63 | 8614.26 | 142.0 | -12.38% [-51.56, -1.89] faster | -3.71% [-4.94, -3.42] faster | 9.24% [7.02, 13.63] slower |
| zig_lang/release | llvm | 7119.69 | 11074.77 | 43165.01 | 171.4 | | | |
| zig_lang/release | zllvm | 6445.09 | 8425.99 | 40617.63 | 198.5 | -6.26% [-28.54, 9.09] noise | -5.86% [-5.91, -5.81] faster | 15.87% [14.23, 16.77] slower |
| zig_collections/debug | llvm | 1175.48 | 1477.69 | 8969.47 | 129.0 | | | |
| zig_collections/debug | zllvm | 1104.00 | 1777.54 | 8660.61 | 140.4 | -4.21% [-24.06, 27.49] noise | -3.35% [-3.74, -3.16] faster | 9.80% [6.16, 12.02] slower |
| zig_collections/release | llvm | 6483.09 | 9173.20 | 44656.20 | 175.0 | | | |
| zig_collections/release | zllvm | 7304.94 | 9361.09 | 42088.25 | 204.3 | 6.51% [-24.57, 27.35] noise | -5.76% [-5.78, -5.72] faster | 17.07% [12.94, 17.93] slower |
| zig_parser/debug | llvm | 1073.07 | 1587.86 | 10026.48 | 140.1 | | | |
| zig_parser/debug | zllvm | 1229.99 | 1549.41 | 9684.87 | 158.4 | 14.59% [-7.22, 28.29] noise | -3.43% [-3.46, -3.14] faster | 12.73% [11.68, 16.75] slower |
| zig_parser/release | llvm | 5980.21 | 8925.81 | 48156.00 | 198.5 | | | |
| zig_parser/release | zllvm | 6186.20 | 6748.06 | 45456.24 | 225.7 | -1.51% [-32.89, 14.30] noise | -5.60% [-5.68, -5.56] faster | 13.16% [12.27, 14.56] slower |

## Sizes in bytes

All sides wrote identical objects for 48 of 48 programs and modes. Text is `__text`.

| program | side | object files | object text | executable | linked text |
|---|---|--:|--:|--:|--:|
| int_arith/debug | all | 17024 | 5472 | 35096 | 5472 |
| int_arith/release | all | 6104 | 4040 | 33736 | 4040 |
| fp_arith/debug | all | 15296 | 4540 | 34968 | 4540 |
| fp_arith/release | all | 5184 | 3260 | 33640 | 3260 |
| abi/debug | all | 39184 | 10920 | 38544 | 10920 |
| abi/release | all | 16112 | 10048 | 34856 | 10048 |
| control_flow/debug | all | 19008 | 5712 | 36504 | 5712 |
| control_flow/release | all | 8056 | 4748 | 34224 | 4748 |
| memory/debug | all | 28904 | 9800 | 53176 | 9800 |
| memory/release | all | 14784 | 9348 | 51128 | 9348 |
| link/debug | all | 17648 | 1912 | 53472 | 1944 |
| link/release | all | 6728 | 1240 | 51064 | 1256 |
| cxx/debug | all | 634464 | 60676 | 278576 | 60840 |
| cxx/release | all | 31384 | 15672 | 75256 | 15720 |
| threads/debug | all | 11344 | 1732 | 51768 | 1732 |
| threads/release | all | 4520 | 1592 | 50696 | 1592 |
| vec/debug | all | 20456 | 6584 | 35120 | 6584 |
| vec/release | all | 11528 | 7728 | 33720 | 7728 |
| errors/debug | all | 12312 | 1808 | 35528 | 1808 |
| errors/release | all | 4160 | 1368 | 34296 | 1368 |
| nbody/debug | all | 9352 | 2344 | 34568 | 2344 |
| nbody/release | all | 4416 | 2100 | 33704 | 2100 |
| perm/debug | all | 5576 | 1040 | 34032 | 1040 |
| perm/release | all | 2112 | 884 | 33704 | 884 |
| mandel/debug | all | 5728 | 948 | 34216 | 948 |
| mandel/release | all | 1392 | 388 | 33512 | 388 |
| sha256/debug | all | 11328 | 2824 | 34792 | 2824 |
| sha256/release | all | 4552 | 2456 | 33768 | 2456 |
| lz/debug | all | 11616 | 2424 | 34704 | 2424 |
| lz/release | all | 3992 | 1460 | 33824 | 1460 |
| interp/debug | all | 8328 | 1512 | 34488 | 1512 |
| interp/release | all | 2608 | 736 | 33784 | 736 |
| matmul/debug | all | 8624 | 1720 | 34520 | 1720 |
| matmul/release | all | 2744 | 1164 | 33624 | 1164 |
| sort/debug | all | 11696 | 3316 | 35024 | 3316 |
| sort/release | all | 3448 | 2016 | 33768 | 2016 |
| hashmap/debug | all | 10952 | 2756 | 35080 | 2756 |
| hashmap/release | all | 3944 | 1804 | 33944 | 1804 |
| containers/debug | all | 675728 | 62768 | 275240 | 62768 |
| containers/release | all | 26656 | 14880 | 57464 | 14880 |
| blake3/debug | all | 405672 | 159824 | 203480 | 159824 |
| blake3/release | all | 27064 | 19316 | 51512 | 19316 |
| zig_lang/debug | all | 3790096 | 1287920 | 2269864 | 1422460 |
| zig_lang/release | all | 2283776 | 261136 | 729704 | 396132 |
| zig_collections/debug | all | 3771072 | 1297364 | 2252768 | 1431904 |
| zig_collections/release | all | 2319120 | 260868 | 710672 | 395864 |
| zig_parser/debug | all | 4158400 | 1471620 | 2477688 | 1606160 |
| zig_parser/release | all | 2776776 | 304676 | 769016 | 439736 |

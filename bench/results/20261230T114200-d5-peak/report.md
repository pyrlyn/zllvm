# D5, peak memory over signatures

`tools/peak.py`, base `03e31db`, candidate `2913ddb`. 12 signatures a side; 12 rounds for the empty module, 6, 4 or 2 for the others.

| case | base, MiB | candidate, MiB | difference, 95% interval | spread of base |
|---|--:|--:|--:|--:|
| empty.ll debug | 2.79 | 2.83 | +1.45% [+0.95, +1.92] | 2.0% |
| empty.ll release | 3.18 | 3.17 | -0.23% [-0.70, +0.31] | 2.0% |
| int_arith.debug.0.bc debug | 5.07 | 4.97 | -2.10% [-2.87, -1.28] | 3.6% |
| int_arith.release.0.bc release | 6.87 | 6.60 | -4.03% [-5.42, -2.74] | 6.1% |
| threads.debug.0.bc debug | 4.47 | 4.36 | -2.35% [-3.73, -1.04] | 5.4% |
| threads.release.0.bc release | 5.85 | 5.50 | -5.90% [-6.75, -5.07] | 3.5% |
| perm.release.0.bc release | 5.99 | 5.80 | -3.17% [-4.35, -1.88] | 6.2% |
| control_flow.release.0.bc release | 7.89 | 7.70 | -2.47% [-3.92, -0.96] | 6.9% |
| cxx.debug.0.bc debug | 17.77 | 17.47 | -1.68% [-2.57, -0.81] | 4.0% |
| containers.debug.0.bc debug | 17.97 | 17.85 | -0.63% [-1.82, +0.55] | 5.5% |
| memory.release.0.bc release | 11.24 | 11.08 | -1.44% [-2.87, -0.04] | 7.7% |
| zig_lang.debug.0.bc debug | 130.38 | 129.45 | -0.71% [-1.75, +0.32] | 3.8% |
| zig_lang.release.0.bc release | 190.38 | 189.36 | -0.53% [-1.18, +0.12] | 3.4% |

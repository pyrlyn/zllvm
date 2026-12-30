# D4, peak memory over signatures

`tools/peak.py`, base `9eb66f1`, candidate `afd0609`. 12 signatures a side; 12 rounds for the empty module, 6, 4 or 2 for the others.

| case | base, MiB | candidate, MiB | difference, 95% interval | spread of base |
|---|--:|--:|--:|--:|
| empty.ll debug | 2.79 | 2.79 | +0.12% [-0.47, +0.73] | 2.8% |
| empty.ll release | 3.17 | 3.18 | +0.14% [-0.65, +1.03] | 4.0% |
| int_arith.debug.0.bc debug | 5.09 | 5.09 | -0.04% [-1.30, +1.37] | 8.7% |
| int_arith.release.0.bc release | 6.75 | 6.84 | +1.36% [-0.92, +3.79] | 14.2% |
| threads.debug.0.bc debug | 4.49 | 4.44 | -1.09% [-2.32, +0.09] | 3.7% |
| threads.release.0.bc release | 5.75 | 5.79 | +0.70% [-0.36, +1.80] | 4.9% |
| perm.release.0.bc release | 5.92 | 6.00 | +1.39% [-0.17, +2.94] | 6.3% |
| control_flow.release.0.bc release | 7.80 | 7.94 | +1.86% [-0.12, +3.85] | 11.6% |
| cxx.debug.0.bc debug | 20.03 | 17.73 | -11.50% [-12.67, -10.38] | 5.1% |
| containers.debug.0.bc debug | 20.36 | 18.01 | -11.56% [-12.54, -10.70] | 4.1% |
| memory.release.0.bc release | 11.11 | 11.32 | +1.88% [-0.15, +3.87] | 10.8% |
| zig_lang.debug.0.bc debug | 142.84 | 130.69 | -8.51% [-9.34, -7.74] | 4.9% |
| zig_lang.release.0.bc release | 194.76 | 190.04 | -2.43% [-3.14, -1.70] | 2.5% |

The same with 40 signatures a side and 5 rounds:

| case | base, MiB | candidate, MiB | difference, 95% interval | spread of base |
|---|--:|--:|--:|--:|
| control_flow.release.0.bc release | 7.87 | 7.82 | -0.60% [-1.58, +0.46] | 15.4% |
| int_arith.release.0.bc release | 6.78 | 6.78 | -0.01% [-0.97, +1.00] | 14.8% |
| memory.release.0.bc release | 11.15 | 11.17 | +0.19% [-0.81, +1.22] | 13.5% |
| perm.release.0.bc release | 5.96 | 5.96 | -0.01% [-0.78, +0.75] | 6.8% |

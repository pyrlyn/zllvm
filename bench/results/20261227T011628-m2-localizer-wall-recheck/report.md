# Benchmark run 2026-12-27T01:16:28+00:00

- Host: Mac15,9, Apple M3 Max, 16 cores, 64 GiB, macOS 27.0.1 26A434
- Xcode: Xcode 27.3, Build version 27C47; SDK: `/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX27.3.sdk`; system linker: @(#)PROGRAM:ld PROJECT:ld-27200
- Repository commit: `962c73bea42e2cfabb91c86d88b71c6ade1001ff` (with uncommitted changes)
- LLVM pin: llvmorg-23.1.8 `8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3`
- Toolchain `base`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-release/bin`; clang sha256 `f53d56c7b4edda8d`
- Toolchain `cand`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-candidate/bin`; clang sha256 `17bdd2b4c2085b73`
- Toolchain `candcopy1`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-controlc1/bin`; clang sha256 `9fb240d0420258f6`
- Toolchain `control`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-control/bin`; clang sha256 `f75f3aac6ed99481`
- Toolchain `control2`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-control2/bin`; clang sha256 `d994cf21e479931c`
- Protocol: 30 measured rounds after 1 warm-up round; process-cold, page-cache-warm; suites: startup,micro,kernels,phases
- 1-minute load average: 34.5 at start, 21.6 at end, peak 34.5

> **Contended run.** Load exceeded 4 on 16 cores, so wall-clock and CPU-time figures are inflated and
> are not a clean baseline. Instructions retired and peak memory are still comparable between runs.

Units: wall and CPU in milliseconds, instructions in millions, peak memory footprint in MiB. `noise` is the median
absolute deviation of wall time as a percentage of its median.

## Verdicts against `base`

Cases by verdict of the paired comparison. A control (`toolchain/control.sh`) is the baseline's code under another
code signature: what a control shows too is not an effect of a change.

| toolchain | metric | cases | faster | noise | slower |
|---|---|--:|--:|--:|--:|
| cand | wall | 6 | 0 | 5 | 1 |
| cand | instructions | 6 | 0 | 6 | 0 |
| cand | peak memory | 6 | 1 | 4 | 1 |
| candcopy1 | wall | 6 | 0 | 6 | 0 |
| candcopy1 | instructions | 6 | 0 | 6 | 0 |
| candcopy1 | peak memory | 6 | 1 | 3 | 2 |
| control | wall | 6 | 0 | 6 | 0 |
| control | instructions | 6 | 0 | 6 | 0 |
| control | peak memory | 6 | 2 | 3 | 1 |
| control2 | wall | 6 | 0 | 4 | 2 |
| control2 | instructions | 6 | 1 | 4 | 1 |
| control2 | peak memory | 6 | 0 | 5 | 1 |

## compile

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| fp_arith/O2 | 30 | 61.45 | 258.27 | 54.26 | 7.2% | 54.30 | 518.43 | 11.0 |
| nbody/O0g | 30 | 37.09 | 142.22 | 32.35 | 11.3% | 30.56 | 275.90 | 9.5 |

Toolchain `cand`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| fp_arith/O2 | 30 | 62.34 | 215.19 | 55.11 | 7.1% | 54.94 | 518.68 | 11.1 |
| nbody/O0g | 30 | 37.00 | 191.33 | 32.28 | 9.7% | 31.53 | 276.03 | 9.5 |

Toolchain `candcopy1`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| fp_arith/O2 | 30 | 61.86 | 228.79 | 55.34 | 7.5% | 55.34 | 519.14 | 11.1 |
| nbody/O0g | 30 | 35.87 | 163.08 | 31.41 | 8.0% | 30.95 | 275.67 | 9.5 |

Toolchain `control`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| fp_arith/O2 | 30 | 61.50 | 195.95 | 56.02 | 7.8% | 54.71 | 518.41 | 11.0 |
| nbody/O0g | 30 | 36.63 | 149.41 | 32.94 | 6.9% | 30.73 | 275.78 | 9.4 |

Toolchain `control2`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| fp_arith/O2 | 30 | 62.11 | 140.76 | 57.23 | 7.0% | 54.92 | 518.34 | 11.1 |
| nbody/O0g | 30 | 37.91 | 128.12 | 31.82 | 11.4% | 30.59 | 275.58 | 9.4 |

Paired `cand` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| fp_arith/O2 | +0.45% [-5.69, +3.09] noise | -0.01% [-0.05, +0.04] noise | +0.64% [+0.21, +1.15] slower |
| nbody/O0g | +0.96% [-4.62, +9.21] noise | +0.01% [-0.10, +0.11] noise | -0.16% [-0.98, +0.33] noise |

Paired `candcopy1` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| fp_arith/O2 | -0.19% [-5.19, +1.55] noise | +0.04% [-0.05, +0.13] noise | +1.49% [+0.92, +2.01] slower |
| nbody/O0g | +0.81% [-1.74, +4.25] noise | -0.04% [-0.25, +0.02] noise | +0.41% [-0.33, +1.15] noise |

Paired `control` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| fp_arith/O2 | -1.33% [-4.36, +2.28] noise | +0.00% [-0.03, +0.07] noise | +0.86% [+0.28, +1.63] slower |
| nbody/O0g | +1.65% [-4.25, +4.42] noise | -0.03% [-0.19, +0.16] noise | -1.39% [-1.71, -0.66] faster |

Paired `control2` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| fp_arith/O2 | +1.02% [+0.39, +2.52] slower | -0.04% [-0.06, +0.03] noise | +0.92% [+0.42, +2.21] slower |
| nbody/O0g | +0.86% [-5.81, +4.73] noise | -0.14% [-0.20, -0.06] faster | -0.33% [-1.39, +0.42] noise |

## phase-iropt

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| memory/O2 | 30 | 92.98 | 185.80 | 83.36 | 4.8% | 86.85 | 914.42 | 12.5 |
| hashmap/O0g | 30 | 32.29 | 96.16 | 27.28 | 9.8% | 26.75 | 240.60 | 7.7 |

Toolchain `cand`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| memory/O2 | 30 | 94.17 | 218.90 | 85.76 | 6.1% | 87.45 | 915.32 | 12.5 |
| hashmap/O0g | 30 | 32.64 | 73.21 | 28.40 | 8.8% | 26.89 | 240.75 | 7.7 |

Toolchain `candcopy1`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| memory/O2 | 30 | 93.35 | 359.89 | 83.70 | 5.2% | 87.10 | 915.79 | 12.6 |
| hashmap/O0g | 30 | 31.49 | 115.98 | 27.14 | 9.8% | 27.05 | 240.51 | 7.7 |

Toolchain `control`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| memory/O2 | 30 | 92.78 | 261.47 | 84.12 | 4.0% | 86.69 | 914.46 | 12.5 |
| hashmap/O0g | 30 | 32.50 | 93.10 | 27.78 | 11.5% | 26.84 | 240.67 | 7.7 |

Toolchain `control2`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| memory/O2 | 30 | 93.70 | 189.70 | 88.08 | 4.0% | 87.25 | 917.04 | 12.5 |
| hashmap/O0g | 30 | 33.08 | 116.77 | 28.20 | 11.5% | 26.81 | 240.56 | 7.7 |

Paired `cand` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| memory/O2 | +0.39% [-0.16, +3.67] noise | +0.00% [-0.31, +0.29] noise | -0.37% [-0.94, +1.37] noise |
| hashmap/O0g | -0.31% [-4.02, +3.04] noise | -0.01% [-0.08, +0.13] noise | -0.80% [-1.31, +0.00] noise |

Paired `candcopy1` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| memory/O2 | +2.42% [-1.03, +3.22] noise | +0.12% [-0.19, +0.34] noise | +1.01% [+0.25, +2.01] slower |
| hashmap/O0g | +1.34% [-2.74, +6.13] noise | +0.03% [-0.06, +0.12] noise | -0.30% [-0.61, +0.71] noise |

Paired `control` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| memory/O2 | +1.04% [-1.99, +3.29] noise | +0.14% [-0.12, +0.33] noise | -0.06% [-0.82, +0.82] noise |
| hashmap/O0g | -0.19% [-3.05, +3.77] noise | +0.02% [-0.14, +0.14] noise | -0.70% [-1.51, +0.41] noise |

Paired `control2` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| memory/O2 | +2.77% [-0.05, +4.49] noise | +0.29% [+0.06, +0.47] slower | +0.87% [-0.49, +1.57] noise |
| hashmap/O0g | +6.40% [+0.79, +14.14] slower | +0.03% [-0.10, +0.16] noise | -0.20% [-0.91, +0.50] noise |

## phase-irgen

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| threads/O0g | 30 | 35.17 | 144.11 | 29.31 | 12.4% | 29.62 | 265.79 | 8.3 |

Toolchain `cand`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| threads/O0g | 30 | 35.56 | 363.84 | 30.33 | 9.8% | 30.40 | 265.80 | 8.2 |

Toolchain `candcopy1`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| threads/O0g | 30 | 37.19 | 158.12 | 28.61 | 14.9% | 30.18 | 265.46 | 8.2 |

Toolchain `control`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| threads/O0g | 30 | 37.79 | 125.78 | 31.07 | 16.6% | 30.22 | 265.48 | 8.3 |

Toolchain `control2`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| threads/O0g | 30 | 38.62 | 110.95 | 32.05 | 15.2% | 30.29 | 266.15 | 8.3 |

Paired `cand` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| threads/O0g | +4.74% [+0.30, +9.77] slower | -0.10% [-0.21, +0.13] noise | -1.31% [-1.79, -0.56] faster |

Paired `candcopy1` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| threads/O0g | +1.39% [-4.71, +8.04] noise | -0.12% [-0.25, +0.09] noise | -0.66% [-1.58, -0.09] faster |

Paired `control` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| threads/O0g | +2.25% [-2.91, +9.13] noise | -0.09% [-0.14, +0.08] noise | -1.21% [-1.96, -0.38] faster |

Paired `control2` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| threads/O0g | +6.87% [-0.33, +11.77] noise | -0.03% [-0.10, +0.08] noise | -1.12% [-1.48, +0.47] noise |

## phase-syntax

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| vec/O2 | 30 | 106.30 | 263.88 | 99.82 | 4.5% | 99.58 | 1101.78 | 15.5 |

Toolchain `cand`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| vec/O2 | 30 | 106.98 | 277.69 | 100.92 | 3.9% | 99.80 | 1102.00 | 15.5 |

Toolchain `candcopy1`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| vec/O2 | 30 | 105.63 | 221.59 | 100.79 | 3.7% | 100.05 | 1102.54 | 15.6 |

Toolchain `control`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| vec/O2 | 30 | 105.79 | 230.00 | 98.32 | 3.7% | 100.08 | 1102.40 | 15.5 |

Toolchain `control2`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| vec/O2 | 30 | 105.89 | 208.32 | 99.04 | 4.5% | 101.11 | 1101.90 | 15.5 |

Paired `cand` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| vec/O2 | +1.70% [-0.35, +2.95] noise | +0.04% [-0.04, +0.08] noise | -0.30% [-1.14, +0.05] noise |

Paired `candcopy1` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| vec/O2 | +0.26% [-0.94, +2.25] noise | +0.09% [-0.06, +0.16] noise | -0.15% [-0.55, +0.61] noise |

Paired `control` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| vec/O2 | +0.42% [-2.25, +3.13] noise | +0.06% [-0.04, +0.13] noise | -0.35% [-0.80, +0.40] noise |

Paired `control2` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| vec/O2 | -0.09% [-1.16, +2.17] noise | +0.02% [-0.10, +0.12] noise | -0.00% [-0.55, +0.30] noise |

## Code size

Bytes of `__text` summed over the program's object files.

| program/config | base | cand | candcopy1 | control | control2 |
|---|--:|--:|--:|--:|--:|
| int_arith/O0g | 5472 | 5472 | 5472 | 5472 | 5472 |
| int_arith/O2 | 3792 | 3792 | 3792 | 3792 | 3792 |
| fp_arith/O0g | 4540 | 4540 | 4540 | 4540 | 4540 |
| fp_arith/O2 | 3260 | 3260 | 3260 | 3260 | 3260 |
| abi/O0g | 10920 | 10920 | 10920 | 10920 | 10920 |
| abi/O2 | 9772 | 9772 | 9772 | 9772 | 9772 |
| control_flow/O0g | 5712 | 5712 | 5712 | 5712 | 5712 |
| control_flow/O2 | 3520 | 3520 | 3520 | 3520 | 3520 |
| memory/O0g | 9800 | 9800 | 9800 | 9800 | 9800 |
| memory/O2 | 8044 | 8044 | 8044 | 8044 | 8044 |
| link/O0g | 1912 | 1912 | 1912 | 1912 | 1912 |
| link/O2 | 1240 | 1240 | 1240 | 1240 | 1240 |
| cxx/O0g | 60676 | 60676 | 60676 | 60676 | 60676 |
| cxx/O2 | 14488 | 14488 | 14488 | 14488 | 14488 |
| threads/O0g | 1732 | 1732 | 1732 | 1732 | 1732 |
| threads/O2 | 1584 | 1584 | 1584 | 1584 | 1584 |
| vec/O0g | 6584 | 6584 | 6584 | 6584 | 6584 |
| vec/O2 | 6300 | 6300 | 6300 | 6300 | 6300 |
| errors/O0g | 1808 | 1808 | 1808 | 1808 | 1808 |
| errors/O2 | 1296 | 1296 | 1296 | 1296 | 1296 |
| nbody/O0g | 2344 | 2344 | 2344 | 2344 | 2344 |
| nbody/O2 | 1436 | 1436 | 1436 | 1436 | 1436 |
| perm/O0g | 1040 | 1040 | 1040 | 1040 | 1040 |
| perm/O2 | 884 | 884 | 884 | 884 | 884 |
| mandel/O0g | 948 | 948 | 948 | 948 | 948 |
| mandel/O2 | 388 | 388 | 388 | 388 | 388 |
| sha256/O0g | 2824 | 2824 | 2824 | 2824 | 2824 |
| sha256/O2 | 2152 | 2152 | 2152 | 2152 | 2152 |
| lz/O0g | 2424 | 2424 | 2424 | 2424 | 2424 |
| lz/O2 | 1448 | 1448 | 1448 | 1448 | 1448 |
| interp/O0g | 1512 | 1512 | 1512 | 1512 | 1512 |
| interp/O2 | 736 | 736 | 736 | 736 | 736 |
| matmul/O0g | 1720 | 1720 | 1720 | 1720 | 1720 |
| matmul/O2 | 1164 | 1164 | 1164 | 1164 | 1164 |
| sort/O0g | 3316 | 3316 | 3316 | 3316 | 3316 |
| sort/O2 | 1964 | 1964 | 1964 | 1964 | 1964 |
| hashmap/O0g | 2756 | 2756 | 2756 | 2756 | 2756 |
| hashmap/O2 | 1744 | 1744 | 1744 | 1744 | 1744 |
| containers/O0g | 62768 | 62768 | 62768 | 62768 | 62768 |
| containers/O2 | 14368 | 14368 | 14368 | 14368 | 14368 |
| blake3/O0g | 159824 | 159824 | 159824 | 159824 | 159824 |
| blake3/O2 | 19320 | 19320 | 19320 | 19320 | 19320 |

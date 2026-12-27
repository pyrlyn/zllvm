# Benchmark run 2026-12-27T00:51:09+00:00

- Host: Mac15,9, Apple M3 Max, 16 cores, 64 GiB, macOS 27.0.1 26A434
- Xcode: Xcode 27.3, Build version 27C47; SDK: `/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX27.3.sdk`; system linker: @(#)PROGRAM:ld PROJECT:ld-27200
- Repository commit: `962c73bea42e2cfabb91c86d88b71c6ade1001ff` (with uncommitted changes)
- LLVM pin: llvmorg-23.1.8 `8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3`
- Toolchain `base`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-release/bin`; clang sha256 `f53d56c7b4edda8d`
- Toolchain `cand`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-candidate/bin`; clang sha256 `17bdd2b4c2085b73`
- Toolchain `control`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-control/bin`; clang sha256 `f75f3aac6ed99481`
- Toolchain `control2`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-control2/bin`; clang sha256 `d994cf21e479931c`
- Toolchain `control3`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-control3/bin`; clang sha256 `1cc7c29baa66b428`
- Toolchain `control4`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-control4/bin`; clang sha256 `8abcf27a215241d3`
- Protocol: 30 measured rounds after 1 warm-up round; process-cold, page-cache-warm; suites: startup,micro,kernels
- 1-minute load average: 9.7 at start, 9.5 at end, peak 9.8

> **Contended run.** Load exceeded 4 on 16 cores, so wall-clock and CPU-time figures are inflated and
> are not a clean baseline. Instructions retired and peak memory are still comparable between runs.

Units: wall and CPU in milliseconds, instructions in millions, peak memory footprint in MiB. `noise` is the median
absolute deviation of wall time as a percentage of its median.

## Verdicts against `base`

Cases by verdict of the paired comparison. A control (`toolchain/control.sh`) is the baseline's code under another
code signature: what a control shows too is not an effect of a change.

| toolchain | metric | cases | faster | noise | slower |
|---|---|--:|--:|--:|--:|
| cand | wall | 7 | 0 | 7 | 0 |
| cand | instructions | 7 | 0 | 6 | 1 |
| cand | peak memory | 7 | 0 | 1 | 6 |
| control | wall | 7 | 0 | 6 | 1 |
| control | instructions | 7 | 0 | 7 | 0 |
| control | peak memory | 7 | 0 | 6 | 1 |
| control2 | wall | 7 | 0 | 2 | 5 |
| control2 | instructions | 7 | 0 | 6 | 1 |
| control2 | peak memory | 7 | 0 | 5 | 2 |
| control3 | wall | 7 | 0 | 2 | 5 |
| control3 | instructions | 7 | 0 | 7 | 0 |
| control3 | peak memory | 7 | 0 | 4 | 3 |
| control4 | wall | 7 | 0 | 4 | 3 |
| control4 | instructions | 7 | 1 | 6 | 0 |
| control4 | peak memory | 7 | 2 | 4 | 1 |

## startup

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| llc--version | 30 | 6.69 | 7.80 | 5.57 | 5.7% | 4.99 | 48.09 | 2.4 |
| llc-empty-O0 | 30 | 7.29 | 8.37 | 6.42 | 4.3% | 5.66 | 52.64 | 2.8 |

Toolchain `cand`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| llc--version | 30 | 6.48 | 7.29 | 5.59 | 6.4% | 4.93 | 48.09 | 2.4 |
| llc-empty-O0 | 30 | 7.41 | 8.63 | 6.23 | 6.1% | 5.72 | 52.70 | 2.9 |

Toolchain `control`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| llc--version | 30 | 6.59 | 8.12 | 5.51 | 5.6% | 5.01 | 48.06 | 2.4 |
| llc-empty-O0 | 30 | 7.32 | 9.14 | 6.19 | 4.8% | 5.66 | 52.55 | 2.8 |

Toolchain `control2`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| llc--version | 30 | 6.82 | 8.09 | 5.77 | 4.6% | 4.98 | 48.07 | 2.4 |
| llc-empty-O0 | 30 | 7.59 | 8.75 | 6.57 | 4.3% | 5.71 | 52.62 | 2.8 |

Toolchain `control3`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| llc--version | 30 | 6.74 | 7.65 | 5.80 | 4.9% | 4.90 | 48.05 | 2.4 |
| llc-empty-O0 | 30 | 7.54 | 8.95 | 6.56 | 3.6% | 5.73 | 52.62 | 2.8 |

Toolchain `control4`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| llc--version | 30 | 6.78 | 7.81 | 5.97 | 4.0% | 4.91 | 48.01 | 2.4 |
| llc-empty-O0 | 30 | 7.64 | 10.39 | 6.78 | 5.6% | 5.69 | 52.63 | 2.8 |

Paired `cand` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| llc--version | -1.39% [-3.04, +0.06] noise | -0.00% [-0.25, +0.16] noise | +0.65% [+0.65, +0.65] slower |
| llc-empty-O0 | -0.55% [-2.88, +1.38] noise | +0.16% [-0.03, +0.44] noise | +1.66% [+1.10, +2.77] slower |

Paired `control` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| llc--version | +1.63% [-1.71, +5.47] noise | -0.18% [-0.37, +0.07] noise | +0.00% [+0.00, +0.00] noise |
| llc-empty-O0 | -1.38% [-3.71, +2.33] noise | +0.12% [-0.44, +0.23] noise | +1.11% [+0.55, +1.68] slower |

Paired `control2` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| llc--version | +7.07% [+2.20, +8.50] slower | -0.03% [-0.23, +0.20] noise | +0.65% [+0.65, +0.65] slower |
| llc-empty-O0 | +2.25% [+0.28, +3.24] slower | +0.04% [-0.05, +0.14] noise | +0.56% [+0.00, +1.13] noise |

Paired `control3` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| llc--version | +2.69% [+1.01, +6.30] slower | -0.08% [-0.36, +0.00] noise | +0.65% [+0.65, +0.65] slower |
| llc-empty-O0 | +3.31% [+1.13, +5.71] slower | +0.04% [-0.21, +0.19] noise | +0.56% [+0.00, +1.11] noise |

Paired `control4` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| llc--version | +2.46% [+1.40, +5.21] slower | -0.15% [-0.28, -0.04] faster | +0.65% [+0.65, +0.65] slower |
| llc-empty-O0 | +4.46% [+1.76, +5.79] slower | -0.03% [-0.17, +0.19] noise | +0.56% [+0.00, +1.39] noise |

## backend

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| errors/O0g | 30 | 10.60 | 33.50 | 9.34 | 4.2% | 8.73 | 76.07 | 4.7 |
| mandel/O0g | 30 | 9.37 | 10.76 | 8.43 | 4.4% | 7.67 | 66.90 | 4.5 |
| sha256/O0g | 30 | 11.00 | 12.95 | 9.96 | 5.2% | 9.04 | 81.37 | 4.9 |
| matmul/O0g | 30 | 9.97 | 10.96 | 9.09 | 5.3% | 8.32 | 72.55 | 4.7 |
| sort/O0g | 30 | 11.16 | 11.91 | 9.99 | 3.1% | 9.41 | 85.21 | 4.9 |

Toolchain `cand`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| errors/O0g | 30 | 10.81 | 19.67 | 9.37 | 5.4% | 8.82 | 76.11 | 4.8 |
| mandel/O0g | 30 | 9.51 | 18.19 | 8.63 | 3.9% | 7.72 | 67.07 | 4.6 |
| sha256/O0g | 30 | 10.92 | 13.40 | 9.88 | 3.7% | 9.15 | 81.39 | 5.0 |
| matmul/O0g | 30 | 10.09 | 10.98 | 8.84 | 4.3% | 8.33 | 72.69 | 4.8 |
| sort/O0g | 30 | 11.32 | 12.45 | 10.10 | 3.5% | 9.41 | 85.34 | 5.0 |

Toolchain `control`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| errors/O0g | 30 | 10.45 | 14.42 | 9.39 | 4.4% | 8.71 | 76.16 | 4.7 |
| mandel/O0g | 30 | 9.48 | 13.77 | 8.45 | 4.1% | 7.77 | 66.95 | 4.5 |
| sha256/O0g | 30 | 10.84 | 13.14 | 9.88 | 4.4% | 9.10 | 81.20 | 5.0 |
| matmul/O0g | 30 | 9.97 | 12.47 | 9.04 | 4.3% | 8.19 | 72.51 | 4.7 |
| sort/O0g | 30 | 10.94 | 13.07 | 10.12 | 3.1% | 9.34 | 85.20 | 4.9 |

Toolchain `control2`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| errors/O0g | 30 | 10.72 | 13.10 | 9.75 | 3.3% | 8.74 | 76.12 | 4.7 |
| mandel/O0g | 30 | 9.79 | 13.37 | 8.83 | 4.1% | 7.79 | 67.03 | 4.5 |
| sha256/O0g | 30 | 10.90 | 12.19 | 10.05 | 3.4% | 9.05 | 81.28 | 5.0 |
| matmul/O0g | 30 | 10.34 | 11.54 | 9.49 | 3.6% | 8.36 | 72.54 | 4.8 |
| sort/O0g | 30 | 11.31 | 13.68 | 10.31 | 3.2% | 9.30 | 85.19 | 4.9 |

Toolchain `control3`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| errors/O0g | 30 | 10.65 | 12.37 | 9.78 | 5.7% | 8.68 | 76.04 | 4.7 |
| mandel/O0g | 30 | 9.70 | 10.63 | 8.54 | 3.9% | 7.69 | 66.99 | 4.5 |
| sha256/O0g | 30 | 11.05 | 12.55 | 10.20 | 2.9% | 9.11 | 81.23 | 5.0 |
| matmul/O0g | 30 | 10.19 | 11.11 | 8.95 | 3.5% | 8.27 | 72.51 | 4.8 |
| sort/O0g | 30 | 11.56 | 13.26 | 10.26 | 5.7% | 9.36 | 85.24 | 5.0 |

Toolchain `control4`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| errors/O0g | 30 | 10.72 | 11.89 | 9.45 | 5.0% | 8.62 | 76.06 | 4.7 |
| mandel/O0g | 30 | 9.55 | 11.07 | 8.57 | 4.3% | 7.75 | 66.86 | 4.5 |
| sha256/O0g | 30 | 11.14 | 13.58 | 10.02 | 5.2% | 9.11 | 81.30 | 4.9 |
| matmul/O0g | 30 | 10.21 | 11.21 | 9.26 | 4.9% | 8.16 | 72.47 | 4.7 |
| sort/O0g | 30 | 11.37 | 12.43 | 9.93 | 3.7% | 9.35 | 85.16 | 4.9 |

Paired `cand` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| errors/O0g | +1.41% [-0.84, +4.17] noise | +0.02% [-0.08, +0.17] noise | +1.66% [+1.15, +1.99] slower |
| mandel/O0g | +2.35% [-0.61, +3.38] noise | +0.13% [+0.09, +0.26] slower | +2.30% [+1.40, +3.18] slower |
| sha256/O0g | +0.82% [-2.00, +3.07] noise | +0.02% [-0.11, +0.20] noise | +0.63% [-0.32, +0.95] noise |
| matmul/O0g | -0.31% [-2.13, +1.26] noise | +0.10% [-0.02, +0.24] noise | +1.67% [+0.82, +2.67] slower |
| sort/O0g | +0.52% [-0.82, +1.97] noise | +0.09% [-0.03, +0.31] noise | +1.43% [+0.64, +2.42] slower |

Paired `control` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| errors/O0g | +0.30% [-3.29, +4.25] noise | -0.03% [-0.16, +0.18] noise | +0.99% [-0.66, +1.35] noise |
| mandel/O0g | +2.87% [+0.50, +4.53] slower | +0.01% [-0.07, +0.11] noise | +0.17% [-0.35, +0.70] noise |
| sha256/O0g | +0.14% [-3.23, +2.17] noise | -0.07% [-0.25, +0.02] noise | +0.16% [-0.94, +1.57] noise |
| matmul/O0g | -0.37% [-2.83, +1.13] noise | -0.08% [-0.19, +0.00] noise | +0.33% [-0.83, +1.65] noise |
| sort/O0g | -0.83% [-2.15, +1.59] noise | -0.03% [-0.12, +0.09] noise | +0.16% [-0.48, +0.64] noise |

Paired `control2` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| errors/O0g | +3.97% [+0.43, +5.15] slower | -0.03% [-0.15, +0.23] noise | +0.66% [+0.00, +1.51] noise |
| mandel/O0g | +3.94% [+2.10, +6.47] slower | +0.18% [+0.05, +0.33] slower | +0.35% [+0.00, +1.75] noise |
| sha256/O0g | +0.73% [-1.18, +1.51] noise | -0.01% [-0.14, +0.10] noise | +0.00% [-0.63, +1.11] noise |
| matmul/O0g | +3.41% [+0.09, +5.33] slower | -0.04% [-0.27, +0.17] noise | +1.66% [+0.50, +2.18] slower |
| sort/O0g | +1.83% [-1.12, +3.80] noise | -0.07% [-0.13, +0.07] noise | +0.48% [-0.63, +1.12] noise |

Paired `control3` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| errors/O0g | +2.36% [-2.01, +4.91] noise | +0.02% [-0.29, +0.22] noise | +0.33% [-0.33, +1.49] noise |
| mandel/O0g | +3.56% [+2.74, +5.89] slower | +0.05% [-0.03, +0.25] noise | +1.05% [-0.52, +2.10] noise |
| sha256/O0g | +2.15% [-1.45, +4.56] noise | -0.09% [-0.15, +0.05] noise | +0.95% [+0.00, +2.73] noise |
| matmul/O0g | +2.71% [+0.23, +4.10] slower | -0.12% [-0.25, +0.08] noise | +1.65% [+0.49, +2.31] slower |
| sort/O0g | +2.81% [+0.24, +5.32] slower | +0.01% [-0.16, +0.16] noise | +1.28% [+0.31, +1.93] slower |

Paired `control4` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| errors/O0g | +0.84% [-2.35, +4.99] noise | -0.05% [-0.20, +0.07] noise | -0.17% [-0.66, +0.67] noise |
| mandel/O0g | +2.09% [+0.48, +4.75] slower | -0.09% [-0.30, +0.06] noise | -0.35% [-1.04, +0.70] noise |
| sha256/O0g | +1.94% [-0.11, +4.29] noise | -0.06% [-0.16, +0.02] noise | -0.78% [-1.28, -0.16] faster |
| matmul/O0g | +0.76% [-1.61, +3.86] noise | -0.20% [-0.43, +0.01] noise | -0.99% [-1.33, -0.34] faster |
| sort/O0g | +0.68% [-1.14, +2.55] noise | -0.05% [-0.14, +0.09] noise | +0.00% [-0.32, +0.97] noise |

## Code size

Bytes of `__text` summed over the program's object files.

| program/config | base | cand | control | control2 | control3 | control4 |
|---|--:|--:|--:|--:|--:|--:|
| int_arith/O0g | 5472 | 5472 | 5472 | 5472 | 5472 | 5472 |
| int_arith/O2 | 3792 | 3792 | 3792 | 3792 | 3792 | 3792 |
| fp_arith/O0g | 4540 | 4540 | 4540 | 4540 | 4540 | 4540 |
| fp_arith/O2 | 3260 | 3260 | 3260 | 3260 | 3260 | 3260 |
| abi/O0g | 10920 | 10920 | 10920 | 10920 | 10920 | 10920 |
| abi/O2 | 9772 | 9772 | 9772 | 9772 | 9772 | 9772 |
| control_flow/O0g | 5712 | 5712 | 5712 | 5712 | 5712 | 5712 |
| control_flow/O2 | 3520 | 3520 | 3520 | 3520 | 3520 | 3520 |
| memory/O0g | 9800 | 9800 | 9800 | 9800 | 9800 | 9800 |
| memory/O2 | 8044 | 8044 | 8044 | 8044 | 8044 | 8044 |
| link/O0g | 1912 | 1912 | 1912 | 1912 | 1912 | 1912 |
| link/O2 | 1240 | 1240 | 1240 | 1240 | 1240 | 1240 |
| cxx/O0g | 60676 | 60676 | 60676 | 60676 | 60676 | 60676 |
| cxx/O2 | 14488 | 14488 | 14488 | 14488 | 14488 | 14488 |
| threads/O0g | 1732 | 1732 | 1732 | 1732 | 1732 | 1732 |
| threads/O2 | 1584 | 1584 | 1584 | 1584 | 1584 | 1584 |
| vec/O0g | 6584 | 6584 | 6584 | 6584 | 6584 | 6584 |
| vec/O2 | 6300 | 6300 | 6300 | 6300 | 6300 | 6300 |
| errors/O0g | 1808 | 1808 | 1808 | 1808 | 1808 | 1808 |
| errors/O2 | 1296 | 1296 | 1296 | 1296 | 1296 | 1296 |
| nbody/O0g | 2344 | 2344 | 2344 | 2344 | 2344 | 2344 |
| nbody/O2 | 1436 | 1436 | 1436 | 1436 | 1436 | 1436 |
| perm/O0g | 1040 | 1040 | 1040 | 1040 | 1040 | 1040 |
| perm/O2 | 884 | 884 | 884 | 884 | 884 | 884 |
| mandel/O0g | 948 | 948 | 948 | 948 | 948 | 948 |
| mandel/O2 | 388 | 388 | 388 | 388 | 388 | 388 |
| sha256/O0g | 2824 | 2824 | 2824 | 2824 | 2824 | 2824 |
| sha256/O2 | 2152 | 2152 | 2152 | 2152 | 2152 | 2152 |
| lz/O0g | 2424 | 2424 | 2424 | 2424 | 2424 | 2424 |
| lz/O2 | 1448 | 1448 | 1448 | 1448 | 1448 | 1448 |
| interp/O0g | 1512 | 1512 | 1512 | 1512 | 1512 | 1512 |
| interp/O2 | 736 | 736 | 736 | 736 | 736 | 736 |
| matmul/O0g | 1720 | 1720 | 1720 | 1720 | 1720 | 1720 |
| matmul/O2 | 1164 | 1164 | 1164 | 1164 | 1164 | 1164 |
| sort/O0g | 3316 | 3316 | 3316 | 3316 | 3316 | 3316 |
| sort/O2 | 1964 | 1964 | 1964 | 1964 | 1964 | 1964 |
| hashmap/O0g | 2756 | 2756 | 2756 | 2756 | 2756 | 2756 |
| hashmap/O2 | 1744 | 1744 | 1744 | 1744 | 1744 | 1744 |
| containers/O0g | 62768 | 62768 | 62768 | 62768 | 62768 | 62768 |
| containers/O2 | 14368 | 14368 | 14368 | 14368 | 14368 | 14368 |
| blake3/O0g | 159824 | 159824 | 159824 | 159824 | 159824 | 159824 |
| blake3/O2 | 19320 | 19320 | 19320 | 19320 | 19320 | 19320 |

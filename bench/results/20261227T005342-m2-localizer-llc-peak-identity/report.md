# Benchmark run 2026-12-27T00:53:42+00:00

- Host: Mac15,9, Apple M3 Max, 16 cores, 64 GiB, macOS 27.0.1 26A434
- Xcode: Xcode 27.3, Build version 27C47; SDK: `/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX27.3.sdk`; system linker: @(#)PROGRAM:ld PROJECT:ld-27200
- Repository commit: `962c73bea42e2cfabb91c86d88b71c6ade1001ff` (with uncommitted changes)
- LLVM pin: llvmorg-23.1.8 `8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3`
- Toolchain `base`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-release/bin`; clang sha256 `f53d56c7b4edda8d`
- Toolchain `cand`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-candidate/bin`; clang sha256 `17bdd2b4c2085b73`
- Toolchain `candcopy1`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-controlc1/bin`; clang sha256 `9fb240d0420258f6`
- Toolchain `candcopy2`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-controlc2/bin`; clang sha256 `2f0eeddb55fc69b8`
- Toolchain `candcopy3`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-controlc3/bin`; clang sha256 `a223f6de2f0e1bad`
- Toolchain `control`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-control/bin`; clang sha256 `f75f3aac6ed99481`
- Toolchain `control2`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-control2/bin`; clang sha256 `d994cf21e479931c`
- Toolchain `control3`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-control3/bin`; clang sha256 `1cc7c29baa66b428`
- Protocol: 30 measured rounds after 1 warm-up round; process-cold, page-cache-warm; suites: startup,micro,kernels
- 1-minute load average: 8.2 at start, 6.3 at end, peak 8.2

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
| cand | instructions | 6 | 0 | 3 | 3 |
| cand | peak memory | 6 | 0 | 2 | 4 |
| candcopy1 | wall | 6 | 0 | 2 | 4 |
| candcopy1 | instructions | 6 | 0 | 6 | 0 |
| candcopy1 | peak memory | 6 | 0 | 3 | 3 |
| candcopy2 | wall | 6 | 0 | 3 | 3 |
| candcopy2 | instructions | 6 | 0 | 6 | 0 |
| candcopy2 | peak memory | 6 | 1 | 4 | 1 |
| candcopy3 | wall | 6 | 0 | 3 | 3 |
| candcopy3 | instructions | 6 | 0 | 6 | 0 |
| candcopy3 | peak memory | 6 | 1 | 5 | 0 |
| control | wall | 6 | 0 | 6 | 0 |
| control | instructions | 6 | 0 | 6 | 0 |
| control | peak memory | 6 | 0 | 5 | 1 |
| control2 | wall | 6 | 0 | 6 | 0 |
| control2 | instructions | 6 | 0 | 6 | 0 |
| control2 | peak memory | 6 | 0 | 5 | 1 |
| control3 | wall | 6 | 0 | 5 | 1 |
| control3 | instructions | 6 | 0 | 6 | 0 |
| control3 | peak memory | 6 | 0 | 1 | 5 |

## startup

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| llc-empty-O0 | 30 | 7.11 | 10.03 | 6.42 | 6.0% | 5.47 | 52.59 | 2.8 |

Toolchain `cand`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| llc-empty-O0 | 30 | 7.24 | 9.43 | 6.39 | 5.7% | 5.49 | 52.63 | 2.9 |

Toolchain `candcopy1`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| llc-empty-O0 | 30 | 7.35 | 8.88 | 6.60 | 5.2% | 5.45 | 52.50 | 2.8 |

Toolchain `candcopy2`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| llc-empty-O0 | 30 | 7.37 | 9.38 | 6.65 | 3.5% | 5.53 | 52.44 | 2.8 |

Toolchain `candcopy3`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| llc-empty-O0 | 30 | 7.36 | 7.82 | 6.68 | 2.8% | 5.54 | 52.53 | 2.8 |

Toolchain `control`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| llc-empty-O0 | 30 | 7.17 | 8.68 | 6.54 | 3.2% | 5.56 | 52.58 | 2.8 |

Toolchain `control2`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| llc-empty-O0 | 30 | 7.02 | 7.94 | 6.49 | 2.8% | 5.39 | 52.58 | 2.8 |

Toolchain `control3`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| llc-empty-O0 | 30 | 7.08 | 9.69 | 6.33 | 2.6% | 5.51 | 52.52 | 2.8 |

Paired `cand` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| llc-empty-O0 | -0.23% [-4.03, +4.55] noise | +0.09% [-0.27, +0.14] noise | +2.24% [+1.67, +2.83] slower |

Paired `candcopy1` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| llc-empty-O0 | +4.11% [-0.64, +6.58] noise | -0.07% [-0.29, +0.00] noise | +1.69% [+1.11, +2.27] slower |

Paired `candcopy2` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| llc-empty-O0 | +3.29% [-1.02, +6.56] noise | -0.21% [-0.36, +0.03] noise | +0.56% [+0.00, +1.69] noise |

Paired `candcopy3` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| llc-empty-O0 | +3.31% [-4.96, +6.02] noise | -0.14% [-0.35, +0.00] noise | +0.56% [-0.56, +2.31] noise |

Paired `control` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| llc-empty-O0 | +1.02% [-4.12, +4.23] noise | -0.01% [-0.23, +0.06] noise | +1.69% [+1.39, +2.26] slower |

Paired `control2` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| llc-empty-O0 | -0.97% [-2.98, +0.97] noise | -0.06% [-0.23, +0.08] noise | +1.12% [+0.00, +1.70] noise |

Paired `control3` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| llc-empty-O0 | -0.41% [-4.73, +3.89] noise | -0.14% [-0.32, +0.08] noise | +1.11% [+0.28, +2.82] slower |

## backend

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| errors/O0g | 30 | 10.06 | 11.21 | 9.40 | 2.3% | 8.34 | 75.92 | 4.7 |
| mandel/O0g | 30 | 9.35 | 11.63 | 8.54 | 4.3% | 7.46 | 66.94 | 4.5 |
| sha256/O0g | 30 | 10.64 | 11.45 | 9.99 | 3.7% | 8.91 | 81.14 | 4.9 |
| matmul/O0g | 30 | 9.77 | 12.75 | 9.04 | 5.1% | 8.01 | 72.39 | 4.7 |
| sort/O0g | 30 | 10.72 | 13.63 | 10.11 | 1.5% | 9.03 | 85.10 | 4.9 |

Toolchain `cand`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| errors/O0g | 30 | 10.14 | 10.93 | 9.50 | 3.0% | 8.42 | 76.08 | 4.7 |
| mandel/O0g | 30 | 9.22 | 11.22 | 8.63 | 3.1% | 7.52 | 67.04 | 4.5 |
| sha256/O0g | 30 | 10.57 | 11.96 | 9.81 | 2.5% | 8.86 | 81.21 | 5.0 |
| matmul/O0g | 30 | 9.76 | 12.32 | 9.20 | 3.7% | 8.04 | 72.46 | 4.7 |
| sort/O0g | 30 | 10.90 | 12.33 | 10.09 | 4.3% | 9.02 | 85.24 | 5.0 |

Toolchain `candcopy1`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| errors/O0g | 30 | 10.38 | 10.91 | 9.59 | 2.5% | 8.41 | 76.03 | 4.7 |
| mandel/O0g | 30 | 9.64 | 12.13 | 8.98 | 2.8% | 7.53 | 66.91 | 4.5 |
| sha256/O0g | 30 | 11.10 | 11.85 | 10.29 | 2.8% | 8.84 | 81.16 | 4.9 |
| matmul/O0g | 30 | 10.02 | 10.70 | 9.39 | 3.2% | 8.00 | 72.38 | 4.7 |
| sort/O0g | 30 | 11.04 | 12.59 | 10.26 | 3.2% | 9.07 | 85.11 | 4.8 |

Toolchain `candcopy2`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| errors/O0g | 30 | 10.25 | 11.33 | 9.60 | 3.3% | 8.35 | 75.88 | 4.7 |
| mandel/O0g | 30 | 9.64 | 10.34 | 8.72 | 3.8% | 7.60 | 66.98 | 4.5 |
| sha256/O0g | 30 | 10.85 | 12.31 | 10.36 | 3.6% | 8.81 | 81.14 | 4.9 |
| matmul/O0g | 30 | 9.98 | 12.21 | 9.23 | 2.1% | 8.00 | 72.39 | 4.7 |
| sort/O0g | 30 | 11.22 | 12.92 | 10.38 | 3.7% | 9.13 | 85.07 | 4.9 |

Toolchain `candcopy3`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| errors/O0g | 30 | 10.40 | 11.32 | 9.81 | 2.7% | 8.35 | 75.94 | 4.6 |
| mandel/O0g | 30 | 9.36 | 10.28 | 8.94 | 3.6% | 7.48 | 66.85 | 4.5 |
| sha256/O0g | 30 | 10.90 | 13.24 | 10.20 | 2.1% | 8.83 | 81.11 | 4.9 |
| matmul/O0g | 30 | 9.91 | 13.34 | 9.19 | 2.3% | 7.90 | 72.35 | 4.7 |
| sort/O0g | 30 | 11.08 | 11.59 | 10.18 | 2.4% | 9.15 | 85.08 | 4.8 |

Toolchain `control`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| errors/O0g | 30 | 10.22 | 11.44 | 9.37 | 3.7% | 8.34 | 75.99 | 4.6 |
| mandel/O0g | 30 | 9.39 | 10.76 | 8.68 | 3.4% | 7.53 | 66.78 | 4.5 |
| sha256/O0g | 30 | 10.65 | 13.77 | 9.82 | 2.9% | 8.82 | 81.13 | 4.9 |
| matmul/O0g | 30 | 9.86 | 13.92 | 8.65 | 4.3% | 8.00 | 72.43 | 4.7 |
| sort/O0g | 30 | 10.83 | 11.71 | 9.95 | 1.7% | 9.08 | 85.07 | 4.9 |

Toolchain `control2`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| errors/O0g | 30 | 10.13 | 12.02 | 9.55 | 2.9% | 8.37 | 76.02 | 4.7 |
| mandel/O0g | 30 | 9.27 | 12.00 | 8.77 | 2.9% | 7.52 | 66.91 | 4.5 |
| sha256/O0g | 30 | 10.52 | 12.56 | 9.64 | 3.8% | 8.77 | 81.16 | 4.9 |
| matmul/O0g | 30 | 9.80 | 12.97 | 8.67 | 3.8% | 8.02 | 72.38 | 4.7 |
| sort/O0g | 30 | 10.90 | 14.23 | 10.07 | 2.8% | 9.07 | 85.17 | 4.9 |

Toolchain `control3`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| errors/O0g | 30 | 10.10 | 11.29 | 9.48 | 3.8% | 8.43 | 75.95 | 4.7 |
| mandel/O0g | 30 | 9.35 | 9.93 | 8.50 | 3.8% | 7.44 | 66.86 | 4.5 |
| sha256/O0g | 30 | 10.63 | 12.53 | 10.00 | 1.7% | 8.87 | 81.11 | 5.0 |
| matmul/O0g | 30 | 9.81 | 12.51 | 9.24 | 4.0% | 7.97 | 72.32 | 4.7 |
| sort/O0g | 30 | 10.76 | 11.74 | 10.02 | 2.3% | 9.13 | 85.07 | 4.9 |

Paired `cand` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| errors/O0g | +1.37% [+0.36, +3.18] slower | +0.20% [+0.07, +0.24] slower | +1.35% [+0.00, +1.86] noise |
| mandel/O0g | +0.62% [-2.75, +3.18] noise | +0.19% [+0.08, +0.26] slower | +2.48% [+0.70, +3.49] slower |
| sha256/O0g | -0.71% [-2.85, +1.88] noise | +0.08% [-0.01, +0.17] noise | +0.96% [-0.31, +2.58] noise |
| matmul/O0g | +1.16% [-2.05, +2.60] noise | +0.06% [-0.09, +0.19] noise | +1.51% [+0.99, +2.03] slower |
| sort/O0g | -0.07% [-1.82, +2.57] noise | +0.10% [+0.04, +0.23] slower | +2.10% [+1.60, +2.56] slower |

Paired `candcopy1` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| errors/O0g | +3.19% [+2.54, +4.88] slower | +0.06% [-0.17, +0.31] noise | +0.00% [-0.34, +0.67] noise |
| mandel/O0g | +4.34% [+1.70, +6.22] slower | -0.00% [-0.23, +0.22] noise | +1.04% [+0.35, +1.94] slower |
| sha256/O0g | +3.10% [+1.23, +6.75] slower | -0.01% [-0.21, +0.15] noise | -0.63% [-1.41, +0.80] noise |
| matmul/O0g | +1.71% [-1.06, +4.01] noise | -0.05% [-0.21, +0.12] noise | +1.00% [+0.34, +1.68] slower |
| sort/O0g | +2.00% [+0.33, +3.33] slower | -0.03% [-0.17, +0.13] noise | -1.45% [-1.93, +0.00] noise |

Paired `candcopy2` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| errors/O0g | +2.50% [+1.08, +4.95] slower | -0.04% [-0.13, +0.15] noise | +0.00% [-0.67, +0.69] noise |
| mandel/O0g | +3.81% [-0.30, +5.10] noise | +0.04% [-0.12, +0.28] noise | +1.04% [+0.52, +1.76] slower |
| sha256/O0g | +1.96% [-0.32, +4.16] noise | -0.03% [-0.20, +0.15] noise | -1.30% [-2.33, -0.32] faster |
| matmul/O0g | +2.32% [+0.03, +6.30] slower | -0.05% [-0.15, +0.10] noise | +1.00% [+0.00, +2.17] noise |
| sort/O0g | +4.45% [+1.28, +7.11] slower | -0.02% [-0.22, +0.14] noise | -0.32% [-1.61, +0.96] noise |

Paired `candcopy3` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| errors/O0g | +3.31% [+1.64, +5.30] slower | -0.05% [-0.13, +0.19] noise | -0.50% [-2.00, +0.83] noise |
| mandel/O0g | +1.86% [-1.94, +4.82] noise | -0.06% [-0.23, +0.07] noise | +0.52% [-1.05, +1.41] noise |
| sha256/O0g | +3.10% [+2.24, +6.05] slower | -0.03% [-0.15, +0.05] noise | -0.63% [-1.27, +0.16] noise |
| matmul/O0g | +1.74% [-1.75, +5.68] noise | -0.09% [-0.21, +0.03] noise | +0.00% [-0.83, +0.84] noise |
| sort/O0g | +2.55% [+0.89, +5.59] slower | -0.04% [-0.13, +0.07] noise | -0.96% [-1.61, -0.32] faster |

Paired `control` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| errors/O0g | +0.90% [-0.16, +4.74] noise | +0.08% [-0.07, +0.21] noise | +0.00% [-0.50, +0.84] noise |
| mandel/O0g | +0.15% [-2.68, +2.41] noise | -0.04% [-0.25, +0.04] noise | +0.53% [-0.87, +1.40] noise |
| sha256/O0g | -0.62% [-2.54, +4.64] noise | +0.02% [-0.15, +0.13] noise | +0.00% [-0.32, +0.80] noise |
| matmul/O0g | +3.10% [-0.45, +6.85] noise | +0.02% [-0.13, +0.12] noise | +0.34% [-0.83, +1.18] noise |
| sort/O0g | +0.97% [-0.73, +2.01] noise | -0.05% [-0.20, +0.07] noise | +0.00% [-0.48, +0.32] noise |

Paired `control2` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| errors/O0g | +1.57% [-0.31, +3.63] noise | +0.12% [-0.03, +0.21] noise | +1.17% [+0.50, +2.04] slower |
| mandel/O0g | +0.50% [-3.42, +3.17] noise | -0.01% [-0.12, +0.13] noise | +0.00% [-0.69, +0.53] noise |
| sha256/O0g | +0.01% [-3.32, +3.41] noise | +0.02% [-0.14, +0.20] noise | +0.16% [-0.63, +1.28] noise |
| matmul/O0g | +1.86% [-0.04, +4.45] noise | -0.07% [-0.22, +0.13] noise | +0.66% [+0.00, +2.20] noise |
| sort/O0g | +0.79% [-1.41, +3.78] noise | -0.03% [-0.14, +0.17] noise | +0.79% [-0.32, +1.28] noise |

Paired `control3` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| errors/O0g | +2.18% [+0.12, +3.46] slower | +0.09% [-0.05, +0.17] noise | +1.00% [+0.00, +2.05] noise |
| mandel/O0g | -0.30% [-2.37, +1.12] noise | -0.02% [-0.11, +0.05] noise | +1.41% [+0.35, +2.08] slower |
| sha256/O0g | +0.51% [-1.19, +2.55] noise | -0.03% [-0.18, +0.03] noise | +1.11% [+0.31, +2.95] slower |
| matmul/O0g | +2.40% [-4.13, +5.42] noise | -0.07% [-0.26, +0.07] noise | +1.83% [+0.50, +2.35] slower |
| sort/O0g | -0.68% [-2.21, +2.29] noise | -0.00% [-0.21, +0.09] noise | +0.65% [+0.32, +1.76] slower |

## Code size

Bytes of `__text` summed over the program's object files.

| program/config | base | cand | candcopy1 | candcopy2 | candcopy3 | control | control2 | control3 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| int_arith/O0g | 5472 | 5472 | 5472 | 5472 | 5472 | 5472 | 5472 | 5472 |
| int_arith/O2 | 3792 | 3792 | 3792 | 3792 | 3792 | 3792 | 3792 | 3792 |
| fp_arith/O0g | 4540 | 4540 | 4540 | 4540 | 4540 | 4540 | 4540 | 4540 |
| fp_arith/O2 | 3260 | 3260 | 3260 | 3260 | 3260 | 3260 | 3260 | 3260 |
| abi/O0g | 10920 | 10920 | 10920 | 10920 | 10920 | 10920 | 10920 | 10920 |
| abi/O2 | 9772 | 9772 | 9772 | 9772 | 9772 | 9772 | 9772 | 9772 |
| control_flow/O0g | 5712 | 5712 | 5712 | 5712 | 5712 | 5712 | 5712 | 5712 |
| control_flow/O2 | 3520 | 3520 | 3520 | 3520 | 3520 | 3520 | 3520 | 3520 |
| memory/O0g | 9800 | 9800 | 9800 | 9800 | 9800 | 9800 | 9800 | 9800 |
| memory/O2 | 8044 | 8044 | 8044 | 8044 | 8044 | 8044 | 8044 | 8044 |
| link/O0g | 1912 | 1912 | 1912 | 1912 | 1912 | 1912 | 1912 | 1912 |
| link/O2 | 1240 | 1240 | 1240 | 1240 | 1240 | 1240 | 1240 | 1240 |
| cxx/O0g | 60676 | 60676 | 60676 | 60676 | 60676 | 60676 | 60676 | 60676 |
| cxx/O2 | 14488 | 14488 | 14488 | 14488 | 14488 | 14488 | 14488 | 14488 |
| threads/O0g | 1732 | 1732 | 1732 | 1732 | 1732 | 1732 | 1732 | 1732 |
| threads/O2 | 1584 | 1584 | 1584 | 1584 | 1584 | 1584 | 1584 | 1584 |
| vec/O0g | 6584 | 6584 | 6584 | 6584 | 6584 | 6584 | 6584 | 6584 |
| vec/O2 | 6300 | 6300 | 6300 | 6300 | 6300 | 6300 | 6300 | 6300 |
| errors/O0g | 1808 | 1808 | 1808 | 1808 | 1808 | 1808 | 1808 | 1808 |
| errors/O2 | 1296 | 1296 | 1296 | 1296 | 1296 | 1296 | 1296 | 1296 |
| nbody/O0g | 2344 | 2344 | 2344 | 2344 | 2344 | 2344 | 2344 | 2344 |
| nbody/O2 | 1436 | 1436 | 1436 | 1436 | 1436 | 1436 | 1436 | 1436 |
| perm/O0g | 1040 | 1040 | 1040 | 1040 | 1040 | 1040 | 1040 | 1040 |
| perm/O2 | 884 | 884 | 884 | 884 | 884 | 884 | 884 | 884 |
| mandel/O0g | 948 | 948 | 948 | 948 | 948 | 948 | 948 | 948 |
| mandel/O2 | 388 | 388 | 388 | 388 | 388 | 388 | 388 | 388 |
| sha256/O0g | 2824 | 2824 | 2824 | 2824 | 2824 | 2824 | 2824 | 2824 |
| sha256/O2 | 2152 | 2152 | 2152 | 2152 | 2152 | 2152 | 2152 | 2152 |
| lz/O0g | 2424 | 2424 | 2424 | 2424 | 2424 | 2424 | 2424 | 2424 |
| lz/O2 | 1448 | 1448 | 1448 | 1448 | 1448 | 1448 | 1448 | 1448 |
| interp/O0g | 1512 | 1512 | 1512 | 1512 | 1512 | 1512 | 1512 | 1512 |
| interp/O2 | 736 | 736 | 736 | 736 | 736 | 736 | 736 | 736 |
| matmul/O0g | 1720 | 1720 | 1720 | 1720 | 1720 | 1720 | 1720 | 1720 |
| matmul/O2 | 1164 | 1164 | 1164 | 1164 | 1164 | 1164 | 1164 | 1164 |
| sort/O0g | 3316 | 3316 | 3316 | 3316 | 3316 | 3316 | 3316 | 3316 |
| sort/O2 | 1964 | 1964 | 1964 | 1964 | 1964 | 1964 | 1964 | 1964 |
| hashmap/O0g | 2756 | 2756 | 2756 | 2756 | 2756 | 2756 | 2756 | 2756 |
| hashmap/O2 | 1744 | 1744 | 1744 | 1744 | 1744 | 1744 | 1744 | 1744 |
| containers/O0g | 62768 | 62768 | 62768 | 62768 | 62768 | 62768 | 62768 | 62768 |
| containers/O2 | 14368 | 14368 | 14368 | 14368 | 14368 | 14368 | 14368 | 14368 |
| blake3/O0g | 159824 | 159824 | 159824 | 159824 | 159824 | 159824 | 159824 | 159824 |
| blake3/O2 | 19320 | 19320 | 19320 | 19320 | 19320 | 19320 | 19320 | 19320 |

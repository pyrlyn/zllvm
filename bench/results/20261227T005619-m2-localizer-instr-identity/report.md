# Benchmark run 2026-12-27T00:56:19+00:00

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
- Protocol: 30 measured rounds after 1 warm-up round; process-cold, page-cache-warm; suites: startup,micro,kernels,phases
- 1-minute load average: 5.9 at start, 33.0 at end, peak 39.9

> **Contended run.** Load exceeded 4 on 16 cores, so wall-clock and CPU-time figures are inflated and
> are not a clean baseline. Instructions retired and peak memory are still comparable between runs.

Units: wall and CPU in milliseconds, instructions in millions, peak memory footprint in MiB. `noise` is the median
absolute deviation of wall time as a percentage of its median.

## Verdicts against `base`

Cases by verdict of the paired comparison. A control (`toolchain/control.sh`) is the baseline's code under another
code signature: what a control shows too is not an effect of a change.

| toolchain | metric | cases | faster | noise | slower |
|---|---|--:|--:|--:|--:|
| cand | wall | 5 | 0 | 5 | 0 |
| cand | instructions | 5 | 0 | 5 | 0 |
| cand | peak memory | 5 | 1 | 4 | 0 |
| candcopy1 | wall | 5 | 0 | 4 | 1 |
| candcopy1 | instructions | 5 | 0 | 5 | 0 |
| candcopy1 | peak memory | 5 | 0 | 4 | 1 |
| candcopy2 | wall | 5 | 0 | 4 | 1 |
| candcopy2 | instructions | 5 | 0 | 5 | 0 |
| candcopy2 | peak memory | 5 | 0 | 4 | 1 |
| candcopy3 | wall | 5 | 0 | 5 | 0 |
| candcopy3 | instructions | 5 | 0 | 5 | 0 |
| candcopy3 | peak memory | 5 | 0 | 4 | 1 |
| control | wall | 5 | 0 | 5 | 0 |
| control | instructions | 5 | 0 | 5 | 0 |
| control | peak memory | 5 | 0 | 4 | 1 |
| control2 | wall | 5 | 0 | 4 | 1 |
| control2 | instructions | 5 | 0 | 5 | 0 |
| control2 | peak memory | 5 | 1 | 3 | 1 |
| control3 | wall | 5 | 0 | 4 | 1 |
| control3 | instructions | 5 | 0 | 5 | 0 |
| control3 | peak memory | 5 | 0 | 3 | 2 |

## startup

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| lld--version | 30 | 18.87 | 48.92 | 7.36 | 52.7% | 7.37 | 57.49 | 2.4 |

Toolchain `cand`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| lld--version | 30 | 20.91 | 55.51 | 7.80 | 37.4% | 7.44 | 57.63 | 2.3 |

Toolchain `candcopy1`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| lld--version | 30 | 21.88 | 54.72 | 7.96 | 49.5% | 7.46 | 57.59 | 2.4 |

Toolchain `candcopy2`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| lld--version | 30 | 21.81 | 99.47 | 8.15 | 59.6% | 7.37 | 57.64 | 2.4 |

Toolchain `candcopy3`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| lld--version | 30 | 19.91 | 101.95 | 7.96 | 43.2% | 7.57 | 57.56 | 2.4 |

Toolchain `control`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| lld--version | 30 | 18.91 | 66.33 | 7.48 | 52.7% | 7.33 | 57.50 | 2.4 |

Toolchain `control2`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| lld--version | 30 | 20.04 | 57.04 | 7.74 | 37.8% | 7.26 | 57.55 | 2.4 |

Toolchain `control3`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| lld--version | 30 | 20.94 | 54.90 | 7.86 | 55.4% | 7.31 | 57.51 | 2.4 |

Paired `cand` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| lld--version | +7.30% [-2.23, +14.20] noise | +0.16% [-0.07, +0.57] noise | -0.66% [-1.32, -0.66] faster |

Paired `candcopy1` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| lld--version | +6.10% [+1.19, +12.71] slower | +0.02% [-0.09, +0.15] noise | +0.00% [-0.00, +0.66] noise |

Paired `candcopy2` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| lld--version | +14.40% [+5.25, +35.97] slower | +0.15% [-0.15, +0.30] noise | +0.00% [+0.00, +0.00] noise |

Paired `candcopy3` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| lld--version | +24.74% [-0.01, +48.42] noise | +0.05% [-0.29, +0.34] noise | +0.00% [-0.00, +0.00] noise |

Paired `control` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| lld--version | -0.99% [-13.34, +13.10] noise | +0.09% [-0.35, +0.44] noise | +0.00% [+0.00, +0.66] noise |

Paired `control2` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| lld--version | +9.59% [+1.79, +22.46] slower | +0.09% [-0.24, +0.36] noise | +0.00% [-0.65, +0.66] noise |

Paired `control3` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| lld--version | +13.68% [+3.01, +19.65] slower | +0.04% [-0.44, +0.39] noise | +0.00% [-0.00, +0.33] noise |

## compile

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| int_arith/O0g | 30 | 189.40 | 477.86 | 42.76 | 43.2% | 49.57 | 296.87 | 9.4 |
| fp_arith/O2 | 30 | 215.59 | 572.86 | 68.37 | 33.3% | 78.33 | 526.98 | 11.0 |

Toolchain `cand`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| int_arith/O0g | 30 | 160.87 | 406.59 | 44.04 | 43.1% | 48.35 | 296.42 | 9.4 |
| fp_arith/O2 | 30 | 204.00 | 634.90 | 67.29 | 53.8% | 77.96 | 526.34 | 11.1 |

Toolchain `candcopy1`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| int_arith/O0g | 30 | 163.87 | 582.42 | 40.54 | 64.9% | 47.05 | 296.65 | 9.5 |
| fp_arith/O2 | 30 | 212.79 | 588.80 | 66.73 | 42.9% | 78.82 | 527.03 | 11.2 |

Toolchain `candcopy2`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| int_arith/O0g | 30 | 156.55 | 383.69 | 41.64 | 44.2% | 47.75 | 296.53 | 9.4 |
| fp_arith/O2 | 30 | 238.60 | 647.01 | 65.34 | 49.6% | 80.80 | 526.80 | 11.1 |

Toolchain `candcopy3`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| int_arith/O0g | 30 | 169.68 | 506.40 | 41.66 | 58.4% | 49.65 | 296.35 | 9.5 |
| fp_arith/O2 | 30 | 237.38 | 479.44 | 69.00 | 50.2% | 80.19 | 527.28 | 11.1 |

Toolchain `control`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| int_arith/O0g | 30 | 166.68 | 403.06 | 40.83 | 45.4% | 49.35 | 296.94 | 9.4 |
| fp_arith/O2 | 30 | 212.47 | 635.07 | 67.39 | 50.5% | 79.85 | 526.63 | 11.1 |

Toolchain `control2`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| int_arith/O0g | 30 | 198.21 | 449.59 | 40.92 | 51.0% | 48.64 | 296.46 | 9.5 |
| fp_arith/O2 | 30 | 192.18 | 554.48 | 67.63 | 43.1% | 77.59 | 527.05 | 11.1 |

Toolchain `control3`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| int_arith/O0g | 30 | 174.31 | 545.45 | 42.17 | 45.5% | 48.03 | 296.60 | 9.5 |
| fp_arith/O2 | 30 | 255.91 | 448.03 | 69.92 | 36.1% | 78.91 | 526.82 | 11.1 |

Paired `cand` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| int_arith/O0g | -4.99% [-26.88, +22.60] noise | -0.18% [-0.44, +0.06] noise | -0.83% [-1.72, +0.50] noise |
| fp_arith/O2 | -1.88% [-10.16, +7.89] noise | -0.08% [-0.17, +0.05] noise | +0.21% [-0.21, +1.06] noise |

Paired `candcopy1` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| int_arith/O0g | -14.54% [-24.26, +24.48] noise | -0.04% [-0.28, +0.16] noise | +0.58% [-0.33, +1.33] noise |
| fp_arith/O2 | +3.27% [-11.81, +25.36] noise | -0.01% [-0.08, +0.11] noise | +1.42% [+1.06, +1.86] slower |

Paired `candcopy2` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| int_arith/O0g | -15.81% [-25.02, +7.32] noise | -0.03% [-0.27, +0.09] noise | +0.08% [-0.83, +0.82] noise |
| fp_arith/O2 | +11.42% [-10.96, +33.89] noise | +0.00% [-0.06, +0.15] noise | +0.93% [+0.28, +1.49] slower |

Paired `candcopy3` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| int_arith/O0g | -2.95% [-20.44, +11.39] noise | -0.13% [-0.30, +0.10] noise | +0.25% [-0.16, +0.83] noise |
| fp_arith/O2 | -7.75% [-20.80, +28.53] noise | +0.04% [-0.07, +0.14] noise | +0.85% [+0.49, +1.78] slower |

Paired `control` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| int_arith/O0g | -3.20% [-20.10, +21.67] noise | +0.01% [-0.11, +0.27] noise | -0.58% [-1.31, +0.33] noise |
| fp_arith/O2 | -1.88% [-14.63, +14.75] noise | +0.04% [-0.15, +0.14] noise | +0.57% [+0.14, +0.99] slower |

Paired `control2` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| int_arith/O0g | -0.90% [-22.71, +21.78] noise | -0.13% [-0.20, +0.17] noise | -0.17% [-1.15, +1.24] noise |
| fp_arith/O2 | -8.70% [-21.68, +15.70] noise | -0.10% [-0.16, +0.05] noise | +0.85% [+0.35, +1.42] slower |

Paired `control3` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| int_arith/O0g | -9.01% [-25.32, +9.08] noise | -0.05% [-0.31, +0.13] noise | +0.41% [-0.33, +1.00] noise |
| fp_arith/O2 | +8.86% [-8.01, +17.56] noise | -0.04% [-0.13, +0.06] noise | +0.92% [+0.28, +1.27] slower |

## link-lld

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| link/O0g | 30 | 86.52 | 295.19 | 27.12 | 43.0% | 30.74 | 237.19 | 12.6 |

Toolchain `cand`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| link/O0g | 30 | 74.27 | 312.94 | 27.76 | 43.8% | 29.78 | 236.84 | 12.6 |

Toolchain `candcopy1`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| link/O0g | 30 | 85.78 | 357.40 | 31.92 | 30.1% | 30.87 | 236.66 | 12.5 |

Toolchain `candcopy2`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| link/O0g | 30 | 85.33 | 344.01 | 30.39 | 42.3% | 30.66 | 236.71 | 12.5 |

Toolchain `candcopy3`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| link/O0g | 30 | 82.08 | 420.77 | 28.65 | 42.9% | 30.32 | 236.97 | 12.6 |

Toolchain `control`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| link/O0g | 30 | 86.31 | 382.21 | 28.36 | 39.0% | 31.41 | 237.30 | 12.6 |

Toolchain `control2`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| link/O0g | 30 | 83.14 | 453.06 | 29.05 | 48.6% | 30.88 | 236.55 | 12.5 |

Toolchain `control3`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| link/O0g | 30 | 94.36 | 258.34 | 29.68 | 45.1% | 30.25 | 236.51 | 12.6 |

Paired `cand` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| link/O0g | -2.41% [-21.95, +15.23] noise | -0.06% [-0.21, +0.02] noise | -0.50% [-1.16, +0.62] noise |

Paired `candcopy1` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| link/O0g | -8.66% [-19.83, +15.23] noise | -0.11% [-0.32, +0.08] noise | -0.06% [-1.17, +0.38] noise |

Paired `candcopy2` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| link/O0g | -2.23% [-16.38, +10.95] noise | -0.09% [-0.26, +0.05] noise | -0.43% [-1.11, +0.50] noise |

Paired `candcopy3` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| link/O0g | -6.15% [-19.77, +37.67] noise | -0.01% [-0.15, +0.09] noise | -0.62% [-1.31, +0.25] noise |

Paired `control` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| link/O0g | +6.89% [-3.88, +34.50] noise | +0.13% [-0.07, +0.30] noise | +0.06% [-0.87, +0.31] noise |

Paired `control2` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| link/O0g | +8.78% [-1.52, +32.50] noise | -0.12% [-0.21, +0.24] noise | -0.93% [-1.31, -0.25] faster |

Paired `control3` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| link/O0g | -2.33% [-7.62, +8.19] noise | -0.05% [-0.33, +0.06] noise | +0.19% [-0.37, +0.38] noise |

## phase-syntax

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| vec/O2 | 30 | 298.23 | 663.97 | 130.09 | 35.9% | 136.71 | 1110.57 | 15.7 |

Toolchain `cand`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| vec/O2 | 30 | 292.88 | 719.53 | 123.44 | 29.6% | 135.75 | 1110.14 | 15.7 |

Toolchain `candcopy1`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| vec/O2 | 30 | 282.56 | 768.25 | 120.44 | 35.9% | 138.86 | 1110.02 | 15.7 |

Toolchain `candcopy2`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| vec/O2 | 30 | 294.06 | 682.46 | 139.61 | 35.1% | 137.28 | 1110.28 | 15.8 |

Toolchain `candcopy3`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| vec/O2 | 30 | 299.35 | 740.48 | 120.84 | 37.8% | 137.31 | 1110.18 | 15.7 |

Toolchain `control`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| vec/O2 | 30 | 304.60 | 718.59 | 123.95 | 38.6% | 136.35 | 1109.81 | 15.7 |

Toolchain `control2`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| vec/O2 | 30 | 278.80 | 880.80 | 129.29 | 40.6% | 137.98 | 1110.17 | 15.7 |

Toolchain `control3`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| vec/O2 | 30 | 260.57 | 716.37 | 124.66 | 36.0% | 136.29 | 1109.69 | 15.8 |

Paired `cand` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| vec/O2 | +5.41% [-12.21, +24.41] noise | -0.05% [-0.13, +0.04] noise | +0.15% [-0.98, +0.70] noise |

Paired `candcopy1` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| vec/O2 | -1.25% [-16.83, +14.16] noise | -0.08% [-0.16, +0.03] noise | +0.25% [-0.30, +0.90] noise |

Paired `candcopy2` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| vec/O2 | +0.19% [-16.00, +7.88] noise | -0.04% [-0.09, +0.08] noise | +0.15% [-0.29, +1.40] noise |

Paired `candcopy3` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| vec/O2 | +10.00% [-5.67, +28.58] noise | +0.02% [-0.09, +0.05] noise | +0.05% [-0.30, +0.70] noise |

Paired `control` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| vec/O2 | +2.44% [-10.59, +19.72] noise | -0.03% [-0.07, +0.08] noise | +0.05% [-0.35, +0.70] noise |

Paired `control2` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| vec/O2 | -0.39% [-14.48, +13.98] noise | -0.03% [-0.13, +0.08] noise | +0.35% [-0.50, +0.55] noise |

Paired `control3` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| vec/O2 | -1.71% [-9.54, +6.65] noise | -0.07% [-0.12, +0.07] noise | +0.65% [+0.05, +1.14] slower |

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

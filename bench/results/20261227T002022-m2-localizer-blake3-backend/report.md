# Benchmark run 2026-12-27T00:20:22+00:00

- Host: Mac15,9, Apple M3 Max, 16 cores, 64 GiB, macOS 27.0.1 26A434
- Xcode: Xcode 27.3, Build version 27C47; SDK: `/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX27.3.sdk`; system linker: @(#)PROGRAM:ld PROJECT:ld-27200
- Repository commit: `9fdb4b7a0a37e83728a9a4111888554979bf60b3` (with uncommitted changes)
- LLVM pin: llvmorg-23.1.8 `8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3`
- Toolchain `base`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-release/bin`; clang sha256 `f53d56c7b4edda8d`
- Toolchain `cand`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-candidate/bin`; clang sha256 `17bdd2b4c2085b73`
- Toolchain `control`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-control/bin`; clang sha256 `f75f3aac6ed99481`
- Toolchain `control2`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-control2/bin`; clang sha256 `d994cf21e479931c`
- Toolchain `control3`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-control3/bin`; clang sha256 `1cc7c29baa66b428`
- Protocol: 30 measured rounds after 1 warm-up round; process-cold, page-cache-warm; suites: kernels
- 1-minute load average: 36.7 at start, 17.1 at end, peak 36.7

> **Contended run.** Load exceeded 4 on 16 cores, so wall-clock and CPU-time figures are inflated and
> are not a clean baseline. Instructions retired and peak memory are still comparable between runs.

Units: wall and CPU in milliseconds, instructions in millions, peak memory footprint in MiB. `noise` is the median
absolute deviation of wall time as a percentage of its median.

## Verdicts against `base`

Cases by verdict of the paired comparison. A control (`toolchain/control.sh`) is the baseline's code under another
code signature: what a control shows too is not an effect of a change.

| toolchain | metric | cases | faster | noise | slower |
|---|---|--:|--:|--:|--:|
| cand | wall | 1 | 1 | 0 | 0 |
| cand | instructions | 1 | 1 | 0 | 0 |
| cand | peak memory | 1 | 0 | 1 | 0 |
| control | wall | 1 | 0 | 0 | 1 |
| control | instructions | 1 | 0 | 1 | 0 |
| control | peak memory | 1 | 0 | 1 | 0 |
| control2 | wall | 1 | 0 | 0 | 1 |
| control2 | instructions | 1 | 0 | 1 | 0 |
| control2 | peak memory | 1 | 0 | 1 | 0 |
| control3 | wall | 1 | 0 | 1 | 0 |
| control3 | instructions | 1 | 0 | 1 | 0 |
| control3 | peak memory | 1 | 0 | 1 | 0 |

## backend

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| blake3/O0g | 30 | 339.93 | 356.99 | 328.51 | 1.3% | 327.77 | 4167.68 | 24.8 |

Toolchain `cand`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| blake3/O0g | 30 | 152.64 | 157.33 | 148.28 | 1.1% | 141.64 | 1608.45 | 24.8 |

Toolchain `control`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| blake3/O0g | 30 | 344.20 | 357.57 | 337.03 | 0.8% | 332.43 | 4167.65 | 24.8 |

Toolchain `control2`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| blake3/O0g | 30 | 341.85 | 349.31 | 336.14 | 0.6% | 330.04 | 4167.35 | 24.9 |

Toolchain `control3`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| blake3/O0g | 30 | 340.57 | 348.78 | 332.29 | 0.9% | 329.46 | 4168.53 | 24.5 |

Paired `cand` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| blake3/O0g | -55.04% [-55.47, -54.66] faster | -61.41% [-61.41, -61.38] faster | -0.00% [-1.09, +2.11] noise |

Paired `control` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| blake3/O0g | +0.79% [+0.05, +2.33] slower | -0.00% [-0.03, +0.01] noise | +0.28% [-0.84, +1.53] noise |

Paired `control2` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| blake3/O0g | +0.72% [+0.06, +1.69] slower | -0.01% [-0.02, +0.01] noise | +1.19% [-1.09, +3.87] noise |

Paired `control3` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| blake3/O0g | +0.65% [-0.71, +1.26] noise | +0.01% [-0.01, +0.03] noise | +0.20% [-1.63, +2.17] noise |

## Code size

Bytes of `__text` summed over the program's object files.

| program/config | base | cand | control | control2 | control3 |
|---|--:|--:|--:|--:|--:|
| blake3/O0g | 159824 | 159824 | 159824 | 159824 | 159824 |
| blake3/O2 | 19320 | 19320 | 19320 | 19320 | 19320 |

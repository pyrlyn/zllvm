# Benchmark run 2026-12-27T01:23:36+00:00

- Host: Mac15,9, Apple M3 Max, 16 cores, 64 GiB, macOS 27.0.1 26A434
- Xcode: Xcode 27.3, Build version 27C47; SDK: `/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX27.3.sdk`; system linker: @(#)PROGRAM:ld PROJECT:ld-27200
- Repository commit: `962c73bea42e2cfabb91c86d88b71c6ade1001ff` (with uncommitted changes)
- LLVM pin: llvmorg-23.1.8 `8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3`
- Toolchain `base`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-release/bin`; clang sha256 `f53d56c7b4edda8d`
- Toolchain `cand`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-candidate/bin`; clang sha256 `17bdd2b4c2085b73`
- Toolchain `candcopy1`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-controlc1/bin`; clang sha256 `9fb240d0420258f6`
- Toolchain `candcopy2`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-controlc2/bin`; clang sha256 `2f0eeddb55fc69b8`
- Toolchain `control`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-control/bin`; clang sha256 `f75f3aac6ed99481`
- Toolchain `control2`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-control2/bin`; clang sha256 `d994cf21e479931c`
- Protocol: 10 measured rounds after 1 warm-up round; process-cold, page-cache-warm; suites: tu
- 1-minute load average: 15.4 at start, 11.1 at end, peak 41.5

> **Contended run.** Load exceeded 4 on 16 cores, so wall-clock and CPU-time figures are inflated and
> are not a clean baseline. Instructions retired and peak memory are still comparable between runs.

Units: wall and CPU in milliseconds, instructions in millions, peak memory footprint in MiB. `noise` is the median
absolute deviation of wall time as a percentage of its median.

## Verdicts against `base`

Cases by verdict of the paired comparison. A control (`toolchain/control.sh`) is the baseline's code under another
code signature: what a control shows too is not an effect of a change.

| toolchain | metric | cases | faster | noise | slower |
|---|---|--:|--:|--:|--:|
| cand | wall | 1 | 0 | 1 | 0 |
| cand | instructions | 1 | 0 | 1 | 0 |
| cand | peak memory | 1 | 0 | 1 | 0 |
| candcopy1 | wall | 1 | 0 | 1 | 0 |
| candcopy1 | instructions | 1 | 0 | 0 | 1 |
| candcopy1 | peak memory | 1 | 0 | 1 | 0 |
| candcopy2 | wall | 1 | 0 | 1 | 0 |
| candcopy2 | instructions | 1 | 0 | 1 | 0 |
| candcopy2 | peak memory | 1 | 0 | 1 | 0 |
| control | wall | 1 | 0 | 1 | 0 |
| control | instructions | 1 | 0 | 1 | 0 |
| control | peak memory | 1 | 0 | 1 | 0 |
| control2 | wall | 1 | 0 | 1 | 0 |
| control2 | instructions | 1 | 0 | 1 | 0 |
| control2 | peak memory | 1 | 0 | 1 | 0 |

## tu-compile

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| DAGCombiner/O0g | 10 | 4430.45 | 7013.63 | 4186.61 | 5.3% | 4250.20 | 37671.61 | 529.4 |

Toolchain `cand`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| DAGCombiner/O0g | 10 | 4501.47 | 6714.60 | 4145.30 | 7.3% | 4222.47 | 37680.04 | 529.7 |

Toolchain `candcopy1`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| DAGCombiner/O0g | 10 | 6156.93 | 8337.80 | 4177.36 | 27.9% | 4649.66 | 37702.80 | 529.4 |

Toolchain `candcopy2`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| DAGCombiner/O0g | 10 | 5342.91 | 9249.49 | 4150.42 | 20.0% | 4458.22 | 37669.57 | 529.8 |

Toolchain `control`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| DAGCombiner/O0g | 10 | 4387.95 | 7049.02 | 4170.18 | 4.9% | 4196.53 | 37716.53 | 528.8 |

Toolchain `control2`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| DAGCombiner/O0g | 10 | 4672.39 | 8315.53 | 4163.77 | 10.3% | 4237.08 | 37666.00 | 529.2 |

Paired `cand` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| DAGCombiner/O0g | -0.73% [-4.35, +2.56] noise | +0.00% [-0.08, +0.35] noise | +0.26% [-0.28, +0.61] noise |

Paired `candcopy1` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| DAGCombiner/O0g | +1.67% [-3.39, +60.79] noise | +0.08% [+0.01, +0.30] slower | +0.06% [-0.19, +0.75] noise |

Paired `candcopy2` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| DAGCombiner/O0g | +5.59% [-3.17, +50.83] noise | -0.03% [-0.09, +0.19] noise | +0.21% [-0.04, +0.57] noise |

Paired `control` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| DAGCombiner/O0g | -0.13% [-13.25, +7.53] noise | +0.04% [-0.08, +0.33] noise | -0.03% [-0.43, +0.27] noise |

Paired `control2` against `base` (median of per-round differences, bootstrap 95% interval):

| case | wall | instructions | peak memory |
|---|---|---|---|
| DAGCombiner/O0g | +3.32% [-1.00, +14.25] noise | -0.04% [-0.09, +0.08] noise | +0.07% [-0.36, +0.46] noise |

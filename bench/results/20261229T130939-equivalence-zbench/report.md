# Benchmark run 2026-12-29T13:09:39+00:00

- Host: Mac15,9, Apple M3 Max, 16 cores, 64 GiB, macOS 27.0.1 26A434
- Xcode: Xcode 27.3, Build version 27C47; SDK: `/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX27.3.sdk`; system linker: @(#)PROGRAM:ld PROJECT:ld-27200
- Repository commit: `439ff986b9b2ec3c9ac921855016d1e48b51ea26` (with uncommitted changes)
- LLVM pin: llvmorg-23.1.8 `8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3`
- Toolchain `base`: clang version 23.1.8 (https://github.com/llvm/llvm-project 8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3) at `~/.cache/zllvm/build/llvmorg-23.1.8-release/bin`; clang sha256 `f53d56c7b4edda8d`
- Protocol: 10 measured rounds after 1 warm-up round; process-cold, page-cache-warm; suites: micro,kernels; cases matching: `^backend/.*/O0g$`
- 1-minute load average: 7.1 at start, 6.4 at end, peak 7.1

> **Contended run.** Load exceeded 4 on 16 cores, so wall-clock and CPU-time figures are inflated and
> are not a clean baseline. Instructions retired and peak memory are still comparable between runs.

Units: wall and CPU in milliseconds, instructions in millions, peak memory footprint in MiB. `noise` is the median
absolute deviation of wall time as a percentage of its median.

## backend

Toolchain `base`:

| case | n | wall p50 | wall p95 | wall min | noise | CPU p50 | instr p50 | peak p50 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|
| int_arith/O0g | 10 | 11.99 | 21.64 | 11.11 | 5.9% | 10.09 | 100.64 | 5.1 |
| fp_arith/O0g | 10 | 10.62 | 53.42 | 10.10 | 4.4% | 9.18 | 94.64 | 4.9 |
| abi/O0g | 10 | 25.28 | 65.47 | 23.99 | 4.4% | 21.98 | 219.97 | 5.6 |
| control_flow/O0g | 10 | 11.57 | 16.22 | 10.48 | 3.4% | 9.96 | 101.84 | 5.1 |
| memory/O0g | 10 | 14.26 | 18.70 | 13.34 | 5.0% | 12.76 | 130.87 | 6.2 |
| link/O0g | 10 | 17.21 | 34.07 | 16.35 | 3.5% | 14.41 | 138.10 | 4.5 |
| cxx/O0g | 10 | 63.88 | 69.04 | 60.56 | 3.5% | 61.46 | 728.98 | 16.8 |
| threads/O0g | 10 | 9.36 | 10.32 | 8.69 | 4.5% | 7.72 | 73.78 | 4.6 |
| vec/O0g | 10 | 12.23 | 15.92 | 11.57 | 3.4% | 10.67 | 114.17 | 5.5 |
| errors/O0g | 10 | 9.29 | 10.35 | 8.82 | 3.0% | 8.00 | 76.96 | 4.6 |
| nbody/O0g | 10 | 9.21 | 11.33 | 8.82 | 3.2% | 7.84 | 78.68 | 4.8 |
| perm/O0g | 10 | 8.39 | 22.94 | 7.72 | 4.9% | 6.82 | 67.27 | 4.4 |
| mandel/O0g | 10 | 8.41 | 17.54 | 7.28 | 4.7% | 6.99 | 67.87 | 4.4 |
| sha256/O0g | 10 | 9.46 | 17.87 | 8.67 | 2.1% | 8.11 | 81.94 | 4.8 |
| lz/O0g | 10 | 9.44 | 16.74 | 8.66 | 4.1% | 8.07 | 80.19 | 4.8 |
| interp/O0g | 10 | 8.60 | 10.05 | 8.28 | 2.2% | 7.34 | 72.98 | 4.7 |
| matmul/O0g | 10 | 8.66 | 10.17 | 8.11 | 3.3% | 7.31 | 73.17 | 4.6 |
| sort/O0g | 10 | 9.52 | 12.99 | 9.25 | 1.5% | 8.16 | 85.83 | 4.8 |
| hashmap/O0g | 10 | 9.38 | 16.03 | 8.94 | 3.4% | 8.02 | 81.46 | 4.8 |
| containers/O0g | 10 | 63.54 | 68.98 | 61.45 | 2.5% | 61.70 | 752.20 | 17.0 |
| blake3/O0g | 10 | 326.77 | 369.03 | 320.55 | 1.7% | 318.01 | 4170.30 | 23.6 |

## Code size

Bytes of `__text` summed over the program's object files.

| program/config | base |
|---|--:|
| int_arith/O0g | 5472 |
| int_arith/O2 | 3792 |
| fp_arith/O0g | 4540 |
| fp_arith/O2 | 3260 |
| abi/O0g | 10920 |
| abi/O2 | 9772 |
| control_flow/O0g | 5712 |
| control_flow/O2 | 3520 |
| memory/O0g | 9800 |
| memory/O2 | 8044 |
| link/O0g | 1912 |
| link/O2 | 1240 |
| cxx/O0g | 60676 |
| cxx/O2 | 14488 |
| threads/O0g | 1732 |
| threads/O2 | 1584 |
| vec/O0g | 6584 |
| vec/O2 | 6300 |
| errors/O0g | 1808 |
| errors/O2 | 1296 |
| nbody/O0g | 2344 |
| nbody/O2 | 1436 |
| perm/O0g | 1040 |
| perm/O2 | 884 |
| mandel/O0g | 948 |
| mandel/O2 | 388 |
| sha256/O0g | 2824 |
| sha256/O2 | 2152 |
| lz/O0g | 2424 |
| lz/O2 | 1448 |
| interp/O0g | 1512 |
| interp/O2 | 736 |
| matmul/O0g | 1720 |
| matmul/O2 | 1164 |
| sort/O0g | 3316 |
| sort/O2 | 1964 |
| hashmap/O0g | 2756 |
| hashmap/O2 | 1744 |
| containers/O0g | 62768 |
| containers/O2 | 14368 |
| blake3/O0g | 159824 |
| blake3/O2 | 19320 |

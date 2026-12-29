---
title: Toolchain pin
status: active
tags: [zllvm, baseline, toolchain]
---

# Toolchain pin

Part of [[ROADMAP]] M0. Used by [[measurement-protocol]] and [[M0-baseline-report]]. Changes to LLVM are carried as
described in [[integration-strategy]].

## Upstream LLVM baseline

| | |
|---|---|
| Repository | https://github.com/llvm/llvm-project |
| Tag | `llvmorg-23.1.8` |
| Commit | `8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3` |
| License | Apache-2.0 WITH LLVM-exception |
| Machine-readable pin | `toolchain/llvm.pin` |

Inspected on 2026-12-26 with `git ls-remote --tags https://github.com/llvm/llvm-project 'refs/tags/llvmorg-23*'`.
`llvmorg-23.1.8` was the newest stable release tag; `llvmorg-24-init` already existed and upstream `main` was at
`cc9cb6eab717f0884cb3bd6c2a2a6b05b8c4c1f1`. A release tag was chosen over `main` because it is immutable, is what
distributions ship, and gives a baseline other people can reproduce. Moving the pin is a deliberate change: update
`toolchain/llvm.pin`, rebuild, re-bless nothing, and rerun the smoke suite and baselines.

License implications: the pinned source is fetched into a cache outside this repository and nothing from it is
copied in. Any future change to LLVM code stays under LLVM's license, and anything meant for upstream must follow the
LLVM developer policy. One benchmark kernel (`blake3`) compiles BLAKE3 sources in place from the pinned tree; that
code is CC0-1.0 or Apache-2.0.

## Fetch and build

```sh
toolchain/fetch-llvm.sh     # shallow, sparse checkout of the exact commit; verifies the SHA and a clean tree
toolchain/build-llvm.sh     # configure and build; ZLLVM_JOBS, ZLLVM_NICE, ZLLVM_TARGETS bound the load
```

Both use `${ZLLVM_CACHE:-~/.cache/zllvm}`: source in `llvm-project/` (2.3 GiB), build in
`build/llvmorg-23.1.8-release/` (1.2 GiB). The build script refuses to start with less than 12 GiB free.

Baseline configuration (see `toolchain/build-llvm.sh` for the exact flags):

- `CMAKE_BUILD_TYPE=Release` (`-O3 -DNDEBUG`), assertions off, static libraries, no LTO, no PGO.
- Projects `clang;lld`; target `AArch64` only; default triple `arm64-apple-darwin27.0.0`.
- Hermetic: zlib, zstd, libxml2, libedit and Z3 are disabled so the result does not depend on Homebrew. Verified
  with `otool -L`: `clang`, `lld`, `llc` and `opt` link only `libSystem` and `libc++`.
- Built tools: `clang`, `lld`, `llc`, `opt`, `llvm-as`, `llvm-dis`, `llvm-link`, `llvm-objdump`, `llvm-dwarfdump`,
  `llvm-size`, `llvm-nm`, `FileCheck`, `not`, `count`.

Binaries from the build of 2026-12-26 (sha256). A second build of the same source in another source and build
directory (the unpatched candidate tree of [[integration-strategy]]) gave bit-identical `clang-23`, `llc`, `lld` and
`opt`, so on this host the build is reproducible and independent of its location:

| Binary | sha256 |
|---|---|
| `clang-23` | `f53d56c7b4edda8d1450030f944e331a9d7fd977ad73d4aecb67f4cbf824cdf5` |
| `llc` | `66892a40a7943c64a1d0190f2ae53ba40935314e30aa237e68e36fdbc30818d1` |
| `lld` | `4c2229bef4e6f708eb80db3712ee40bb144f063605b8e604a3c3fdff437da96c` |
| `opt` | `2fb73d2f933ba8f528c3ee1942332c2d4cb9b19653b0fd3b5cbe5ae206a1ea41` |

Because the baseline is neither LTO nor PGO built, its absolute compile times are slower than a distribution compiler
such as Apple clang. Baseline and candidate must always be built with this same configuration.

## Tools from mise

`mise.toml` and `mise.lock` pin every tool that can be installed: Zig 0.17.1, CMake 3.31.12, Ninja 1.13.2 and Python
3.14.11. CMake, Ninja and Python only build LLVM; Python also runs the older harness, which needs `os.waitid`, on macOS
since 3.13. mise 2026.12.0 or later is required.

```sh
mise trust            # once per checkout: mise ignores a mise.toml that you have not trusted
mise install
mise run setup        # reports the platform, then fetches, verifies and if necessary builds LLVM
mise run build        # zig-out/bin/zllvm
mise run test
mise run differential # objects and programs against the pinned opt and llc
mise run bench        # see [[measurement-protocol]]
mise run ci           # formatting, tests and the differential comparison
```

mise has no package of the exact LLVM release, so `toolchain/ensure-llvm.sh` builds the official source at the commit in
`toolchain/llvm.pin`. An existing build is reused only if its `clang --version` names that commit.

These cannot come from mise and have to be there: Apple Silicon macOS, and Xcode with its SDK and linker.
`toolchain/platform.pin` holds the versions behind the recorded evidence, and `mise run platform` warns about others.

Checked on 2026-12-29 with a fresh clone, empty mise directories and a bare environment: install (16 s), platform, LLVM
verification, build, tests and formatting pass. LLVM was configured from scratch and `llvm-config` built with nothing but
these tools (with Python 3.12.15, the pin at the time); the full LLVM build was not repeated.

If `mise install --locked` names tools that are not in the lockfile, they come from your global mise configuration.

## Host and build toolchain

| | |
|---|---|
| Hardware | Mac15,9, Apple M3 Max, 16 cores (12 performance, 4 efficiency), 64 GiB |
| OS | macOS 27.0.1 (26A434) |
| Xcode | 27.3 (27C47), SDK `MacOSX27.3.sdk` |
| Host compiler | Apple clang 21.0.0 (clang-2100.5.3.3) |
| System linker | ld-27200 |
| Build tools | CMake 3.31.12, Ninja 1.13.2, Python 3.14.7 (LLVM build of 2026-12-26, before mise) |

## Auxiliary toolchains

These are second opinions in differential tests, never baselines:

- Apple clang 21.0.0 (clang-2100.5.3.3) from Xcode 27.3.
- Homebrew LLVM 23.1.5 (`392dfff97d29b59d77e5cac6d4b6ef2585fe7117`), a shared-library (`libLLVM.dylib`) build.

---
title: Zig-first architecture
status: active
tags: [zllvm, zig, llvm, strategy]
---

# Zig-first architecture

The project owner requires ZLLVM's product logic and, where practical, tests to be written in Zig. LLVM is an existing dependency, not a backend we recreate. The aim remains fastest reproducible cold debug compilation and highest-quality release machine code with no unapproved regression.

## Boundaries

- `build.zig`: discover exact LLVM version via `llvm-config`; link the existing ARM64-only LLVM libraries, for the executables with Apple's linker ([[D1-launch-report]]). First supported host is Apple Silicon macOS.
- `src/backend.zig`: own LLVM context/module and buffers, verify IR (unless LLVM's parser has just done it, see [[D2-emit-report]]), reject unsupported targets/layouts, initialize only needed native target services, select debug or release pipeline, emit an object. Debug skips the optimizer, and `fast_debug` also replaces the instruction selector ([[D6-fastisel-report]]); release invokes LLVM's default O3 pipeline and aggressive code generation. All project decisions belong in Zig.
- `src/main.zig`: CLI, file IO and user-visible errors; no compiler subprocess in the core. Library entry point is `emitObject`. Object linking remains external initially; this is not a C/Swift/Zig source-language frontend.
- Historical `patches/`, `corpus/`, `bench/results/`, `tools/` and pinned LLVM toolchain remain intact for reproducibility, differential testing and provenance. No C++ product code added. Upstream LLVM may require a minimal separately justified C ABI bridge if a needed API is unavailable; never represent that as new Zig algorithm logic.
- Inputs are LLVM IR as text or bitcode, for arm64 macOS: the triple is omitted or any `arm64-apple-macosx`/`darwin` form, and the data layout is omitted or the native one. No broad LLVM compatibility, optimizations, debug info quality, or performance claim until measured. Generic CPU is deliberate; tune and compare target CPU in a later controlled experiment.

## Build and test

Pin: Zig 0.17.1, LLVM 23.1.8 (see [[toolchain-pin]]). Reuse the existing build rather than downloading or rebuilding it unnecessarily.

```sh
mise trust && mise install && mise run setup
mise run build && mise run test
zig-out/bin/zllvm debug input.ll debug.o
zig-out/bin/zllvm release input.bc release.o
```

See [the detailed implementation plan](zig-implementation-plan.md) and [agent prompt](agent-implementation-prompt.md). Output paths must not exist; the CLI refuses to overwrite files.

## Verification after the review (2026-12-29)

[The review](review/2026-12-29-zig-first-review.md) found seven defects, one of them a miscompile, and fixed them with
tests. ZLLVM now writes the same bytes as LLVM's own tools for the corpus and for LLVM's AArch64 tests, apart from five
explained differences. The section below describes the commit before that.

## Initial verification (2026-12-29)

On native arm64 macOS, using the already-built pinned LLVM 23.1.8 static libraries and Zig 0.17.1:

- `zig build test -j2 -Dllvm-config="$LLVM_CONFIG" --summary all`: 7/7 Zig tests passed (linked LLVM version, invalid input/lazy initialization, Mach-O ARM64 output, unsupported target, incompatible layout, deterministic output, both modes link and execute).
- `zig build -j2 -Dllvm-config="$LLVM_CONFIG" --summary all`: successful.
- Separate CLI smoke: debug and release produced objects, linked and returned 42, matching the exact pinned `llc -O0` and `opt default<O3>` + `llc -O3` fixtures. Existing output refusal preserved object hash. Formatting and whitespace checks passed.
- The broader ABI/debug suite and matched performance comparisons for this new implementation are not completed. No performance gains claimed and no old patch experiment accepted as ZLLVM optimization.

## Acceptance and roadmap

1. Verify native object format, malformed IR, wrong target/layout, deterministic bytes, both pipelines; link and run an exact native fixture in both modes. Expand coverage to calls, structs, ABI, relocations, atomics, SIMD and debug info; use the existing LLVM tests as external reference, not rewrite equivalent coverage blindly.
2. Build a Zig benchmark runner with explicit cold/warm measurements, separate initialization/IR/codegen/link/runtime measurements, paired inputs, fixed versions and raw samples. Keep previous Python tools until comparable outputs and statistics are independently checked.
3. Lazy setup: old deferred-builtins research affects Clang's frontend only. In the Zig layer, profile which LLVM target services and pipeline initialization are actually needed, initialize only on demand, preserve deterministic thread safety, and add regression tests. Do not transplant Clang builtin tables or accept the old alternative's regression. Compare to an eager-control implementation on matched uncontented hardware before claiming a gain.
4. Optimize debug startup and release separately. Prefer measured Zig-side changes and existing LLVM C API controls; preserve upstream patches as reference comparisons, not rewrite LLVM wholesale.
5. Follow README acceptance gate for all optimizations: any reproducible gain is acceptable, but any confirmed regression requires explicit owner approval; correctness failures must be fixed. No publication or release merely because a smoke test succeeds.

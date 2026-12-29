---
title: Compatibility boundary
status: active
tags: [zllvm, compatibility, abi]
---

# Compatibility boundary

Part of [[ROADMAP]] M0. The baseline it is measured against is in [[toolchain-pin]].

ZLLVM makes **no compatibility claim yet**. This note fixes what a claim will mean, what is tested today, and what
is out of scope until tests exist. Anything not listed as tested is unsupported.

## Boundary

| Area | In scope for the first claim | Tested by |
|---|---|---|
| Input | LLVM IR (bitcode or text) produced by the pinned clang 23.1.8 for `arm64-apple-darwin`, at `-O0 -g` and `-O2` | `llc-O0g`, `llc-O2` variants in `tools/smoke.py` |
| Input from Zig | Bitcode written by the pinned Zig 0.17.1 for `aarch64-macos`, in Debug and ReleaseFast. Not its textual IR: Zig 0.17.1 prints `, , !prof` on some branches, which no LLVM parser accepts | `zig_lang`, `zig_collections`, `zig_parser` in `tools/differential.zig`: same bytes as LLVM, debug info verifies, programs run |
| Output | Mach-O arm64 relocatable objects | every smoke variant links and runs |
| Linkers | Apple ld (ld-27200) and `ld64.lld` 23.1.8, through the clang driver | default link and `lld-O2` variant |
| C ABI | Darwin arm64 calling convention: register and stack arguments, small and large aggregates, homogeneous float aggregates, 128-bit integers, vectors, complex, varargs, struct returns, stack alignment, dynamic allocation, large frames | `abi`, including cross-compiler builds against Apple clang and Homebrew clang |
| C++ ABI | virtual dispatch, multiple and virtual inheritance, RTTI, exceptions and unwinding, guarded statics, thread-local objects | `cxx`, `containers` |
| Symbols and relocations | weak definitions, hidden visibility, static/extern linkage, constructors, custom sections, thread-local variables across files, zero-fill data | `link`, `memory` |
| Semantics | integer, floating-point (no contraction, no fast-math), control flow, memory and block operations, atomics, threads, vectors and NEON intrinsics, signals and exit paths | `int_arith`, `fp_arith`, `control_flow`, `memory`, `threads`, `vec`, `errors` |
| Debug information | DWARF 5 in object files: verifier-clean, `main` has a subprogram entry | `debug-info-O0g` check |
| Determinism | two identical compiles give identical object files | `deterministic-*` checks |

## Not in scope yet

No support is claimed for, and nothing may silently fall back on: other targets, operating systems or object formats;
arm64e pointer authentication; `arm64_32`; LTO and bitcode from other frontends (Swift, Rust, Objective-C runtime
features); sanitizers, coverage and profile instrumentation; non-PIC or large code models; split DWARF and CodeView;
non-trivial inline assembly; garbage-collection statepoints and patchpoints; stepping, breakpoint and
variable-location behaviour under a debugger.

Debugger-driven tests are not run: Developer mode is disabled on the baseline host (`DevToolsSecurity -status`), so
`lldb` would raise an authorization prompt. Enabling it is the owner's decision.

## Rules

- An unsupported feature must fail with a clear diagnostic and a non-zero exit status. It must never be miscompiled
  and never be handed to another backend silently.
- A variant that a toolchain cannot run is reported as `SKIP` by the smoke runner, never as a pass.
- Known baseline defects are listed under `xfail` in `corpus/manifest.json` with a reason, are reported as `XFAIL`,
  and are reported as `XPASS` when they stop failing.

## Known baseline defects

- `control_flow:g-invariant-O2`: at `-O2`, adding `-g` changes the code of `loops()` in `corpus/smoke/control_flow.c`.
  Without `-g` the prologue is shrink-wrapped past the first two loops; with `-g` it is emitted at function entry.
  Reproduced with the pinned LLVM 23.1.8, Homebrew LLVM 23.1.5 and Apple clang 21. Debug information is not supposed
  to affect generated code, so this is both a correctness-of-invariants defect and a possible release-with-debug-info
  performance loss; see [[next-steps]].

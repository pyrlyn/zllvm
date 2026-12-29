---
title: Zig-first implementation and optimization plan
status: active
tags: [zllvm, zig, llvm, roadmap, performance]
---

# Zig-first implementation and optimization plan

## Product and success criteria

ZLLVM is a Zig-owned compiler backend API and standalone CLI over pinned LLVM. Start with Apple Silicon arm64; broaden targets only after correctness gates. The existing LLVM IR reader, optimizer and target machinery remain the engine. The product itself must not devolve into C++ patches or a shell wrapper around llc. Use Zig for new production and test code; external SDK tools (linker, debugger, LLVM lit) and Python are acceptable where Zig cannot replace them without losing verification.

Two separate optimization objectives:

| Mode | Primary objective | Secondary objectives | Non-negotiable |
| --- | --- | --- | --- |
| Debug | minimum process-cold and end-to-end compile latency | low peak RSS, responsive rebuilds, sufficient machine-code efficiency | correct code, ABI, usable debug metadata |
| Release | fastest actual generated machine code with minimal size where possible | efficient compile time and reasonable RSS | correct code, ABI, reproducibility |

Treat runtime speed and linked text/binary size as distinct objectives, not a blended score. Compare O2, O3, Os and Oz and candidate policies on real workload profiles; prefer Pareto improvements. A smaller but slower or faster but larger result is a regression/trade-off requiring owner approval. No fixed improvement threshold. Accept any repeatable positive improvement beyond uncertainty with no confirmed regression in a relevant metric and no correctness failures. A valid optimization is not a guarantee of global optimality.

## 0. Review and stabilize the vertical slice

1. Fetch main and review the Zig-first change against exact base/head. Inspect the LLVM pin and actual link manifest, ABI/header ownership, native target selection (no silently incompatible data-layout rewrite), C API buffer ownership, allocation failures, diagnostics, multithreading, build and CLI IO. Confirm no unintended upstream source changes or overwritten user files.
2. Run Zig formatting, build and tests with the exact pinned toolchain. Exercise CLI success and failure, both modes, malformed yet parseable invalid modules, unsupported triple/layout, repeatability, resource cleanup, concurrency and precise public error details. Add focused Zig tests for every discovered defect.
3. Verify emitted objects beyond magic bytes: object symbols, sections, relocations, C-call interoperability, aligned stack, branch/signed arithmetic, floats, aggregate return, SIMD and atomics. Link and execute representative fixtures with known results and pinned baseline. Use LLVM lit/native debugger where required. Test real debug line tables and stepping, not only a synthetic fixture.
4. Record unimplemented features. Define a versioned library API (compile request, target settings, optimization mode, output, structured diagnostics), explicit ownership of all allocations and FFI contexts, well-defined errors and supported targets. Avoid process-global mutable state except once-only LLVM native registration; use separate context per session.
5. Reproduce the old patch comparison only if useful. The previous Clang builtin experiment belongs to the C frontend; do not blindly port tables to Zig. Retain raw samples and investigate equivalent Zig initialization costs independently. Do not modify or reset old worktrees without their owners' explicit approval.

Exit: tested, small, inspectable Zig library and CLI. No unverified merge or performance claim.

## 1. Measurement foundation and Zig benchmark runner

1. Pin upstream SHA, build config, Zig version, SDK and hardware. Record candidate SHA, compiler flags, target CPU/features and linkage. A release-fast build of the ZLLVM host executable is not the same as its release output mode; compare identical host build settings. Use the same optimizer and codegen levels as the baseline.
2. Implement Zig runner with typed manifest and immutable commands; separate modules for case discovery, process execution, oracle, metrics, statistics and artifact writer. Canonical JSON with build metadata and raw samples. Fixed trusted compiler executables and explicit arguments, no shell eval.
3. Workloads: startup/no input, tiny IR, arithmetic/control flow, calls and ABI, representative large IR, hot kernels, real applications with license note (e.g. SQLite if approved), debug metadata, thin and full LTO cases later. Preserve original corpus and previous Python runner until Zig output equivalence is proved.
4. Split process startup, IR parse, verification, target/pipeline initialization, optimization, codegen, emission and link. Track clean full builds and incremental builds separately; process-cold does not imply disk-cold. Track application first useful work separately from compiler cold start. Track p50/p95, retired instructions if reliable, CPU/wall time, peak RSS, output code size and runtime.
5. Pair/rotate baseline, candidate and equivalent-control invocations across repeated rounds; identical input, environment and host conditions. Avoid accepting noisy wall-time measurements when another agent or antivirus is active. Distinguish OS overhead from backend latency. Preserve raw data, paired deltas, spread/confidence and failure details. Compare output byte identity for speed-only experiments and runtime correctness plus disassembly/ABI for changes that intentionally alter machine code.

Exit: the Zig runner independently reproduces correctness and statistics for an overlapping subset of existing reference results. Baseline comparisons for ZLLVM itself are established, not confused with Clang patch gains.

## 2. Debug optimization queue (one measured hypothesis per change)

- D1: Profile fixed-cost initialization in an optimized ZLLVM executable. Current on-demand target registration is guarded by a once-only atomic state after IR validation. Compare to an eager control. Test malformed IR/unsupported target not registering targets and concurrent compile correctness. Optimize only attributable cost; do not assume the Clang-specific builtin patch improves this.
- D2: Minimize init/alloc/FFI overhead, repeated target and layout lookups, avoid unnecessary output copies with explicit ownership. Measure arena/reuse trade-offs; preserve thread safety and memory limits.
- D3: Fast codegen path. Start with LLVM O0 and no IR optimization. Compare target-machine option setup, instruction selection and allocation cost. Enable a feature/tuning only if ABI, debug info and codegen correctness pass. Do not invent a new code generator.
- D4: Remove repeated traversals and object serialization costs. Compare direct memory-to-file with existing copy path. Optimize large function pathological cases; use old Localizer data as a clue, not evidence of gain in the new path.
- D5: Incremental compilation and parallel independent modules only when justified; cache keys include toolchain, target flags, mode and input dependencies. Validate invalidation and deterministic output. Cold benchmarks must disable any warm cache.
- D6: Optimize linker integration separately. Compare native ld and pinned lld where supported, ensure relocations and usable debugger behavior. Avoid relinking unnecessary outputs.

Exit: measurable reduction in user-facing debug latency versus exact equivalent baseline, no unapproved regression, full meaningful regression coverage.

## 3. Release optimization queue

- R1: Baseline code speed, code size and compilation cost for O2, O3, Os, Oz, and architecture options on exact representative IR. Separate compile latency, runtime speed, physical size of linked text, object size and symbol/section overhead. Evaluate CPU tuning explicitly; generic is current default.
- R2: Profile actual generated programs and inspect assembly, spills, branch structure, memory behavior, vectorization and hardware counters. Optimize instruction selection, register pressure, scheduling, addressing and branching only when demonstrated.
- R3: Explore pipeline ordering, inlining thresholds, loop/vector transforms and size-aware inlining; use existing LLVM C API passes and typed policy in Zig. Use PGO/LTO only with representative profiles, reproducibility and measured benefits.
- R4: Consider compression-independent code-size work, dead-section stripping and link-time optimization while preserving ABI/debug expectations. Evaluate speed/size on each application separately; no single scalar score hides trade-offs.
- R5: After quality objectives pass, reduce release build cost: repeated analysis, parallel module compilation, safe caches, and link phase. Preserve generated-code quality and size; measure wall time and RSS.

Exit: release code outperforms or matches equivalent LLVM baseline with recorded speed and size per workload. Any relevant confirmed regression is surfaced to owner; no claim of maximality without evidence.

## 4. Compatibility, packaging, and engineering

- Native Apple Silicon first: exact SDK/ABI, linker and debugger support. Add Linux/Windows and other architectures only after a compatibility specification and native verification.
- Pin toolchain and link inputs, support deterministic local and CI installation, document build/test commands. No release, paid CI, deployments, or host security setting changes without approval. Verify actual CI workflow triggers before merging.
- Use independent worktrees and ordinary reviewable PRs. Run Zig tests by default, external LLVM suites only when needed. Preserve known old experiments and owner rules.
- Keep documentation and next steps current; report exact SHA, tests, benchmark changes and blockers. Maintain small changes, regression tests, versioned protocols, rollback and raw results. Continue until owner stops, pause for an explicit decision only on confirmed regressions or a genuine external blocker.

## Review checklist for every PR

- Exact base/head and declared target metric; no unrelated change.
- Zig tests and differential native correctness, plus ABI/debug tests when affected.
- Same inputs, CPU/features, modes, cache conditions, controls, and repeated paired measurements.
- Raw evidence; separate primary gain and all relevant regressions/trade-offs.
- No performance claim if noisy or not measured. No approval inferred from silence.
- Ordinary merge only when acceptance gates pass and no required checks are bypassed.

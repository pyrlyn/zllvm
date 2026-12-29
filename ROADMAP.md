---
title: ZLLVM Roadmap
status: active
tags: [zllvm, compiler, roadmap, performance]
---

# ZLLVM Roadmap

See [[README]] for the mission and acceptance policy. [[CLAUDE]] defines the execution loop. The owner's Zig-first decision supersedes the earlier patch-only strategy; M0 data and upstream patch evidence are retained, but must not be reported as Zig performance. See [[zig-architecture]] and [[zig-implementation-plan]]; handoff: [[agent-implementation-prompt]].

## Z0 — Zig-first vertical slice (current)

- [x] Pin Zig and exact LLVM C API libraries; use the existing arm64 LLVM build without a heavy rebuild.
- [x] In-process IR parse, verification, native object emission: debug skips IR optimization; release uses LLVM's optimizing pipeline.
- [x] Initial Zig unit and integration tests, invalid-input rejection, native link/run differential smoke, target/data-layout checks. Reviewed, seven defects fixed, structured diagnostics added, and compared with LLVM on its own AArch64 tests → [review](docs/review/2026-12-29-zig-first-review.md). Debugger stepping remains in [[zig-implementation-plan]].
- [x] Compare baseline and Zig paths using identical inputs, flags and machine code quality → first baseline in [[next-steps]]. Reapply useful lazy initialization strategies in Zig only where the evidence identifies a corresponding cost. Do not accept any confirmed regression without asking the owner.
- [x] Migrate benchmark orchestration progressively to Zig → `tools/bench.zig`, [[measurement-protocol]]; preserving existing Python and native LLVM tests as external reference oracles until parity is proven.
- **Exit:** a reproducible Zig-native compiler slice and validated correctness/performance baseline; then continue the original goals.


## M0 — Baseline and scope

- [x] Select and pin an upstream LLVM revision, exact compiler/toolchain, host hardware and OS. Start with native arm64 Apple Silicon; validate other targets later. → [[toolchain-pin]]
- [x] Define the compatibility boundary (LLVM IR input, supported features, object formats, ABI, debug information, linker integration). Do not silently fall back or claim unsupported coverage. → [[compatibility-boundary]]
- [x] Establish measurements separately: compiler process cold startup, cold end-to-end compile, backend-only latency, link time, application first useful work, release runtime, code size and peak RSS. Explicitly distinguish cold and warm cache conditions. → [[measurement-protocol]] (process-cold only; disk-cold is not measured)
- [x] Build a reproducible, versioned benchmark harness: microcases and representative real applications, pinned inputs, correctness oracles, repeated paired baseline/candidate runs, p50/p95 and noise estimates; archive raw data. → `tools/zbench.py`, `tools/smoke.py`, `corpus/` (real code is limited to files from the pinned LLVM tree; external applications are an open input in [[next-steps]])
- [x] Capture upstream baselines at appropriate debug and release optimization levels. Profile individual backend phases and publish the top bottlenecks. → [[M0-baseline-report]] (wall-clock figures are from a contended host)
- **Exit:** reproducible correctness and performance baseline, plus a ranked bottleneck list. Do not start broad rewrites before this.
- **Status:** exit criteria met on 2026-12-26; the work queue that follows from the evidence is in [[next-steps]].

## M1 — Historical LLVM-patch prototype (superseded by Z0)

- [x] Choose integration strategy based on M0 evidence: upstream LLVM changes, compatible alternative paths, or a small independent backend; write down trade-offs. → [[integration-strategy]] (patch series on the pinned LLVM; gate for revisiting recorded there)
- [x] Prove an end-to-end vertical slice: parse/lower representative LLVM IR, emit valid arm64 machine code and an object/executable, link and execute. → with the chosen strategy the slice is the candidate toolchain (pin + `patches/<tag>/series`, `toolchain/candidate.sh`); it compiles, links and runs the 21 programs of the smoke corpus, also from LLVM IR through `llc` ([[M2-localizer-report]])
- [x] Validate calling conventions, stack alignment, relocations, symbols, integer and floating-point semantics, control flow, memory and error handling. → smoke corpus, coverage listed in [[compatibility-boundary]]; baseline and candidate both pass
- **Exit:** differential tests against the pinned baseline and a runnable native smoke suite.
- **Status:** exit criteria met on 2026-12-27 by `tools/smoke.py`, `tools/objdiff.py` (objects against the baseline) and `tools/litdiff.py` (LLVM's own tests against the baseline). This reads M1 in the light of the chosen strategy; the owner is asked to confirm it in [[next-steps]].

## M2 — Fast debug / cold-start path

- [ ] Measure and reduce initialization, allocation, IR materialization and pass-manager overhead.
- [ ] Evaluate a streamlined lowering and instruction-selection path and cheap register allocation; preserve ABI and practical debug information.
- [ ] Reduce redundant traversals, object emission and linker handoff overhead, guided by profiles. First change: the quadratic first-user scan of the GlobalISel `Localizer`, `backend/blake3/O0g` −61% instructions with identical objects → [[M2-localizer-report]]
- [ ] Evaluate safe function-level parallelism only when measurements justify its overhead.
- [ ] Extend the debug differential suite: stepping, breakpoints, variable locations, unwinding, boundary cases.
- **Exit:** measured improvement in cold compiler startup and/or backend latency, with full correctness and no unapproved regressions.

## M3 — Optimizing release path

- [ ] Profile generated code on representative hot workloads before changing optimizers.
- [ ] Evaluate improvements in instruction selection, register allocation/spills, instruction scheduling, addressing modes, control flow and target-specific lowering.
- [ ] Test profitable vectorization, inlining and interprocedural optimization only where measured.
- [ ] Measure output speed, p95 latency, code size, peak memory, compile time and hardware counters where trustworthy.
- **Exit:** reproducible application speed gains and preserved compatibility; trade-offs require explicit owner approval.

## M4 — Incremental and scaling improvements

- [ ] Compare cold, clean, warm and incremental rebuilds separately; preserve cold benchmarks without cache reuse.
- [ ] Evaluate parallel compilation, deterministic artifact caching, invalidation and lazy work.
- [ ] Stress large IR/modules, dependency graphs, symbol counts and allocations.
- **Exit:** validated scaling, deterministic outputs and cache correctness; no unapproved regression.

## M5 — Compatibility and wider deployment

- [ ] Expand IR, ABI, exceptions, atomics, debug formats and object format coverage incrementally.
- [ ] Add native target/OS benchmarks and CI only after local verification; no expensive CI or releases without explicit approval.
- [ ] Document unsupported cases honestly; keep small, reviewable changes and benchmark evidence for every optimization.

## Continuous acceptance

No fixed percentage threshold: accept any reproducible positive gain beyond noise in a declared metric if correctness passes and no relevant benchmark regresses. If a regression is confirmed, preserve the candidate and baseline evidence, do not merge, and ask the project owner to decide. Reject noisy claims; continue independent safe investigations. Work is iterative until the owner stops it or there are no worthwhile evidence-backed improvements.

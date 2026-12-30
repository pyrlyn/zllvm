> [!WARNING]
> **In development.** This project has no stable release yet.

<h1><picture><source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark.svg"><img src="assets/logo.svg" width="32" height="32" align="absmiddle" alt=""></picture> ZLLVM</h1>

ZLLVM is an experimental high-performance compiler backend. Its mission is to achieve **the fastest possible cold start** and **the highest-quality optimized machine code**.

## Architecture

ZLLVM's own implementation is **Zig-first**. It consumes LLVM IR and uses the existing pinned LLVM backend through its C API (not a subprocess per compilation). Zig owns inputs, pipeline selection, optimization policy, orchestration, diagnostics and measurement. Upstream LLVM remains a dependency; historical C++ patches are retained as research, not the primary implementation. New tests should be Zig tests whenever possible; Python and other tools are reserved for external harnesses or capabilities not yet covered by Zig.

See [the Zig architecture](docs/zig-architecture.md), [implementation plan](docs/zig-implementation-plan.md), and [agent prompt](docs/agent-implementation-prompt.md).

## Goals

### Debug: fastest cold start

Minimize the time from a clean, cold invocation to runnable machine code and the application's first useful work. Prioritize compiler latency, low memory consumption, correctness, and usable debug information. Expensive runtime optimizations are intentionally secondary.

Measure cold compilation and first execution separately, with no warm cache or previously generated code.

### Release: most optimized machine code

Maximize generated-code performance and efficiency. Optimize instruction selection, register allocation, scheduling, and target-specific lowering. Accept additional compile time when it produces measurable runtime gains, while keeping release compilation as fast as practical.

Measure runtime throughput and latency, code size, memory behavior, and hardware counters across representative workloads.

## Engineering principles

- Correctness, ABI conformance, and reproducibility are mandatory in both modes.
- Maintain separate fast debug and optimizing release pipelines with shared infrastructure where beneficial.
- Compare against pinned baseline compiler versions on identical hardware, targets, inputs, and flags.
- Track cold-start latency, compiler throughput, peak memory, generated-code speed, and size separately; publish repeatable benchmarks, not only best-case results.

## Optimization acceptance gate

An optimization may be accepted with **any measurable, reproducible positive improvement** in its declared target metric. There is no fixed minimum percentage.

- Declare the target metric, workload, measurement protocol, and pinned baseline revision before measurement.
- Use repeated paired runs on identical hardware and environment. The improvement must be distinguishable from measurement noise.
- Report the primary gain and all relevant regressions or trade-offs, including cold start, compile time, runtime performance, memory, and code size.
- If a benchmark or relevant metric has a confirmed regression, **do not accept or merge the optimization without explicit project owner approval**, even if another metric improves substantially. Present the evidence and trade-offs for the owner's decision.
- Correctness, ABI conformance, and regression tests are mandatory. Correctness failures must be fixed, not excused as performance trade-offs.

## Status

Early-stage project. These are project goals, not claims of current performance. The upstream baseline (LLVM 23.1.8 on Apple Silicon) is measured and its bottlenecks are ranked in [docs/M0-baseline-report.md](docs/M0-baseline-report.md). ZLLVM compiles LLVM IR and bitcode, including what the Zig compiler emits, for arm64 macOS to the objects that LLVM itself writes. Four optimizations of compile time and memory are accepted: [launch](docs/D1-launch-report.md), [verification](docs/D2-emit-report.md), [allocation](docs/D3-allocation-report.md) and [input and exit](docs/D4-input-and-exit-report.md). Release code is still LLVM's own. The previous LLVM-patch experiment is historical evidence, not an accepted result for the Zig implementation. Plan: [ROADMAP.md](ROADMAP.md); current work queue: [docs/next-steps.md](docs/next-steps.md).

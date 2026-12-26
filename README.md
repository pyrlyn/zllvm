# ZLLVM

ZLLVM is an experimental high-performance compiler backend. Its mission is to achieve **the fastest possible cold start** and **the highest-quality optimized machine code**.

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

Every optimization must improve its explicitly declared primary metric by **at least 5%** relative to a pinned baseline before it is accepted.

- Debug optimization: at least 5% lower cold-start or cold code-generation latency on the specified benchmark.
- Release optimization: at least 5% better measured generated-code performance on the specified workload (lower execution latency or higher throughput).
- Declare the metric, workload, measurement protocol, and baseline revision before measuring. Use repeated paired runs on identical hardware and environment; the result must exceed measurement noise.
- Report both the targeted improvement and any trade-offs in other metrics. Correctness, ABI, and regression checks must pass; avoid shifting cost to unrelated workloads or hiding regressions behind an aggregate.
- Changes below the threshold do not qualify as performance optimizations. Necessary correctness fixes and infrastructure work are not subject to this improvement gate, but must preserve existing performance within the agreed noise tolerance.

## Status

Early-stage project. These are project goals, not claims of current performance. Implementation and quantitative baseline measurements are pending.

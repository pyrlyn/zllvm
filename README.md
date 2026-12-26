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

## Status

Early-stage project. These are project goals, not claims of current performance. Implementation and quantitative baseline measurements are pending.

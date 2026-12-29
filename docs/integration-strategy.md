---
title: Integration strategy
status: superseded
tags: [zllvm, strategy, architecture]
---

# Integration strategy

First item of [[ROADMAP]] M1: choose how ZLLVM relates to LLVM, based on the evidence in [[M0-baseline-report]].
How candidates are measured is in [[measurement-protocol]]; the work queue is in [[next-steps]].

## Superseded decision (2026-12-29)

The owner has chosen Zig as the implementation language and the existing LLVM backend via its C API. See [[zig-architecture]]. The strategy below describes the historical patch-only experiment; preserve its evidence and source separately. Do not continue patch-only development as the main product.

## Historical decision

**ZLLVM is a patch series on the pinned LLVM release**, kept in `patches/<tag>/` and applied to a candidate tree
that is built next to the untouched baseline. A separate code path inside LLVM or an independent backend is not
started now. The decision is revisited at the gate below.

## Evidence used

| Observation (LLVM 23.1.8, `arm64-apple-darwin`) | Share |
|---|---|
| Code generation in a small `-O0 -g` C compile | 9% of instructions (median 24 M of 264 M) |
| Fixed process cost in the same compile | 50% (131 M) |
| Code generation in large C++ files at `-O0 -g` | 11–27% |
| Front end (parse, semantic analysis, IR generation) in the same files | 73–88% |
| Code generation in large C++ files at `-O2` | 19–30%; IR passes 34–40% |
| Largest single `-O0` backend pass on ordinary code | under 14% of code generation |
| Link plus first execution for a small program | more wall time than the compile |

## Options

| | A. Patches on pinned LLVM | B. Alternative path inside LLVM | C. Independent backend |
|---|---|---|---|
| What it is | Targeted changes to existing passes, startup and driver | A new streamlined `-O0` lowering that replaces several passes | A new code generator that reads LLVM IR |
| Share of a debug compile it can reach | All of it: startup, pipeline setup, every pass, object emission, driver and linker handoff | Code generation only: 9% small, 11–27% large | Code generation only, and it adds its own startup |
| Release code quality | Starts at LLVM `-O2` quality; each change is measured against it | Not applicable | Starts far below LLVM `-O2`; years of work to match |
| Correctness and ABI risk | Low per change; LLVM's test suite and the corpus apply directly | Medium; new lowering needs its own differential coverage | High; every ABI, relocation and debug-info rule is reimplemented |
| Compatibility | Inherited; unsupported input keeps failing as LLVM fails | Needs a clear failure for anything it does not handle, with no silent fallback | Same, for a much larger unsupported set |
| Cost to carry | Rebase the series on each new release; smaller if patches go upstream | A larger patch that touches fast-moving interfaces | A separate project |
| Evidence that it pays | Fixed cost and one quadratic pass are already identified | None yet: no backend pass dominates ordinary code | None |

## Why A

- The measured cost of a debug build is mostly outside code generation. Only A reaches the fixed process cost,
  the linker handoff and pathological passes.
- The release goal is the best machine code. LLVM's `-O2` backend is the baseline to beat, and improving it in
  place keeps every existing optimization.
- Each patch is small, can be reverted on its own, and can be checked for identical output where it is meant to
  change only speed.

## Gate for reconsidering B

Re-profile after the fixed-cost work and the `Localizer` fix. Evaluate a streamlined `-O0` path
([[ROADMAP]] M2, second item) if both hold:

1. code generation is still more than 20% of a large `-O0 -g` compile, and
2. no single pass is more than about 15% of it, so that pass-by-pass work cannot give a large gain.

C stays rejected unless B is shown to be blocked by LLVM's structure.

## Mechanics

```sh
toolchain/candidate.sh          # candidate tree = pin + patches/<tag>/series, then build
toolchain/candidate.sh build    # rebuild the tree as it is, keeping work in progress
toolchain/candidate.sh diff     # export work in progress as a patch

BASE=~/.cache/zllvm/build/llvmorg-23.1.8-release/bin
CAND=~/.cache/zllvm/build/llvmorg-23.1.8-candidate/bin
tools/smoke.py --cc base=$BASE --cc cand=$CAND
tools/zbench.py run --tc base=$BASE --tc cand=$CAND
```

- The candidate source is a copy-on-write clone of the baseline source in `~/.cache/zllvm/candidate/`, and its build
  directory is `~/.cache/zllvm/build/<tag>-candidate`. Both builds use `toolchain/build-llvm.sh`, so the configuration
  cannot drift.
- One patch per logical change, numbered, listed in `patches/<tag>/series`. A patch enters the series only with its
  evidence: tests, paired measurements, and a statement of what output may change.
- Moving the pin means rebasing the series and rerunning the smoke suite and baselines for both builds.

## Licence

Patches modify LLVM source files and are derivative works of LLVM, so they are under LLVM's licence,
Apache-2.0 WITH LLVM-exception, recorded in `patches/README.md`. No code from other projects is copied in. This
repository has no licence file of its own yet; choosing one for the tools and corpus is an open input for the owner
in [[next-steps]].

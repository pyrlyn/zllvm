---
title: Next-step log
status: active
tags: [zllvm, log, planning]
---

# Next-step log

Persistent state for the execution loop in [[CLAUDE]]. Newest entry first. Each entry says what is established,
what to do next, and the exact commands to resume. Evidence lives in [[M0-baseline-report]] and `bench/results/`.

## 2026-12-27 — Integration strategy decided, candidate workflow in place

- Decision and trade-offs: [[integration-strategy]]. ZLLVM is a patch series on the pinned LLVM.
- `toolchain/candidate.sh` builds pin + `patches/<tag>/series` next to the baseline. With an empty series the
  candidate `clang-23`, `llc`, `lld` and `opt` are bit-identical to the baseline, so the two builds differ only by
  the patches.
- `tools/objdiff.py` is the gate for speed-only changes: identical objects for the corpus and chosen LLVM files.
- Queue item 1 below is done. Next is item 2, the `Localizer` scan, on its own branch.
- New open input: this repository has no licence file. Patches to LLVM are under LLVM's licence; the tools and
  corpus need the owner's choice.

```sh
toolchain/candidate.sh
BASE=~/.cache/zllvm/build/llvmorg-23.1.8-release/bin
CAND=~/.cache/zllvm/build/llvmorg-23.1.8-candidate/bin
tools/objdiff.py --tc base=$BASE --tc cand=$CAND --llvm 'llvm/lib/Support/A*.cpp'   # 84/84 identical
tools/smoke.py --cc base=$BASE --cc cand=$CAND                                      # 21/21 pass
```

## 2026-12-26 — M0 baseline complete

### State

- Branch `m0-baseline`, worktree `_worktrees/zllvm-m0-baseline`, based on `main` at `3966f63`.
- LLVM pin `llvmorg-23.1.8` (`8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3`), see [[toolchain-pin]].
- Source and build caches are outside the repository, in `~/.cache/zllvm` (about 3.5 GiB). Both are reproducible with
  `toolchain/build-llvm.sh`.
- Correctness: 21 corpus programs pass on the pinned LLVM, Homebrew LLVM 23.1.5 and Apple clang 21, with one recorded
  expected failure. See [[compatibility-boundary]].
- Baseline numbers and the ranked bottleneck list: [[M0-baseline-report]].

### Resume commands

```sh
toolchain/build-llvm.sh                                   # fetch the pin and build the baseline (skips finished work)
BASE=~/.cache/zllvm/build/llvmorg-23.1.8-release/bin
tools/smoke.py --cc base=$BASE --cc apple=$(xcrun -f clang) --cc brew=/opt/homebrew/opt/llvm/bin
tools/zbench.py run --tc base=$BASE --suite startup,micro,kernels,phases --rounds 10 --label m0-baseline
tools/zbench.py run --tc base=$BASE --suite tu,phases --rounds 5 --label m0-baseline-tu
```

### Queue, in order

Each item is one bounded task with its own worktree and branch. The target metric is declared before measurement.

1. **Integration strategy note** ([[ROADMAP]] M1, first item). M0 evidence points to patches on the pinned LLVM and
   not to a separate backend: on small files the fixed process cost is half of a debug compile and code generation
   is under a tenth, and on large files the front end is 56–81%. Write the trade-offs down, and set up
   `patches/<tag>/` plus a candidate source tree and build directory next to the baseline.
2. **Quadratic scan in `Localizer::localizeIntraBlock`** (`llvm/lib/CodeGen/GlobalISel/Localizer.cpp`). For every
   localized instruction it walks forward to the first user, so a large block with many constants costs
   instructions × distance. It is 76% of `llc -O0` time on `blake3_neon.c` and 46% on `blake3_portable.c`, and 2–3% on
   ordinary large files. Upstream `main` still has the same scan as of 2026-12-26. Target metric: instructions of
   `backend/blake3/O0g` and `compile/blake3/O0g`. Requirement: byte-identical objects for the whole corpus and the
   four large files, since the change must only find the same insertion point faster.
3. **Fixed process cost of `clang`** (131 M instructions for an empty file). Ranked by sampled time: static
   initializers 13% (option registration 2.7%), `Builtin::Context::initializeBuiltins` 12%, rename of the temporary
   output file 10%, `AArch64Subtarget` construction 7% (`AArch64LegalizerInfo` 3%), pass pipeline construction 5%,
   driver `BuildCompilation` 5%. Start with the items that need no behavior change.
4. **Linker for the debug path**. `ld64.lld` needs 36% fewer instructions and about 30% less wall time than the
   system linker on the small links measured. Before proposing it as the debug default: add a large link workload
   and extend the debug-info checks to linked output.
5. **`-g` changes `-O2` code** in `control_flow.c` (`loops()` loses shrink-wrapping). Reduce it, find the pass, and
   decide whether it belongs to M3.
6. **Release-path profiling** ([[ROADMAP]] M3). Only runtimes are recorded so far; no generated-code analysis yet.

### Open inputs from the owner

- **External workloads.** The corpus is self-written kernels plus files from the LLVM tree. A real application
  benchmark (for example the SQLite amalgamation or parts of llvm-test-suite) needs a download and a licence note.
- **Debugger tests.** Developer mode is off on this host, so `lldb` stepping and breakpoint tests cannot run. Debug
  information is checked statically with `dwarfdump` only.
- **First-run latency.** The first execution of a freshly linked binary costs about 150 ms on this host, against
  4 ms for later runs, because of `syspolicyd` and the third-party antivirus. It is the largest part of
  "cold invocation to first useful work" for small programs and is outside the compiler. Whether to exclude build
  directories from scanning is a host policy decision.
- **Quiet measurement window.** Every run so far was on a host with a load average of 7 to 80. Instruction counts
  are reliable; clean wall-clock baselines need a time when other jobs are paused.

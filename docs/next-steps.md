---
title: Next-step log
status: active
tags: [zllvm, log, planning]
---

# Next-step log

Persistent state for the execution loop in [[CLAUDE]]. Newest entry first. Each entry says what is established,
what to do next, and the exact commands to resume. Evidence lives in [[M0-baseline-report]] and `bench/results/`.

## 2026-12-30 — D5: LLVM optimized with a profile

- [[D5-pgo-report]]: the pinned LLVM built with a profile and link-time optimization. Instructions fall 17% in debug and 21% in
  release on 24 programs, 26 to 29% on LLVM source files, with identical objects.
- Accepted by the owner although an empty debug module needs 1.5% more memory. Small programs need 1 to 6% less.
- The executable is linked without local symbols: 43.9 MB instead of 53.6 MB with the same machine code, 49.6 MB before D5. For a
  profile with names, remove `-x` in `build.zig`.
- With it, debug stands at 0.65 and release at 0.58 of LLVM's instructions on the 24 programs. The goals are 0.25 and 0.50.
- Needs the owner: FastISel, see the D2 entry.

## 2026-12-30 — Peak memory depends on the signature

- The same code under another signature differs by 2 to 14% in peak memory. `tools/peak.py` compares over twelve signatures;
  use it before calling a difference in memory a gain or a regression ([[measurement-protocol]]).
- [[D4-input-and-exit-report]] is corrected: large inputs gain 8 to 12% in debug, small programs do not change.
- Launch: of 29 M instructions, 10 M are the least any C program takes, 12 M are loading the executable and 5 M are LLVM's
  static initializers. Signing with 16 KB pages instead of 4 KB does not help.

## 2026-12-30 — D4: input and exit

- [[D4-input-and-exit-report]]: large inputs are mapped, the object is not copied, and the command-line tool ends without
  freeing LLVM's memory. Debug compiles take 1.7% fewer instructions, and large
  inputs 8 to 12% less memory.
- Check the empty module for every change to memory use. Two versions of this one were worse there and nowhere else.
- Release code size, measured with stock tools: `-enable-machine-outliner=always` takes 11 to 13% off the `__text` of the Zig
  objects, but the linked programs grow 3 to 5% and `zig_parser` runs 10% more instructions. `default<O2>` takes 4% off the
  linked Zig programs, for up to 1.5% more instructions. Neither is a gain without a regression.
- Next: LLVM's libraries built with a profile and link-time optimization (D5).

## 2026-12-30 — Input from the Zig compiler

- ZLLVM refused every module of the Zig compiler, because Zig writes the triple `aarch64-apple-macosx27.0.0-unknown`. It
  compiles them now, in all four of Zig's modes. See [[compatibility-boundary]].
- `corpus/zig` has three programs, listed under `zig` in the manifest. `differential`, `bench` and `ci` run them. The objects
  are LLVM's, byte for byte. The older Python tools do not see these programs.
- Use bitcode from Zig 0.17.1. Its textual IR has a syntax error (`, , !prof`), which `llc` rejects as well.
- The release reference of the benchmark, `clang -cc1`, lacked `-debugger-tuning=lldb` and so wrote less debug info than
  `clang -g`, `opt` with `llc`, and ZLLVM, which agree. Release programs without debug info were not affected.
- Points 2 to 5 of the review of 2026-12-27 are fixed. Point 1: `mise run ci` now runs the tests of the Python harness; a
  hosted macOS job is a matter of cost and is not set up.
- First numbers for Zig programs against LLVM (busy host, so no wall times; `bench/results/20261229T235721-z2-zig-vs-llvm`):
  debug 0.965 and release 0.942 of LLVM's instructions, but 1.10 and 1.15 of its peak memory. These modules are 40 to 100
  times larger than most of the 21 programs, so the launch time that D1 saved hardly counts.
- Next: the input is in memory up to three times and the object twice; stop that, and skip the cleanup before exit.
- Not checked: the tests of Zig's standard library, compiled with ZLLVM.

## 2026-12-29 — D3: allocation

- [[D3-allocation-report]]: blocks of up to 128 bytes come from free lists instead of `malloc`. Debug compiles take 2.3% fewer
  instructions on the 21 programs and 3.9% on four LLVM source files, release 3.7% and 5.5%, with identical objects.
- A limit of 256 bytes gains more but needed 25% more memory for a release compile of `Verifier.cpp`. The 21 programs did not
  show it: run `--suite tu` for every change to memory use.
- Debug stands at 0.77 of LLVM's instructions on the 21 programs. The goal of 0.50 is not reached.
- Next without a decision: the cleanup just before exit (about 2%).
- Still needs the owner: FastISel, see the D2 entry.

## 2026-12-29 — D2: debug code generation

- [[D2-emit-report]]: ZLLVM no longer verifies a module that LLVM's parser has just verified. Debug compiles take 3% fewer
  instructions on the 21 programs and 6% on four LLVM source files, with identical objects.
- `emit` itself is unchanged. It is 52 to 73% of a debug compile and spread over many passes, except `Localizer` on files with
  very large basic blocks.
- Debug stands at 0.79 of LLVM's instructions on the 21 programs. The goal of 0.50 is not reached.
- Needs the owner: FastISel takes up to 60% off a debug compile, but `perm` then runs 34% more instructions and one file's
  code grows 58%.
- Next without a decision: allocation (about 8% of a C++ debug compile) and the cleanup just before exit (about 2%).
- Open: a module with invalid IR and current debug info ends the process inside LLVM's parser instead of returning an error.

## 2026-12-29 — D1: launch cost

- [[D1-launch-report]]: ZLLVM is linked with Apple's linker and exports nothing. Debug compiles of the 21 programs take 55%
  fewer instructions than before, and 0.81 of LLVM's. No confirmed regression, identical objects.
- The goal of 0.50 for debug is not reached. What is left of an empty compile is 29 M instructions of launch and 5 M of work.
- Next, by size for a typical small program in debug (`int_arith`, 84 M): `emit` 37 M, launch 29 M, parse 12 M, verify 3 M.
  Profile `emit` and launch before choosing. For a gain that LLVM does not have, look at what upstream has done first.
- Release code is still LLVM's own, byte for byte. The runtime and size goals need separate work (queue R in
  [[zig-implementation-plan]]).

## 2026-12-29 — Zig slice reviewed, harness and first baseline

- [Review of PR 8](review/2026-12-29-zig-first-review.md): seven defects fixed, one of them a miscompile. Objects are equal
  to LLVM's on the corpus and on its AArch64 tests, with five explained exceptions.
- mise pins the tools and has a task for everything ([[toolchain-pin]]). The Zig harness agrees with the older one
  ([[measurement-protocol]]).
- First baseline of ZLLVM against LLVM 23.1.8, the newest stable release on this date, at commit `7585f60`. The host was
  busy, so instructions and peak memory are the evidence and wall time is only an indication. Ratios are ZLLVM / LLVM,
  geometric mean over the cases, lower is better:

| Case | Wall | Instructions | Peak memory | Goal (cold compile) |
|---|--:|--:|--:|--:|
| empty module, debug | 2.19 | 2.50 | 3.48 | 0.50 |
| empty module, release | 1.21 | 1.14 | 2.87 | |
| 21 programs, debug | 1.71 | 1.82 | 1.85 | 0.50 |
| 21 programs, release | 1.07 | 1.05 | 1.32 | |

- Release code is byte-identical to LLVM's, so its speed and its size are at 1.00 of the baseline. The goals of 0.50 are
  untouched.
- Next: launch. 128.6 M of the 133 M instructions of an empty debug compile are spent before `main` and at exit; everything
  ZLLVM does takes 5 M. After that, code generation (`emit`) and parsing are the largest debug stages.
- Evidence: `bench/results/20261229T131058-z1-baseline-compile`, `…131211-z1-baseline-run`.

```sh
mise run ci
mise run bench -- --suite startup,compile,stages --rounds 7
```

## 2026-12-29 — Zig-first direction

Owner requires Zig implementation and Zig tests wherever possible. See [[zig-architecture]] and Z0 in [[ROADMAP]]. Existing commits are already in main; the uncommitted lazy Clang builtins experiment is separate, frontend-specific, and not safe to merge wholesale. Its measured regression in the alternative needs owner approval if ever proposed. Preserve prior control data and the C++ experiments; investigate equivalent lazy initialization in the Zig path based on fresh measurements.

## 2026-12-27 — Localizer scan fixed (patch 0001), controls added to the protocol

- Evidence: [[M2-localizer-report]]. Patch
  `patches/llvmorg-23.1.8/0001-GlobalISel-Localizer-first-users-by-position.patch`, branch `m2-localizer-scan`
  on top of `m1-integration-strategy`. Queue item 2 below is done.
- Target metric (instructions): `backend/blake3/O0g` −61.4%, `compile/blake3/O0g` −43.3%. Objects are
  byte-identical (365 at `-O0 -g`, 394 over both configurations), LLVM's AArch64 tests are no worse, and no
  regression is confirmed in 311 cases.
- A first version kept a number per instruction and cost about 2% of peak memory on the target workload. It was
  replaced before any proposal; its runs are kept in `bench/results/*-m2-localizer-first-version*`.
- New in [[measurement-protocol]], "Controls": the peak footprint of a binary depends on its file, not only on
  its code, so a paired run now includes a control (`toolchain/control.sh`: the same code, signed again), and a
  small fixed difference is decided by comparing several signatures of each code. `tools/zbench.py` takes any
  number of toolchains and counts verdicts per toolchain; `--case REGEX` measures chosen cases.
  `tools/litdiff.py` compares LLVM's own tests between two builds.
- The candidate build holds patch 0001. `~/.cache/zllvm/candidate/llvm-project` also holds unstaged work for the
  next patch (see below), saved as `~/.cache/zllvm/candidate/0002-wip-deferred-builtins.diff`;
  `toolchain/candidate.sh` refuses to reset over it unless `ZLLVM_DISCARD=1` is set.
- Next: queue item 3, first the target builtins. `Builtin::Context::initializeBuiltins` is 12% of an empty
  compile, and most of it puts about 10 500 NEON, SVE and SME builtin names into the identifier table, which
  most translation units never name. Plan: add the builtins of a target shard when an identifier with the
  prefix of the shard (`__builtin_neon_`, ...) is first looked up, never with modules. Target metric:
  instructions of `startup/clang-empty-O0` and of the small `compile/*/O0g` cases. Requirements: identical
  objects, clang's own tests no worse (`tools/litdiff.py … clang/test`), precompiled headers in both directions
  (made with and without a use of such a builtin).
- New open inputs: the three below under "Open inputs", marked 2026-12-27.

```sh
toolchain/build-llvm.sh && toolchain/candidate.sh && toolchain/control.sh
BASE=~/.cache/zllvm/build/llvmorg-23.1.8-release/bin
CAND=~/.cache/zllvm/build/llvmorg-23.1.8-candidate/bin
CONTROL=~/.cache/zllvm/build/llvmorg-23.1.8-control/bin
tools/smoke.py --cc base=$BASE --cc cand=$CAND                                      # 21/21 pass, both
tools/objdiff.py --tc base=$BASE --tc cand=$CAND --llvm 'llvm/lib/Support/*.cpp'    # 394/394 identical
tools/litdiff.py --tc base=$BASE --tc cand=$CAND llvm/test/CodeGen/AArch64 llvm/test/DebugInfo/AArch64
tools/zbench.py run --tc base=$BASE --tc cand=$CAND --tc control=$CONTROL --suite startup,micro,kernels,phases \
    --rounds 10 --label m2-localizer
```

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
- **Code scanning gate (2026-12-27).** The SonarCloud check fails on the pull requests ("Security Rating on New
  Code"); it is not a required check. Two findings in `tools/profile.py` were fixed. Three remain and are how the
  tools work: `tools/profile.py` runs the command it is asked to profile, `tools/zbench.py` runs the compile and
  link commands of the corpus manifest, and `tools/zbench.py report` reads the result file named on its command
  line. Accepting them in SonarCloud or restricting the tools is the owner's decision.
- **Upstreaming (2026-12-27).** The Localizer patch would suit upstream LLVM as it is. Proposing it there is an
  outward-facing step and has not been taken.
- **Reading of M1 (2026-12-27).** [[ROADMAP]] M1 asks for a vertical slice and its validation. With the strategy
  of [[integration-strategy]] the slice is the candidate toolchain itself, and the smoke corpus, `objdiff` and
  `litdiff` are the differential tests, so the items are ticked there with that note. Say so if M1 was meant to
  require more.

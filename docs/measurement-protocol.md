---
title: Measurement protocol
status: active
tags: [zllvm, benchmark, protocol]
---

# Measurement protocol

Part of [[ROADMAP]] M0. Toolchains are defined in [[toolchain-pin]]; results are in [[M0-baseline-report]].
The acceptance policy is in [[README]].

## Metrics

Each metric is measured by its own group of cases in `tools/zbench.py`. They are never merged into one number.

| Metric | Case group | What one sample is |
|---|---|---|
| Compiler process startup | `startup/*` | `clang --version`, `clang -cc1 -version`, `llc --version`, `ld64.lld --version`, and an empty translation unit through `clang -c` and `llc` |
| Cold end-to-end compile | `compile/<program>/<config>`, `tu-compile/*` | one `clang -c` process per source file, frontend through object emission |
| Backend-only latency | `backend/<program>/<config>`, `tu-backend/*` | `llc -disable-verify` from pinned bitcode to an object file |
| Compile phases | `phase-*/<case>`, "Phase breakdown" table | the same `clang -c` command stopped after parsing, after IR generation and after IR passes |
| Link time | `link-ld/*`, `link-lld/*` | the linker process alone (the command the driver would run) |
| Application first useful work | `e2e-first-run/<program>/O0g` | compile every file, link, then the first run of the freshly linked binary |
| First-execution cost | `tools/firstexec.py` | wall time of the first, second and third run of a freshly linked binary |
| Runtime | `run/<kernel>/<config>` | one run of a kernel at benchmark size; `O2` is the release metric, `O0g` the debug one |
| Code size | "Code size" table | bytes of `__text` over the program's object files |
| Peak memory | `peak` column of every case | peak memory footprint of the measured processes |

Configurations: `O0g` is `-O0 -g`, `O2` is `-O2`. All corpus programs also use `-ffp-contract=off` so that floating-point
results are identical at every optimization level.

Two things make the `llc` backend cases differ from the code generation that `clang` runs in process, so they are an
A/B instrument for backend changes and not the absolute backend cost of a compile:

- `llc` first reads the bitcode. On debug bitcode that is 20–25% of its time, including a debug-info verification
  done by the bitcode reader.
- `llc` runs the IR verifier by default and a release `clang` does not, so the harness passes `-disable-verify`.

The phase breakdown gives the in-process cost: it subtracts the instruction counts of truncated runs of the same
command (`-fsyntax-only`, `-emit-llvm-only -disable-llvm-passes`, `-emit-llvm-only`) from the full compile.

## Cold and warm

- **Process-cold, page-cache-warm** is what the harness reports: every sample is a fresh process, outputs are deleted
  first, and there is no compiler daemon, module cache, precompiled header or compiler cache. One warm-up round is run
  and discarded, so binaries and inputs are already in the page cache.
- **Disk-cold** (page cache purged) is not measured. It needs `sudo purge`, which affects every other job on the host.
- **First run** of a binary is captured by `e2e-first-run`: the executable is linked fresh for every sample, so the
  run includes code-signature validation and first page-ins of a new file.
- Incremental and cached builds are out of scope until [[ROADMAP]] M4 and must be reported separately when added.

## Sampling and statistics

- Rounds: each round runs every case once per toolchain, back to back. Toolchain order alternates between rounds and
  cases, so slow drift affects both sides equally.
- Per sample the harness records wall time, user+system CPU time, instructions retired, cycles and peak memory
  footprint, read from `proc_pid_rusage` before the child is reaped.
- Reports give n, p50, p95 and minimum wall time, a noise figure (median absolute deviation over median), and p50 of
  CPU time, instructions and peak memory. Raw per-sample values are archived in `bench/results/<run>/raw.json`.
- A candidate is compared with paired samples: the median of per-round relative differences with a bootstrap 95%
  interval (2000 resamples, fixed seed). The verdict is `faster` or `slower` only when the whole interval is on one
  side of zero; otherwise it is `noise`.
- Backend-only cases feed every toolchain the same bitcode, produced once by the baseline clang.
- Programs that run are checked against `corpus/expect`; a wrong output aborts the run.
- A change that is meant to affect only compiler speed must also pass `tools/objdiff.py`: every object of the corpus
  and of a set of files from the LLVM tree is byte-identical between baseline and candidate. Compile commands map
  the compiler's own header directory out of debug information, so two builds in different places can be compared.

A run is marked **contended** when the 1-minute load average exceeds a quarter of the core count at any round. Wall
and CPU time from a contended run are not a clean baseline. Instructions retired and peak memory are still
comparable between runs, so they are the primary compile-time evidence on a busy host.

## Commands

```sh
BASE=~/.cache/zllvm/build/llvmorg-23.1.8-release/bin
tools/smoke.py --cc base=$BASE --cc apple=$(xcrun -f clang)          # correctness first
tools/zbench.py run --tc base=$BASE --rounds 10 --label baseline       # baseline capture
tools/zbench.py run --tc base=$BASE --tc cand=<candidate bin dir>      # paired comparison
tools/objdiff.py --tc base=$BASE --tc cand=<candidate bin dir> --llvm 'llvm/lib/Support/*.cpp'   # identical objects
tools/zbench.py run --tc base=$BASE --suite tu --rounds 3              # large files from the LLVM tree
tools/zbench.py report bench/results/<run>/raw.json                    # re-render a report
```

## Profiling

`tools/profile.py` runs a supported LLVM compiler command under `samply` and prints self and inclusive time per function. The profiler accepts the documented compiler and backend flags; arbitrary executables, response files and plugin or driver-loading options are rejected. `--match` filters by
name, which ranks backend passes by their entry points:

```sh
tools/zbench.py run --tc base=$BASE --suite tu --rounds 1 --keep-work   # prints the directory with the bitcode
tools/profile.py --iterations 6 --match 'runOn(Machine)?Function|runOnModule|doFinalization|parseIRFile' -- \
  $BASE/llc -O0 -disable-verify -filetype=obj <work>/DAGCombiner.O0g.bc -o /dev/null
```

Do not rank passes with `llc -time-passes`. Every timer start and stop reads process resource usage, and on a module
with thousands of functions that overhead (about 240 M instructions per pass on `DAGCombiner.cpp`) is larger than most
`-O0` passes. The pass total it reported was 23.4 G instructions for a run that costs 13.6 G without timers.

## Known limits

- The host runs other agents' builds; load averages of 60 to 80 on 16 cores were normal during M0. Clean wall-clock
  baselines need a quiet window.
- A third-party antivirus daemon scans file activity and adds latency to process launches and file writes.
- Linking is measured only on small programs; there is no large-link workload yet.
- The sampler attaches after early `dyld` work, so startup profiles miss the first part of process launch.
- Workloads are this repository's corpus plus four large C++ files from the pinned LLVM tree. No external application
  benchmark is included yet.

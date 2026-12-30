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

## The Zig harness

`mise run bench` (`tools/bench.zig`) measures ZLLVM. It keeps the sampling, statistics and raw format of `tools/zbench.py`,
which stays for clang and as an independent check.

| Suite | What one sample is |
|---|---|
| `startup` | an empty module from bitcode to object |
| `compile` | every module of a corpus program, from bitcode to object, one process each |
| `stages` | the same, split into read, parse, verify, target, optimize, emit, cleanup, write and `process` (launch, dynamic linking, exit) |
| `link`, `run` | the linker process; one run of a kernel at benchmark size |
| `tu` | four large C++ files of the LLVM tree; not in the default suites |

The reference has to do the same work in one process, so it is `llc -O0 -disable-verify` for debug and
`clang -cc1 -O3 -disable-llvm-verifier -x ir` for release. Both write ZLLVM's exact bytes. ZLLVM verifies its input and the
references do not. The report gives object, text and linked sizes separately and says how many objects are identical.

```sh
mise run bench                                                   # against the pinned LLVM
mise run bench -- --base <earlier zllvm> --suite startup,compile # against an earlier build, with a control
mise run bench -- --suite tu --rounds 3
```

`--base` adds a control by itself: the earlier build, signed again (see "Controls").

Agreement with the older harness, `llc` on 21 debug programs, 10 rounds each
(`bench/results/20261229T130833-equivalence`, `…130939-equivalence-zbench`): median instructions differ by at most 0.40%
and peak memory by at most 2.3%. Rendering the same raw samples with `zbench.py report` gives the same verdict for 63 of 63
paired differences, with medians within 0.01 points.

With few rounds the interval says little: at three rounds it is the smallest to the largest difference, which misses zero by
chance in one of four cases. Repeat a doubtful case with more rounds before calling it an effect.

### Peak memory needs several signatures

macOS places heap blocks by the signature of the executable. The same code, signed under twelve names, differs by 2 to 14% in
peak memory between the lowest and the highest. More rounds with one pair of files do not show this, and one control does not
cover it: the interval gets narrow around the wrong number. So a difference in peak memory of less than about 10% from
`mise run bench` is not a result yet. Confirm it with `tools/peak.py`, which signs each side twelve times and resamples
signatures:

```sh
mise exec -- python3 tools/peak.py <earlier zllvm> <new zllvm> 6 <input.bc>:debug <input.bc>:release
```

Instructions do not have this problem. Reports written before 2026-12-30, D1 to D4, used one signature per side.

## Cold and warm

- **Process-cold, page-cache-warm** is what the harness reports: every sample is a fresh process, outputs are deleted
  first, and there is no compiler daemon, module cache, precompiled header or compiler cache. One warm-up round is run
  and discarded, so binaries and inputs are already in the page cache.
- **Disk-cold** (page cache purged) is not measured. It needs `sudo purge`, which affects every other job on the host.
- **First run** of a binary is captured by `e2e-first-run`: the executable is linked fresh for every sample, so the
  run includes code-signature validation and first page-ins of a new file.
- Incremental and cached builds are out of scope until [[ROADMAP]] M4 and must be reported separately when added.

## Sampling and statistics

- Rounds: each round runs every case once per toolchain, back to back. Toolchain order rotates between rounds and
  cases, so slow drift affects all sides equally.
- Per sample the harness records wall time, user+system CPU time, instructions retired, cycles and peak memory
  footprint, read from `proc_pid_rusage` before the child is reaped.
- Reports give n, p50, p95 and minimum wall time, a noise figure (median absolute deviation over median), and p50 of
  CPU time, instructions and peak memory. Raw per-sample values are archived in `bench/results/<run>/raw.json`.
- Every toolchain after the first is compared with the first by paired samples: the median of per-round relative differences with a bootstrap 95%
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

## Controls

The peak memory footprint of a process depends on more than the code that it runs. Copies of the baseline `llc`
that differ in nothing but their code signature (`codesign --force --sign - --identifier NAME`) do not all start
with the same footprint, and neither do copies of the baseline `clang` compile with the same one:

| measurement | baseline | copies of the baseline, signed again |
|---|--:|--:|
| `llc --version`, peak footprint, median of 80 runs | 2480 KiB | 2480 KiB for four copies, 2496 KiB for four |
| `clang -O2 -c corpus/kernels/hashmap.c`, peak footprint, median of 30 runs | 685 pages of 16 KiB | 695, 697, 697 and 697 pages |

An unchanged copy of the baseline at another path starts with the baseline's footprint. In a process that is
stopped after startup, the regions that differ are those of the system allocator (`vmmap --summary`). The cause
was not looked for further. What matters here is that the difference is fixed for a file: more samples do not
remove it and the bootstrap interval does not cover it, so a paired run reports it as `slower` or `faster` with a
narrow interval, for a candidate whose code allocates nothing more. In the first paired run of a candidate that
changed one function of the backend, 59 of 271 cases had such a verdict for peak memory, among them cases that
never run the changed function and cases that run no compiler at all.

So:

- `toolchain/control.sh` makes a control toolchain: the baseline's binaries, signed again. Run it as a third
  toolchain of a paired run. The report counts the verdicts of every toolchain; what a control shows against the
  baseline is what another file of the same code shows.
- A verdict for a candidate counts as an effect of its change only where controls do not show the same. For a
  case in doubt, make more controls (`toolchain/control.sh 2`, ...) and measure that case with all of them.
- The script signs any build again, so a candidate gets copies as well:
  `ZLLVM_LLVM_BUILD=<candidate build directory> toolchain/control.sh c1`. Where a fixed difference of a few pages
  is left, compare groups: the candidate's code under several signatures with the baseline's code under several.
  The patch of [[M2-localizer-report]] is the example. Its `llc` had a footprint 48 to 96 KiB above the
  baseline's on six small inputs. Averaged over those inputs, four signatures of the candidate's code were +67,
  +5, +9 and −19 KiB from the baseline, and four signatures of the baseline's code 0, +7, +21 and +41 KiB: means
  of +16 and +17 KiB, so the code makes no difference (`bench/results/20261227T005342-m2-localizer-llc-peak-identity`).
- A control is not the baseline in every respect but the name. The linker signs a binary with one hash per
  4 KiB page and `codesign` with one per 16 KiB page (`codesign -dvvv`: 13 261 hashes against 3 316 for `llc`),
  so a control is also about 318 KiB shorter. Controls differ among themselves only in the identifier.
- A difference in peak memory that a change is expected to make (a new table, a larger buffer) is measured
  directly on the workload that allocates it, with enough paired runs to see it beside the spread of the controls.
- Instructions retired have a second mode, about 1% above the first, that comes and goes with the state of the
  host. It mostly hits all toolchains of a round alike, so paired differences remove most of it, but a median of
  unpaired samples can land in either mode.

## Commands

```sh
BASE=~/.cache/zllvm/build/llvmorg-23.1.8-release/bin
tools/smoke.py --cc base=$BASE --cc apple=$(xcrun -f clang)          # correctness first
tools/zbench.py run --tc base=$BASE --rounds 10 --label baseline       # baseline capture
tools/zbench.py run --tc base=$BASE --tc cand=<candidate bin dir>      # paired comparison
toolchain/control.sh && tools/zbench.py run --tc base=$BASE --tc cand=<candidate bin dir> \
    --tc control=~/.cache/zllvm/build/llvmorg-23.1.8-control/bin       # paired comparison with a control
tools/objdiff.py --tc base=$BASE --tc cand=<candidate bin dir> --llvm 'llvm/lib/Support/*.cpp'   # identical objects
tools/litdiff.py --tc base=$BASE --tc cand=<candidate bin dir> llvm/test/CodeGen/AArch64   # LLVM's own tests
tools/zbench.py run --tc base=$BASE --suite tu --rounds 3              # large files from the LLVM tree
tools/zbench.py report bench/results/<run>/raw.json                    # re-render a report
```

## LLVM's own tests

`tools/litdiff.py` runs `llvm-lit` of each build on the tests of the tree that build came from and compares the
results test by test. A candidate must not make any test worse, and tests that its patches add must pass. Tests
that need tools outside the build (`llvm-mc`, `llvm-readelf` and others) fail in both builds and are only counted.

Release builds have no assertions, so a second candidate build with assertions runs the same tests:

```sh
ZLLVM_ASSERTIONS=ON ZLLVM_TARGETS='llc opt FileCheck not count llvm-as llvm-dis llvm-mc llvm-objdump llvm-readobj llvm-dwarfdump llvm-nm split-file llvm-config' \
  toolchain/candidate.sh build      # goes to ~/.cache/zllvm/build/<tag>-candidate-asserts; never measure it
tools/litdiff.py --tc base=$BASE --tc asserts=~/.cache/zllvm/build/llvmorg-23.1.8-candidate-asserts/bin llvm/test/CodeGen/AArch64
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

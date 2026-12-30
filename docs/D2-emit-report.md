---
title: "D2: debug code generation, and a verification done twice"
status: active
tags: [zllvm, zig, performance, debug]
---

# D2: debug code generation, and a verification done twice

Second item of the debug queue in [[zig-implementation-plan]], after [[D1-launch-report]]. Method: [[measurement-protocol]].

| | |
|---|---|
| Target | process-cold latency of a debug compile; page cache warm |
| Before | `5c57231`, `main` with [[D1-launch-report]] |
| After | `83fdc07` |
| Design | rotated paired rounds of before, after and a control (before, signed again); then after against LLVM 23.1.8 |
| Result | about 3% fewer instructions for small debug programs and 6% for large files; identical objects; no regression traced to the change |

## Where a debug compile spends its time

Sampled at 8 kHz, share of on-CPU time including callees:

| | `containers` | `Verifier.cpp` | `blake3` (one file) | `sha256` |
|---|--:|--:|--:|--:|
| `emit` | 65% | 66% | 73% | 52% |
| – instruction selection (7 GlobalISel passes) | 23% | 22% | 57% | 17% |
| – – of which `Localizer` | 1% | 1% | 39% | 1% |
| – assembly printer, with debug info | 16% | 18% | 5% | 8% |
| – LiveDebugValues | 4% | 5% | 3% | 3% |
| – frame layout and register allocation | 7% | 7% | 2% | 4% |
| parse | 19% | 21% | 11% | 15% |
| – of which verification | 6% | 7% | 4% | 4% |
| ZLLVM's own verification | 6% | 6% | 4% | 3% |

`emit` has no single hot spot except `Localizer`, on files with very large basic blocks. What stands out is outside `emit`:
the module is verified twice.

## Change

LLVM's parser runs the whole verifier on every module whose debug info has the current version (`UpgradeDebugInfo` in
`AutoUpgrade.cpp`). ZLLVM then ran it again. It now skips its own run if the parser's is certain to have happened and to
have found nothing: the version flag is present and current, and LLVM reported nothing while parsing. In any other case,
and for anything unusual in the module flags, it verifies as before.

- An invalid module still never becomes an object. Tests cover modules without debug info, with an old version and with
  malformed flags, and an invalid module with debug info, for which LLVM ends the process inside the parser. Making the
  function always answer "verified" fails two of them.
- LLVM ending the process there is not new. A library should return an error instead; that is open.
- Upstream, looked at on 2026-12-29 (`083e8027071a`): the parser still verifies the same way, so there was nothing to
  backport.

## Results

After against before, geometric mean of the medians. "Better" and "worse" count the cases whose 95% interval excludes zero.

| Cases | Wall | Instructions | Peak memory | Instructions better / noise / worse |
|---|--:|--:|--:|--:|
| empty module, debug | 0.92 | 1.00 | 1.00 | 0 / 1 / 0 |
| 21 programs, debug | 0.97 | **0.97** | 1.00 | 20 / 1 / 0 |
| 4 LLVM source files, debug | 0.97 | **0.94** | 0.99 | 4 / 0 / 0 |
| 21 programs, release | 1.00 | 1.00 | 1.01 | 1 / 17 / 3 |
| the same, control | 1.00 | 1.00 | 1.00 | 1 / 17 / 3 |

Largest gains: `CommandLine.cpp` and `DAGCombiner.cpp` −6.5%, `cxx` −6.4%, `APInt.cpp` and `Verifier.cpp` −6.3%. `perm` is
the one debug program where the gain is within noise. An empty module has nothing to verify and does not change.

After against LLVM 23.1.8 (`llc -O0 -disable-verify`), debug:

| Cases | Wall | Instructions | Peak memory | Goal |
|---|--:|--:|--:|--:|
| empty module | 0.68 | 0.64 | 1.01 | 0.50 |
| 21 programs | 0.95 | 0.79 | 1.01 | 0.50 |

**The debug goal of 0.50 is not reached.** The host was busy in every run (load 30 to 69 on 16 cores), so instructions and
peak memory are the evidence. No wall-time gain is claimed: the interval includes zero in most cases, and the 0.95 is not
comparable with the 0.89 that [[D1-launch-report]] measured on a quieter host.

## Correctness

- `mise run fmt` and `mise run test` pass.
- Against LLVM: 0 failures and the same 5 known differences as before, on the corpus and on LLVM's own AArch64 tests (5971
  outcomes, with 77 of 77 program runs and debug-info verifications).
- Before against after, directly, on the 2920 files of LLVM's tests in both modes: exit status, object bytes and messages
  are the same in 5840 of 5840 compiles, once printed pointer values are masked. 1610 of them are rejected or end in an LLVM
  error, the same way on both sides.

## Small differences between builds

Some release compiles took 1 to 2% (about 0.1 MB) more peak memory or up to 0.5% more instructions after the change, although
those modules have no debug info and run one extra call. To see what relinking alone does, two more builds of the version
before were measured, with calls added that never run. Mean difference in percent to the version before, 95% interval; two
runs of 70 and 50 rounds:

| Case | Metric | Control | Inert 1 | Inert 2 | After |
|---|---|--:|--:|--:|--:|
| `sha256` | peak | −0.7 [−1.5, 0.1] | +1.8 [1.0, 2.6] | +0.9 [0.0, 1.7] | +1.6 [0.8, 2.4] |
| `int_arith` | peak | −1.2 [−2.1, −0.3] | +1.1 [0.2, 2.0] | +1.7 [1.0, 2.4] | +1.3 [0.4, 2.3] |
| `perm` | peak | −1.2 [−2.2, −0.3] | +0.2 [−0.7, 1.1] | −0.1 [−0.9, 0.7] | +0.4 [−0.4, 1.1] |
| `sort`, first run | peak | −0.8 [−1.5, 0.0] | +1.3 [0.5, 2.0] | +0.2 [−0.5, 0.9] | +1.3 [0.6, 2.0] |
| `sort`, second run | peak | −0.7 [−1.7, 0.3] | +0.6 [−0.3, 1.5] | +0.5 [−0.3, 1.2] | +1.2 [0.5, 1.9] |
| | instructions | +0.1 [−0.1, 0.2] | 0.0 [−0.1, 0.2] | 0.0 [−0.1, 0.1] | +0.1 [0.0, 0.3] |
| `link` | instructions | +0.1 [−0.1, 0.3] | +0.4 [0.1, 0.6] | +0.4 [0.1, 0.6] | +0.2 [0.0, 0.5] |
| `interp` | instructions | +0.1 [−0.3, 0.4] | +0.3 [−0.1, 0.6] | +0.4 [0.1, 0.7] | +0.5 [0.1, 0.8] |
| `blake3` | instructions | 0.0 [−0.3, 0.3] | −0.1 [−0.3, 0.1] | 0.0 [−0.2, 0.2] | 0.0 [−0.3, 0.3] |
| `cxx`, debug | peak | 0.0 [−0.8, 0.7] | +1.8 [1.1, 2.5] | +0.9 [0.2, 1.6] | +0.4 [−0.3, 1.1] |

Relinking alone moves both metrics by the same amounts, so they are not attributed to the change. `sort` is the weakest case:
its increase of 1.2% (0.08 MB) repeated, while an inert build matched it in one run of two. The table was measured outside
`tools/bench.zig` and only these summaries are kept.

## Not adopted: FastISel

`LLVMSetTargetMachineFastISel` replaces the GlobalISel passes with LLVM's older fast selector. It would be one line. Screened
with `llc -O0`, single runs, FastISel against GlobalISel (`sha256` is left out: its
first run was an outlier; its code grows 9%):

| File | Compile instructions | Code size |
|---|--:|--:|
| `blake3` 4 | −60% | −4% |
| `blake3` 3 | −53% | **+58%** |
| `APInt.cpp` | −12% | −3% |
| `Verifier.cpp` | −10% | −4% |
| `cxx` | −8% | −2% |
| `containers` | −7% | −2% |
| `CommandLine.cpp` | −6% | −2% |
| `matmul` | −6% | **+9%** |
| `abi` 1 | −3% | −3% |
| `int_arith` | −2% | −6% |
| `vec` | **+4%** | −8% |

The programs give the same output with both, but 8 of the 14 debug programs that were run take 4% or more extra instructions
with FastISel: `perm` +34%, `matmul` +28%, `sort` +16%, `sha256` +13%, `nbody` and `interp` +8%, `lz` +5%, `vec` +4%. The objects would
also stop being identical to LLVM's `-O0`, which is the main correctness check. That is a trade-off for the owner to decide,
so it is not in the change.

The causes, and a rewrite that removes most of this, are in [[D6-fastisel-report]].

## Next

- `Localizer`: quadratic on large basic blocks, 39% of a `blake3` file. An earlier experiment patched LLVM; ZLLVM links the
  unpatched pin. Taking a patch is a decision about the pin.
- Allocation: `malloc` and `free` take about 8% of `containers`, across all stages, and `src/operator_new.zig` is already
  ours.
- `cleanup` is about 2%: the command-line tool frees everything just before it exits.

## Evidence

In `bench/results/`: `20261229T155837-d2-final-paired`, `…160023-d2-final-tu-debug`, `…160246-d2-final-vs-llvm`. The first
version of the change (`d8d4963`): `…155123-d2-verify-paired`. The profiles and the FastISel screen were not kept.

```sh
mise run bench -- --base <zllvm of 5c57231> --suite startup,compile,stages --rounds 7 --label d2-final-paired
mise run bench -- --base <zllvm of 5c57231> --suite tu --case debug --rounds 5 --label d2-final-tu-debug
mise run bench -- --suite startup,compile --case debug --rounds 7 --label d2-final-vs-llvm
mise run differential -- --ir <LLVM>/test/CodeGen/AArch64 --ir <LLVM>/test/DebugInfo/AArch64
```

## Rollback

Revert `83fdc07` and `d8d4963`. Nothing depends on them.

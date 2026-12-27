---
title: "M2: quadratic scan in the GlobalISel Localizer"
status: published
tags: [zllvm, m2, backend, debug-path, benchmark, report]
---

# M2: quadratic scan in the GlobalISel Localizer

The first change to the compiler: patch `0001` of the series described in [[integration-strategy]],
`patches/llvmorg-23.1.8/0001-GlobalISel-Localizer-first-users-by-position.patch`. It belongs to [[ROADMAP]] M2
("reduce redundant traversals ... guided by profiles"). The problem was found in [[M0-baseline-report]]; numbers
are taken as [[measurement-protocol]] says.

## Summary

- **Problem.** At `-O0` the GlobalISel `Localizer` finds the first user of each instruction that it moves by
  walking forward through the block. In a large straight-line block that is quadratic: 77% of `llc -O0` time on
  `blake3_neon.c`.
- **Change.** Once one walk in a block takes 128 steps, first users in that block are found by position, with a
  checkpoint every 32 instructions. Every instruction is moved to the same place as before.
- **Target metric** (instructions retired, paired, 10 rounds): `backend/blake3/O0g` −61.4% (4173 M → 1612 M),
  `compile/blake3/O0g` −43.3% (5912 M → 3357 M), compile, link and first run −37.0%. Wall time on a contended
  host: −56%, −46% and −29%.
- **Generated code.** Byte-identical objects, debug information included: 365 of 365 at `-O0 -g` (the corpus and
  338 files of LLVM and clang) and 394 of 394 over `-O0 -g` and `-O2`; the same with a stress build of the
  patch. LLVM's 4181 AArch64 code generation and debug information tests: none worse, with and without
  assertions.
- **Everything else.** 311 cases in two paired runs with a control toolchain. Outside BLAKE3 at `-O0` one small
  case gains (`backend/vec/O0g`, −1.35%). Every `slower` verdict of the candidate was looked at and none is an
  effect of the change: instruction counts and wall times do not reproduce or are shared by the control, and
  peak memory is equal once the same code is compared under several code signatures.
- **Decision.** No regression is confirmed, so the patch is proposed for the series. A first version that cost
  about 2% of peak memory on the target workload was not proposed and is described below.

## The problem

At `-O0` on arm64, code is selected by GlobalISel. Its `Localizer` pass moves constants and similar cheap
instructions next to their users, so that the fast register allocator does not keep them in registers across a
whole function. Inside one block, `Localizer::localizeIntraBlock` moves each such instruction to just before its
first user, and finds that user by walking forward from the instruction until it meets one. A walk costs as many
steps as the two are apart, so a block with many localized instructions far from their users costs
instructions × distance.

Scan steps counted with an instrumented baseline `llc -O0` on `-O0 -g` bitcode:

| input | instructions seen by the pass | localized | scan steps | steps per localized instruction |
|---|--:|--:|--:|--:|
| `llvm/lib/Support/CommandLine.cpp` | 80 101 | 14 371 | 107 774 | 7.5 |
| `llvm/lib/IR/Verifier.cpp` | 234 952 | 38 369 | 199 890 | 5.2 |
| `llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp` | 668 742 | 106 040 | 1 916 935 | 18.1 |
| `llvm/lib/Support/BLAKE3/blake3_portable.c` | 28 844 | 8 454 | 12 672 294 | 1 499 |
| `llvm/lib/Support/BLAKE3/blake3_neon.c` | 30 689 | 5 388 | 55 174 733 | 10 240 |

Ordinary code has small blocks and the scan is cheap. BLAKE3 is straight-line code: one block of
`blake3_neon.c` has 24 305 instructions, 5 065 of them localized, and takes 55.08 million of the steps. In a
sampling profile the pass is 77.1% of `llc -O0` time on `blake3_neon.c` and 46.5% on `blake3_portable.c`.
Other long straight-line functions, such as unrolled or generated code, can be expected to behave the same; none
besides BLAKE3 was measured.

## The change

The scan stays as it is until one scan in a block takes 128 steps or more. From then on, for that block:

- Every 32nd instruction is a **checkpoint**, with a number that increases along the block. The checkpoints are
  kept in a map from instruction to number.
- The **position** of an instruction is the number of the first checkpoint at or after it, together with the
  distance to that checkpoint. Positions are found by walking at most to the next checkpoint, and they compare
  the way the instructions are ordered.
- The first user of a localized instruction is the user with the lowest position after the instruction.
- When a checkpoint is itself moved, the instruction after it takes over its number. Moved instructions are
  never checkpoints, so where many of them land in one place the walk to the next checkpoint grows; when it
  exceeds 128 steps the block is numbered again.

The first user found this way is the instruction that the scan finds, so every instruction is moved to the same
place and the generated code does not change. The map is used only for lookups, and the lowest position is
unique, so nothing depends on the order of pointers.

Cost: numbering a block is one pass over it and one map entry per 32 instructions (about 760 entries for the
large block above, 33 KiB for the map of its function); a lookup walks at most 128 steps per user in place of the whole distance. A block is numbered again
only after at least 97 instructions were moved to one place, so the worst case is still a product of block size
and moves, but about a hundred times smaller than that of the scan.

The patch is 117 lines of code in one function and a helper class, and a test file
(`llvm/test/CodeGen/AArch64/GlobalISel/localizer-large-block.mir`). Upstream `main` had the same scan on
2026-12-26; the patch has not been proposed upstream.

### First version, replaced

The first version gave every instruction of a large block its own number (a map entry per instruction, with gaps
between numbers for moved instructions). It was as fast and also produced identical objects, but the map is
about 1 MiB for the large block, and that showed: over 40 paired runs of `llc -O0` on `blake3_neon.c` its peak
memory footprint was 529 KiB above the baseline's on average (standard error 193 KiB; an identical copy of the
baseline measured +131 KiB, standard error 152 KiB), about 2% of 24.5 MiB. That is a regression of a relevant
metric on the same workload, so the version was not proposed, and checkpoints replaced the per-instruction
numbers. The measurements of the first version are kept as `bench/results/20261226T231806-m2-localizer-first-version`
and `bench/results/20261226T233459-m2-localizer-first-version-tu`; the other numbers in this report are of the final patch.

The first version also moved an instruction with a single user before that user without any search. That is
correct only because a definition comes before its users, and its gain was within noise, so it was dropped: the
final patch finds the same instruction as the scan for any input.

## Correctness

Baseline: LLVM 23.1.8 unchanged, `clang` sha256 `f53d56c7…cdf5`, `llc` `66892a40…18d1`. Candidate: the same
source with the series applied, built by `toolchain/candidate.sh` with the same configuration, `clang`
`17bdd2b4…c55d`, `llc` `44413164…48f3`.

| check | result |
|---|---|
| Objects of the corpus (27 sources) at `-O0 -g` plus 338 files of LLVM and clang with LLVM's own flags (`tools/objdiff.py --config O0g`, 7 globs) | 365 of 365 byte-identical |
| Objects of the corpus and `llvm/lib/Support/*.cpp` at `-O0 -g` and `-O2` | 394 of 394 byte-identical |
| The same 365 objects with a **stress build** of the patch (every block numbered at its first scan, a checkpoint every 3 instructions, numbering again after 12 steps) | 365 of 365 byte-identical |
| Smoke corpus, baseline and candidate (`tools/smoke.py`) | 21 of 21 programs, both |
| LLVM tests `CodeGen/AArch64` and `DebugInfo/AArch64`, release builds (`tools/litdiff.py`) | baseline 4029 pass, candidate 4030 pass (the new test); 31 fail in both for want of tools that are not built; no test is worse |
| The same tests, candidate built with assertions | 4150 pass, 27 fail as in the baseline, no assertion fails, no test is worse |
| The same tests, stress build with assertions | 4150 pass, 27 fail as in the baseline, no test is worse |
| New test with two deliberate bugs (moved checkpoints not handed on; stale checkpoints kept when numbering again) | fails for both, as it should |

The new test has three functions. Its expected output was generated with the baseline `llc`, so it states what
the scan does. Counted with an instrumented build, it runs 170 scans and 533 lookups by position, hands on the
number of a moved checkpoint 16 times (13 times to an instruction that is a checkpoint already and keeps its own
number), sinks one instruction with only a phi user
inside a numbered block, and numbers one block a second time.

Debug information is part of the compared objects (`-O0 -g`), so it is identical too.

## Performance

Target metric, declared before the work ([[next-steps]], queue item 2): instructions retired of
`backend/blake3/O0g` and `compile/blake3/O0g`. `backend/…` is `llc` on the bitcode of the BLAKE3 sources,
`compile/…` is `clang -c` on the sources, and `e2e-first-run/…` is compile, link and the first run of the program.

Every round measures three toolchains in rotated order: `base`, `cand`, and `control`, which is the baseline's
code under another code signature ([[measurement-protocol]], "Controls"). Differences are paired by round and
given with a 95% bootstrap interval. All runs are process-cold with a warm page cache. The load average was
between 6 and 44 throughout, so wall times are for orientation.

### Target cases

`bench/results/20261227T002238-m2-localizer`, 10 rounds after a warm-up round:

| case | metric | baseline p50 (p95) | candidate p50 (p95) | candidate against baseline | control against baseline |
|---|---|--:|--:|--:|--:|
| `backend/blake3/O0g` | instructions, M | 4173.1 (4180.1) | 1612.4 (1617.7) | −61.35% [−61.39, −61.31] | −0.02% [−0.06, +0.03] |
| | wall, ms | 335.7 (1043.6) | 149.2 (213.1) | −56.41% [−57.40, −54.79] | −0.15% [−2.84, +2.53] |
| | peak, MiB | 24.47 | 24.15 | −0.88% [−2.34, +3.45] | +0.15% [−2.47, +2.97] |
| `compile/blake3/O0g` | instructions, M | 5912.2 (5947.8) | 3356.5 (3372.9) | −43.25% [−43.32, −43.22] | +0.07% [−0.01, +0.12] |
| | wall, ms | 607.3 (1387.2) | 342.8 (743.0) | −46.49% [−47.64, −42.85] | −1.06% [−9.85, +2.61] |
| | peak, MiB | 31.31 | 31.40 | −0.25% [−1.61, +2.04] | +1.67% [+0.55, +3.65] |
| `e2e-first-run/blake3/O0g` | instructions, M | 6915.9 (6945.5) | 4353.8 (4412.5) | −37.01% [−37.07, −36.86] | +0.06% [+0.00, +0.15] |
| | wall, ms | 918.7 (1532.4) | 656.2 (971.9) | −29.05% [−32.95, −28.61] | +1.58% [−2.47, +9.13] |
| | peak, MiB | 31.48 | 31.19 | −0.23% [−2.93, +1.51] | +2.01% [−1.72, +4.66] |

The backend case alone, 30 rounds with three controls (`bench/results/20261227T002022-m2-localizer-blake3-backend`):
instructions 4167.7 M → 1608.5 M, −61.41% [−61.41, −61.38]; wall 339.9 → 152.6 ms, −55.04% [−55.47, −54.66];
peak −0.00% [−1.09, +2.11]. The controls are within ±0.01% in instructions and between +0.2% and +1.2% in peak,
all noise, and +0.65% to +0.79% in wall time.

Per file with `llc -O0` alone: `blake3_neon.c` 2543.8 M → 599.6 M instructions (−76.4%), `blake3_portable.c`
1258.3 M → 643.2 M (−48.9%). In a sampling profile the pass falls from 77.1% to 6.8% of `llc -O0` time on
`blake3_neon.c` and from 46.5% to 5.0% on `blake3_portable.c`.

BLAKE3 at `-O2` does not run the pass and does not change: `backend/blake3/O2` −0.00% [−0.12, +0.04],
`compile/blake3/O2` −0.03% [−0.08, +0.18] instructions.

One other case gains: `backend/vec/O0g`, 114.0 M → 112.2 M instructions, −1.35% [−1.62, −1.20] (control −0.02%),
and with it `compile/vec/O0g`, −0.16% [−0.30, −0.09].

### All cases

The main run has 271 cases (suites `startup`, `micro`, `kernels`, `phases`). The large-file run
`bench/results/20261227T004840-m2-localizer-tu` has 40 (four files of LLVM as whole compiles, backend alone and
front-end phases; 5 rounds). Cases by verdict against the baseline:

| run | toolchain | metric | cases | faster | noise | slower |
|---|---|---|--:|--:|--:|--:|
| main | cand | wall | 271 | 14 | 251 | 6 |
| main | cand | instructions | 271 | 17 | 248 | 6 |
| main | cand | peak memory | 271 | 45 | 210 | 16 |
| main | control | wall | 271 | 7 | 257 | 7 |
| main | control | instructions | 271 | 15 | 252 | 4 |
| main | control | peak memory | 271 | 26 | 237 | 8 |
| large files | cand | wall | 40 | 2 | 36 | 2 |
| large files | cand | instructions | 40 | 0 | 39 | 1 |
| large files | cand | peak memory | 40 | 2 | 34 | 4 |
| large files | control | wall | 40 | 2 | 36 | 2 |
| large files | control | instructions | 40 | 1 | 38 | 1 |
| large files | control | peak memory | 40 | 2 | 38 | 0 |

The control runs the baseline's code, so its rows are what a run of this size reports without any change. The
large files show nothing beyond that in instructions: the walk is short in their small blocks (5 to 18 steps per
moved instruction), so there was nothing to gain there. Every `slower` verdict of the candidate was followed up.

**Instructions, 7 cases.**

- `run/blake3/O2` (+0.01%) runs the compiled program, which is linked from identical objects.
- `phase-irgen/DAGCombiner/O2` (+0.06% [+0.02, +0.14], 5 rounds) is a front-end phase: the `phase-…` cases stop
  before code generation, so the changed function does not run in them.
- `startup/lld--version` (+1.54%, control −2.42%), `link-lld/link/O0g` (+0.24%), `compile/fp_arith/O2` (+0.12%),
  `compile/int_arith/O0g` (+0.11%) and `phase-syntax/vec/O2` (+0.10%) were measured again over 30 rounds, with
  the candidate's code under four signatures and the baseline's code under three more
  (`bench/results/20261227T005619-m2-localizer-instr-identity`). All 35 comparisons are noise; the candidate
  itself is between −0.19% and +0.16%.

**Peak memory, 20 cases.** The patch allocates only when a block is numbered: a map with one entry of 16 bytes
per 32 instructions, freed when the function is done. A block in which no walk reaches 128 steps allocates
nothing. Counted with an instrumented build, the largest map during a whole `llc -O0` run is:

| input | blocks numbered | largest numbered block, instructions | largest map |
|---|--:|--:|--:|
| `blake3_neon.c` | 3 | 24 305 | 33.0 KiB |
| `blake3_portable.c` | 3 | 14 427 | 16.5 KiB |
| `DAGCombiner.cpp` | 469 | 882 | 2.1 KiB |
| `Verifier.cpp` | 5 | 769 | 1.0 KiB |
| `CommandLine.cpp` | 2 | 559 | 1.0 KiB |
| `APInt.cpp` | 0 | | none |

So the verdicts below, which are of 50 KiB to more than 1 MiB, come from somewhere else: the footprint of a
binary depends on its file as well as on its code ([[measurement-protocol]], "Controls").

- Ten are `llc` on small inputs: `startup/llc-empty-O0` and nine `backend/…` cases, +1.3% to +3.4% of a
  footprint of 3 to 5 MiB. One of them is at `-O2`, where the pass does not run. In a first follow-up with four
  controls (`bench/results/20261227T005109-m2-localizer-llc-peak-controls`, 30 rounds) the candidate was above
  the baseline in six of seven cases and each control in one to three, so the candidate's code was signed again
  as well. Six of the inputs were then measured over 30 rounds with the candidate's code under four signatures
  and the baseline's code under four (`bench/results/20261227T005342-m2-localizer-llc-peak-identity`). Mean difference from `base` over the
  six inputs: candidate's code +67, +5, +9 and −19 KiB; baseline's code 0, +7, +21 and +41 KiB. The means are
  +16 and +17 KiB: the same code under another signature moves the footprint as much as the patch seems to.
- Three are `run/…` cases, which run the compiled program; the control has the identical value in two of them.
- Five are front-end phases, which stop before code generation (`phase-iropt/memory/O2`,
  `phase-irgen/containers/O2`, `phase-irgen/APInt/O2`, `phase-iropt/CommandLine/O0g`,
  `phase-iropt/DAGCombiner/O2`).
- `e2e-first-run/int_arith/O0g` is +0.44% [+0.07, +0.67], and the control +0.48% [−1.14, +0.88].
- `tu-compile/DAGCombiner/O0g` is +0.25% [+0.07, +1.19] of 528 MiB over 5 rounds, which is 1.3 MiB where the
  patch allocates 2 KiB, while `llc` alone on the same file, where the pass does the same work, is +0.01%
  [−0.86, +1.82]. Measured again over 10 rounds (`bench/results/20261227T012336-m2-localizer-tu-peak-recheck`),
  all five comparisons are noise: the candidate +0.26% [−0.28, +0.61], its code under two other signatures
  +0.06% [−0.19, +0.75] and +0.21% [−0.04, +0.57], and two controls −0.03% [−0.43, +0.27] and +0.07%
  [−0.36, +0.46].

On the inputs where the patch does allocate, peak memory does not move: the BLAKE3 rows above, and 40 paired
runs of `llc -O0` per file beside four controls: `blake3_neon.c` −33 KiB (standard error 134 KiB; controls −152
to +48 KiB), `blake3_portable.c` +32 KiB (standard error 78 KiB; controls +10 to +94 KiB).

**Wall time, 8 cases.** Two of them (`compile/fp_arith/O2`, `phase-syntax/vec/O2`) are also among the instruction
verdicts above, which did not reproduce; the other six have equal instruction counts.

- Main run: `compile/fp_arith/O2`, `compile/nbody/O0g`, `phase-iropt/memory/O2`, `phase-irgen/threads/O0g`,
  `phase-syntax/vec/O2` and `phase-iropt/hashmap/O0g`, +1.6% to +5.5% with upper bounds up to +17%. The control
  has seven such verdicts. Measured again over 30 rounds with a second signature of the candidate's code and two
  controls (`bench/results/20261227T011628-m2-localizer-wall-recheck`), five are noise.
  `phase-irgen/threads/O0g` is `slower` again, +4.74% [+0.30, +9.77]. It is a front-end phase with equal
  instruction counts, the candidate's code under its second signature measures +1.39% [−4.71, +8.04], and the
  baseline's own code under two other signatures +2.25% [−2.91, +9.13] and +6.87% [−0.33, +11.77]: there every
  binary other than `base` is slower by about as much.
- Large files: `phase-syntax/CommandLine/O2`, +98% [+8, +201] with the control at +49% [−53, +176], which is a
  burst of load in a run of 5 rounds, and `phase-iropt/CommandLine/O0g`, +2.11% [+0.01, +35.63]. Both are
  front-end phases.

No regression is confirmed in any metric.

## Limits

- **Host.** Other jobs ran on the machine during every measurement. Instruction counts are the evidence; wall
  times are given for orientation.
- **Targets.** Only the AArch64 backend is built here, so the GlobalISel tests of other targets did not run. The
  pass is target-independent and the patch does not look at the target.
- **Worst case.** Many instructions moved to one place in a very large block still cost block size × moves ÷ 97.
  No input in the corpus or the LLVM files comes near it.
- **Scope.** This removes one pathological case of the `-O0` backend. It does not change ordinary debug compiles,
  where the fixed cost of the process and the front end dominate ([[M0-baseline-report]]).
- **Not upstream.** The patch lives in this repository's series only.

## Reproduce

```sh
toolchain/build-llvm.sh && toolchain/candidate.sh && toolchain/control.sh
BASE=~/.cache/zllvm/build/llvmorg-23.1.8-release/bin
CAND=~/.cache/zllvm/build/llvmorg-23.1.8-candidate/bin
CONTROL=~/.cache/zllvm/build/llvmorg-23.1.8-control/bin

tools/smoke.py --cc base=$BASE --cc cand=$CAND
tools/objdiff.py --tc base=$BASE --tc cand=$CAND --config O0g --llvm 'llvm/lib/Support/*.cpp' --llvm 'llvm/lib/Support/*.c' \
    --llvm 'llvm/lib/CodeGen/GlobalISel/*.cpp' --llvm 'llvm/lib/CodeGen/SelectionDAG/*.cpp' \
    --llvm 'llvm/lib/Transforms/InstCombine/*.cpp' --llvm 'llvm/lib/IR/*.cpp' --llvm 'clang/lib/Sema/SemaE*.cpp'
tools/objdiff.py --tc base=$BASE --tc cand=$CAND --llvm 'llvm/lib/Support/*.cpp'
tools/litdiff.py --tc base=$BASE --tc cand=$CAND llvm/test/CodeGen/AArch64 llvm/test/DebugInfo/AArch64
ZLLVM_ASSERTIONS=ON ZLLVM_TARGETS='llc opt FileCheck not count llvm-as llvm-dis llvm-mc llvm-objdump llvm-readobj llvm-dwarfdump llvm-nm split-file llvm-config' \
    toolchain/candidate.sh build
tools/litdiff.py --tc base=$BASE --tc asserts=~/.cache/zllvm/build/llvmorg-23.1.8-candidate-asserts/bin \
    llvm/test/CodeGen/AArch64 llvm/test/DebugInfo/AArch64

tools/zbench.py run --tc base=$BASE --tc cand=$CAND --tc control=$CONTROL --suite startup,micro,kernels,phases --rounds 10 --label m2-localizer
tools/zbench.py run --tc base=$BASE --tc cand=$CAND --tc control=$CONTROL --suite tu,phases --rounds 5 --label m2-localizer-tu
toolchain/control.sh 2 && toolchain/control.sh 3     # then, with all three controls:
K=${CONTROL%/bin}
tools/zbench.py run --tc base=$BASE --tc cand=$CAND --tc control=$CONTROL --tc control2=${K}2/bin --tc control3=${K}3/bin \
    --suite kernels --only blake3 --case '^backend/blake3/O0g$' --rounds 30 --label m2-localizer-blake3-backend

# Follow-up of verdicts: the candidate's code under three more signatures, beside the controls.
for n in c1 c2 c3; do ZLLVM_LLVM_BUILD=${CAND%/bin} toolchain/control.sh $n; done
set -- --tc base=$BASE --tc cand=$CAND --tc candcopy1=${K}c1/bin --tc candcopy2=${K}c2/bin --tc candcopy3=${K}c3/bin \
       --tc control=$CONTROL --tc control2=${K}2/bin --tc control3=${K}3/bin
tools/zbench.py run "$@" --suite startup,micro,kernels --rounds 30 --label m2-localizer-llc-peak-identity \
    --case '^(backend/(matmul|sha256|mandel|sort|errors)/O0g|startup/llc-empty-O0)$'
tools/zbench.py run "$@" --suite startup,micro,kernels,phases --rounds 30 --label m2-localizer-instr-identity \
    --case '^(compile/int_arith/O0g|compile/fp_arith/O2|phase-syntax/vec/O2|startup/lld--version|link-lld/link/O0g)$'
```

The two other follow-up runs (`…-wall-recheck`, `…-tu-peak-recheck`) use a subset of these toolchains; their
`report.md` lists them, and their cases are the ones named above.

```sh
tools/profile.py --iterations 8 --top 400 --match Localizer -- $CAND/llc -O0 -disable-verify -filetype=obj blake3_neon.O0g.bc -o /dev/null
```

The stress build is the patch with `Stride = 3` and `LongScan = 1`. The instrumented builds add counters to the
patched function and print them at the end of the pass; they were built from the candidate tree and are not part
of the series. The BLAKE3 bitcode comes from the corpus compile command with `-emit-llvm` (`tools/corpus.py`,
`compile_cmd`).

---
title: "D6: FastISel for debug builds"
status: draft
tags: [zllvm, zig, performance, debug, correctness]
---

# D6: FastISel for debug builds

[[D2-emit-report]] left out LLVM's fast instruction selector, because debug programs ran up to 34% more instructions and one file's
code grew 58%. This report gives the causes and a fix. The number continues D1 to D5; it is not item D6 of
[[zig-implementation-plan]], which is about the linker.

| | |
|---|---|
| Baseline | `debug` of `7580f25`: GlobalISel, as `llc -O0`. This change does not alter it |
| Change | a third mode, `zllvm fast_debug`: `src/addressing.zig` rewrites addresses, then LLVM's FastISel selects instructions |
| Status | **Off unless asked for.** Not proposed for merging as the default: some programs run longer (see [[#Run time]]) |

## Cause

FastISel for AArch64 handles an array access badly in two places of `AArch64FastISel.cpp`:

- `selectGetElementPtr` writes a constant, a multiplication and an addition for each variable index, even for elements of 4 bytes.
- `computeAddress` folds shifts, extensions and additions into a load or store, but not the variable index of a `getelementptr`.

So reading `a[i]` takes four instructions instead of one:

```asm
// FastISel alone          // after the rewrite
mov  x10, #4               ldr  w8, [x8, x9, lsl #2]
mul  x9, x9, x10
add  x8, x8, x9
ldr  w8, [x8]
```

`perm`, `matmul` and `sort` do little else than access arrays. The 58% are in one file of `blake3` (index 3), which is long runs of
array accesses.

## Change

Before selection, `getelementptr` with a variable index becomes `inttoptr(ptrtoint(base) + (index << 2) + offset)`, which FastISel
folds. Strides that are not a power of two use a shifted addition or subtraction where one is enough, else a multiplication.
FastISel folds only one index and gives up when it finds two, so an address that already has one is hidden behind a `freeze`,
which costs no instruction. Vectors, scalable types and other address spaces are left alone.

### A wrong address in LLVM's FastISel

`llc -O0 -fast-isel` of LLVM 23.1.8 miscompiles `*(int *)(x + (uintptr_t)&local)`: `computeAddress` stores `x` as the base and then
overwrites it with the stack slot. The rewrite would have made this pattern common, so it never puts a stack address there, and it
hides the conversions that a module contains itself. There is a test for it. It has not been reported to LLVM.

## Results

### Program instructions, code size and compile instructions

Ratios to GlobalISel. "Before" is FastISel alone, "after" is `fast_debug`. Below 1 is better than today's `debug`.

| Program | Program instructions, before | after | `__text`, before | after | Compile instructions, before | after |
|---|--:|--:|--:|--:|--:|--:|
| `perm` | 1.373 | 1.000 | 1.065 | 0.923 | 0.951 | 0.958 |
| `matmul` | 1.323 | 0.975 | 1.093 | 0.942 | 0.947 | 0.971 |
| `sort` | 1.196 | 0.958 | 1.069 | 0.937 | 0.899 | 0.895 |
| `sha256` | 1.137 | **1.012** | 1.088 | 0.980 | 0.918 | 0.936 |
| `nbody` | 1.086 | 0.980 | 1.024 | 0.954 | 0.923 | 0.944 |
| `interp` | 1.083 | 0.932 | 1.217 | 0.968 | 0.950 | 0.951 |
| `lz` | 1.054 | 0.986 | 1.017 | 0.970 | 0.910 | 0.928 |
| `hashmap` | 0.992 | 0.986 | 0.971 | 0.959 | 0.981 | 0.946 |
| `containers` | 0.987 | 0.985 | 0.976 | 0.971 | 0.920 | 0.908 |
| `mandel` | 0.974 | 0.975 | 0.928 | 0.928 | 0.949 | 0.965 |
| `blake3` | 0.964 | 0.958 | 1.230 | **1.010** | 0.404 | 0.389 |
| `vec` | | | 0.916 | 0.872 | 1.044 | **1.048** |
| `abi` | | | 0.943 | 0.941 | 1.016 | **1.016** |
| `memory` | | | 1.041 | **1.020** | 0.878 | 0.882 |
| `link` | | | 1.071 | **1.033** | 0.969 | 0.983 |
| `zig_lang` | 1.028 | **1.010** | 1.007 | **1.004** | 0.979 | 0.980 |
| `zig_collections` | 1.036 | **1.019** | 1.010 | **1.005** | 0.982 | 0.981 |
| `zig_parser` | 1.044 | **1.025** | 1.009 | **1.006** | 0.964 | 0.965 |
| Geometric mean, 21 C and C++ programs | | | 1.021 | 0.961 | 0.904 | 0.906 |

- Program instructions are listed for the programs that have a benchmark size, and `zig_lang`.
- The `blake3` file that grew 58%: 69,540 bytes with GlobalISel, 109,572 before, 74,516 after (+7%). FastISel loads a constant again
  before each use, where GlobalISel keeps it in a register.
- Large C++ files of LLVM, compile instructions of `fast_debug` against `debug`: `APInt` −15.8%, `Verifier` −12.4%,
  `CommandLine` −7.2%, `DAGCombiner` **+5.8%**. Their code is 3 to 7% smaller. `DAGCombiner` has hundreds of functions that FastISel
  hands to the slower SelectionDAG; FastISel alone costs the same there.
- Against stock LLVM (`llc -O0`): 0.711 of the compile instructions over 24 programs. From the two ratios, `debug` is at about 0.78.
- Peak memory of compiling does not change, but for `blake3`: **+41%** (24 to 34 MiB), in its last file, with FastISel alone as well.

### Run time

Fewer instructions did not make every program faster. Wall time against GlobalISel, medians of five rounds:

| Program | Time | | Program | Time |
|---|--:|---|---|--:|
| `perm` | **+18.6%** | | `mandel` | no difference |
| `matmul` | **+17.9%** | | `hashmap` | no difference |
| `lz` | **+8.5%** | | `containers` | no difference |
| `sort` | **+7.7%** | | `blake3` | no difference |
| `zig_parser` | **+7.4%** | | `zig_collections` | no difference |
| `sha256` | **+2.4%** | | `interp` | −11.2% |
| `nbody` | **+2.1%** | | | |

The Mac was busy, but the control showed no such differences, and cycles show the same in a second run (`perm` +14%, `matmul` +18%,
`lz` +8%, `sort` +5%). FastISel without the rewrite is worse: +24%, +26%, +11% and +12% in cycles.

- It is not where the code lands: with 0 to 7 instructions inserted before every function, `perm`, `matmul` and `sort` stayed
  slower each time.
- For `perm` and `matmul` it is largely how FastISel writes a compare and its branch. Replacing only `cmp` by `subs` in the
  assembly, which GlobalISel uses and which does not change the number of instructions, took `perm` from +25% to −6% and `matmul`
  from +12% to +3%. Why this processor does so is not known.
- That does not explain `sort`. `lz`, `sha256` and `zig_parser` were not examined this way.

LLVM's C API gives no control over it, and the project does not patch LLVM.

## Checks

- `mise run differential -- --fast-debug --ir …` with LLVM's AArch64 and debug-info tests: 0 failures, 20 known differences. The objects are
  not LLVM's `-O0` objects, so they are not compared; 86 of 86 program runs and debug-info checks pass.
- What `fast_debug` cannot compile and `debug` can: `preserve_none` with Swift attributes, arm64e authenticated calls, memory tagging,
  and sometimes one SVE test, where LLVM reads freed memory. `llc -fast-isel` fails on the same files. In the other direction,
  GlobalISel does not finish on six tests that FastISel compiles.
- `debug` and `release` are unchanged: 0 failures and the same 5 known differences as main.
- Random C programs with pointer arithmetic, compared with `debug`: 1,020 programs, no difference. FastISel alone got 24 of 40 wrong
  of the kind that has the defect above.

## Reproduce

`bench/results/20261230T142827-d6-fastisel`, `…144123-d6-fastisel-tu` and `…144250-d6-fastisel-vs-llvm`. The base is a build of this branch; it
runs in `debug` mode. "Before", the assembly experiments and the random programs came from scripts that were not kept.

```sh
mise run bench -- --fast-debug --base <this zllvm> --suite startup,compile,run --case debug --rounds 5
mise run bench -- --fast-debug --base <this zllvm> --suite tu --case debug --rounds 3
mise run bench -- --fast-debug --suite startup,compile --case debug --rounds 5
mise run differential -- --fast-debug --ir <LLVM>/test/CodeGen/AArch64 --ir <LLVM>/test/DebugInfo/AArch64
```

## Decision for the owner

FastISel saves about 9% of compile instructions and 4% of code, and costs up to 19% of run time in some debug programs. The project's
rule does not allow that without approval, so `debug` keeps GlobalISel.

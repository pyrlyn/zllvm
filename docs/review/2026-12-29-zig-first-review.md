---
title: Review of the Zig-first slice (PR 8)
tags: [zllvm, review, zig]
---

# Review of the Zig-first slice (PR 8)

Reviewed commit `5656047da22026c289556692dd9dcf2f4d58064d` against `main` at `c7019f4`. Host, SDK and linker are those of
[[toolchain-pin]]. The fixes are on branch `zig-z0-stabilize`, cut from the reviewed commit. Back to [[next-steps]].

**Verdict:** the design holds: one process, Zig over LLVM's C API, no C++. The reviewed commit is not safe to use,
because it miscompiles one construct and reports some failed compiles as successes. With the fixes, ZLLVM writes the
same bytes as LLVM's own tools on every input compared, apart from five explained differences.

## Defects found and fixed

| # | Defect in `5656047` | Effect | Test |
|--:|---|---|---|
| 1 | Static constructors of equal priority were emitted in reverse. The C API creates target machines without `.init_array`, and has no setter | **Miscompile**: programs run their initializers in the wrong order | constructors run in priority order, then in the order of the module |
| 2 | An error diagnostic of the code generator was ignored | Exit status 0 and an object with wrong code in it | an error diagnostic of the code generator fails the compile |
| 3 | No assembly parser was registered | Inline and module-level assembly ended the process | inline assembly is assembled, and its errors are reported |
| 4 | Only the default triple was accepted | Everything clang writes (`arm64-apple-macosx…`) was rejected | supported triples; the declared triple sets the minimum OS version |
| 5 | Text without a data layout was parsed with LLVM's default one | Loads and stores with too small an alignment | omitting the layout does not change the code |
| 6 | LLVM's messages were discarded | "invalid IR" without a line or a reason | messages name the line of the input |
| 7 | LLVM's output buffer leaked, and a failed write could leave part of an object | Memory growth in library use; a truncated output file | none of its own; the buffer is now freed on every path and the output file is removed after a failed write |

Concurrency was checked too: parallel compiles give the bytes of a single one. Registration of the target stays the only
process-wide state.

## Differential evidence

`mise run differential -- --ir <LLVM>/test/CodeGen/AArch64 --ir <LLVM>/test/DebugInfo/AArch64` compares objects byte by
byte with `llc -O0` for debug, and with `opt -passes='default<O3>'` and `llc -O3` for release.

| Input | Mode | Identical | Rejected by both | Known differences | Failures |
|---|---|--:|--:|--:|--:|
| corpus (27 modules) | debug | 27 | 0 | 0 | 0 |
| corpus (27 modules) | release | 27 | 0 | 0 | 0 |
| LLVM's AArch64 tests | debug | 2106 | 813 | 1 | 0 |
| LLVM's AArch64 tests | release | 2119 | 797 | 4 | 0 |

"Rejected by both" is mostly scalable-vector code (SVE and SME): those tests ask for CPU features on their `RUN` line, and
this comparison compiles everything for the default CPU. Six of them in debug mode are timeouts of 30 s in both. So this
says nothing about SVE, SME or other CPU settings. All 77 program runs and debug-info verifications passed.

The known differences are listed with their reasons in `tools/differential.zig`. The run fails if another one appears, and
also if one of these goes away:

- `arm64ec-alias`, `arm64ec-hybrid-patchable` (release): `opt` writes bitcode that `llc` cannot read, so there is no
  reference. For the second, going through textual IR gives ZLLVM's bytes.
- `callbr-asm-outputs-indirect-isel` (both modes): `llc` runs the IR verifier once more before instruction selection and
  rejects it. With `-disable-verify` the bytes are equal.
- `swifttail-funclet` (release): writing the module between `opt` and `llc` drops debug types. clang, which stays in one
  process, emits the same number and size of entries as ZLLVM.

## Limitations that remain

- LLVM reports some errors with `report_fatal_error`, which ends the process. A library user cannot catch that.
- The C API has no setter for call-site information in DWARF, so that differs from what clang asks for.
- When the input declares no layout, ZLLVM puts one in front of it, and a message about line 1 shows it.
- Nothing is stepped through in a debugger; see [[compatibility-boundary]].
- No hosted CI job was added. Building the pinned LLVM on a hosted runner would take hours. `mise run ci` runs the same
  checks locally.

## Older work

The unmerged worktrees were only read. Patch 0001 (Localizer) changes LLVM itself, and ZLLVM links the unpatched pin, so it
does nothing for these results. The deferred clang builtins belong to the C frontend, which ZLLVM does not contain. Their
alternative with a measured regression stays unmerged.

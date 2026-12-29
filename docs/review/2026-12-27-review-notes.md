---
title: Review notes (Dec 27)
tags: [zllvm, review]
---

# Review notes (Dec 27)

Remarks from a review of `main` at `429306e`: the Python harness in `tools/`, the shell scripts in
`toolchain/`, the corpus manifest and the patch series. No wrong results were found; these are
robustness and maintenance points. Back to [[next-steps]].

## 1. No CI runs the harness tests

The repository has no workflow, so `tools/test_*.py` run only when someone runs them by hand.
The candidate-reset and harness tests guard the measurement protocol (no lost work in progress,
confined report paths, validated compiler and linker commands). A small macOS job running
`python3 -m unittest discover -s tools -p 'test_*.py'` on pull requests would keep them honest.

## 2. `tools/test_harness.py` cannot be imported off macOS

`tools/zbench.py` line 42 loads `/usr/lib/libproc.dylib` at import time, so importing `zbench`
(and therefore `test_harness.py`, which also covers `corpus`, `profile` and `smoke`) fails with
`OSError` on Linux. Loading the library lazily inside `measure()` would let the pure-Python tests
(argument validation, report confinement, blessing rules) run anywhere.

## 3. `--only` with a program of the wrong kind reports "unknown program"

`corpus.programs(kind, only)` filters by kind before it checks `only`
([tools/corpus.py](../../tools/corpus.py) line 137), so `zbench.py run --suite kernels --only abi`
fails with "unknown program in ['abi']" although `abi` exists (it is a smoke program). Checking
the names against the whole manifest first, then reporting "not a kernel", would say what is wrong.

## 4. `toolchain/control.sh` has no copy fallback off APFS

Lines 21 and 22 use `cp -c -R` (APFS clone) with no fallback, while `toolchain/candidate.sh`
falls back to `cp -R`. On a non-APFS volume (an external disk, `ZLLVM_CACHE` elsewhere) the
control cannot be made.

## 5. `corpus.llvm_tu_flags` indexes past the end on a trailing `-Xclang`

[tools/corpus.py](../../tools/corpus.py) line 163 reads `argv[i + 1]` without a bounds check, so a
compile command ending in `-Xclang` raises `IndexError` instead of a clear error. CMake does not
emit that today; a bounds check costs nothing.

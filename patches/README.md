# Patches

Changes to LLVM, kept as patch files against the pinned release. See [docs/integration-strategy.md](../docs/integration-strategy.md).

- `patches/<tag>/series` lists the patch files of that directory in application order, one name per line.
  Lines starting with `#` are comments.
- `toolchain/candidate.sh` applies the series to a copy of the pinned source and builds it.
- Each patch starts with a short description: what it changes, whether generated code may change, and where its
  evidence is.
- To add one: edit the candidate tree, build it with `toolchain/candidate.sh build`, write
  `toolchain/candidate.sh diff` to `patches/<tag>/NNNN-name.patch` (new files are included), put the description
  above the diff, add the name to `series`, and rebuild from the series with `ZLLVM_DISCARD=1 toolchain/candidate.sh`.
- To change the last patch of the series: edit the candidate tree, build and test it, replace the diff of the
  patch file with `git -C <candidate tree> diff HEAD -- <its files>`, and rebuild from the series. The tree's `HEAD`
  is the pin, so that diff is the whole patch and not the last edit.

Licence: every file in this directory modifies LLVM source and is licensed under the Apache License v2.0 with LLVM
Exceptions, like the files it changes (https://llvm.org/LICENSE.txt). The pinned upstream revision is in
`toolchain/llvm.pin`.

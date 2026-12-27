# Patches

Changes to LLVM, kept as patch files against the pinned release. See [docs/integration-strategy.md](../docs/integration-strategy.md).

- `patches/<tag>/series` lists the patch files of that directory in application order, one name per line.
  Lines starting with `#` are comments.
- `toolchain/candidate.sh` applies the series to a copy of the pinned source and builds it.
- Each patch starts with a short description: what it changes, whether generated code may change, and where its
  evidence is.

Licence: every file in this directory modifies LLVM source and is licensed under the Apache License v2.0 with LLVM
Exceptions, like the files it changes (https://llvm.org/LICENSE.txt). The pinned upstream revision is in
`toolchain/llvm.pin`.

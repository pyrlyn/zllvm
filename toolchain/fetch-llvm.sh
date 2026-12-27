#!/bin/sh
# Fetch the pinned LLVM commit (shallow, sparse) into the shared cache and verify the SHA.
set -eu
. "$(dirname "$0")/env.sh"
mkdir -p "$ZLLVM_LLVM_SRC"
cd "$ZLLVM_LLVM_SRC"
if [ ! -d .git ]; then
  git init -q
  git remote add origin "$LLVM_REPO"
fi
# libc: llvm/CMakeLists.txt requires its shared headers; libunwind: lld/MachO includes its headers.
git sparse-checkout set --cone llvm clang lld cmake third-party libunwind libc
if [ "$(git rev-parse -q --verify HEAD 2>/dev/null || true)" != "$LLVM_SHA" ]; then
  git fetch -q --depth 1 origin "$LLVM_SHA"
  git checkout -q --detach FETCH_HEAD
fi
head=$(git rev-parse HEAD)
[ "$head" = "$LLVM_SHA" ] || { echo "error: LLVM checkout is $head, pin is $LLVM_SHA" >&2; exit 1; }
[ -z "$(git status --porcelain)" ] || { echo "error: LLVM checkout has local modifications" >&2; exit 1; }
echo "$ZLLVM_LLVM_SRC @ $LLVM_SHA ($LLVM_TAG)"

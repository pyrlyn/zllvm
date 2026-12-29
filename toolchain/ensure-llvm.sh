#!/bin/sh
# Make sure the pinned LLVM is there: verify the checkout, reuse a build of exactly that commit, else build it.
set -eu
here=$(dirname "$0")
. "$here/env.sh"
"$here/fetch-llvm.sh"
[ -x "$ZLLVM_BIN/llvm-config" ] && [ -x "$ZLLVM_BIN/clang" ] || exec "$here/build-llvm.sh"
version=$("$ZLLVM_BIN/llvm-config" --version)
[ "llvmorg-$version" = "$LLVM_TAG" ] || { echo "error: $ZLLVM_BIN is LLVM $version, pin is $LLVM_TAG" >&2; exit 1; }
case $("$ZLLVM_BIN/clang" --version) in
  *"$LLVM_SHA"*) echo "reusing $ZLLVM_BIN" ;;
  *) echo "error: $ZLLVM_BIN was not built from $LLVM_SHA" >&2; exit 1 ;;
esac

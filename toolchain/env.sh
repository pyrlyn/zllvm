# shellcheck shell=sh
# Sourced by the scripts in toolchain/ (which sit next to it). Resolves the pin and shared cache paths.
. "$(dirname "$0")/llvm.pin"
ZLLVM_CACHE=${ZLLVM_CACHE:-$HOME/.cache/zllvm}
ZLLVM_LLVM_SRC=${ZLLVM_LLVM_SRC:-$ZLLVM_CACHE/llvm-project}
ZLLVM_LLVM_BUILD=${ZLLVM_LLVM_BUILD:-$ZLLVM_CACHE/build/$LLVM_TAG-release}
ZLLVM_BIN=$ZLLVM_LLVM_BUILD/bin
# The same LLVM, optimized with a profile (toolchain/build-pgo.sh). Only our executables link it.
ZLLVM_PGO_BUILD=${ZLLVM_PGO_BUILD:-$ZLLVM_CACHE/build/$LLVM_TAG-pgo-lto}

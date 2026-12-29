#!/bin/sh
# `zig build` against the pinned LLVM build; arguments are passed on.
set -eu
. "$(dirname "$0")/env.sh"
exec zig build "-Dllvm-config=$ZLLVM_BIN/llvm-config" "$@"

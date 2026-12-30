#!/bin/sh
# `zig build` against the pinned LLVM build; arguments are passed on.
# Our executables link the profile-optimized libraries if `mise run pgo` has built them; ZLLVM_PGO=off leaves them out.
set -eu
. "$(dirname "$0")/env.sh"
if [ "${ZLLVM_PGO:-on}" != off ] && [ -f "$ZLLVM_PGO_BUILD/zllvm-stamp" ]; then
  # The stamp is written last and names the source, so a partial or outdated build is not linked.
  if [ "$(cat "$ZLLVM_PGO_BUILD/zllvm-stamp")" = "$LLVM_SHA" ]; then
    echo "linking $ZLLVM_PGO_BUILD" >&2
    set -- "-Dllvm-exe-config=$ZLLVM_PGO_BUILD/bin/llvm-config" "$@"
  else
    echo "warning: $ZLLVM_PGO_BUILD is not from $LLVM_SHA; not used" >&2
  fi
fi
exec zig build "-Dllvm-config=$ZLLVM_BIN/llvm-config" "$@"

#!/bin/sh
# Candidate LLVM: the pinned source plus the patches listed in patches/<tag>/series, built next to the baseline
# with the same configuration. The baseline source and build are never modified.
#
#   toolchain/candidate.sh            reset the candidate tree to pin + series, then build
#   toolchain/candidate.sh build      build the tree as it is (keeps work in progress)
#   toolchain/candidate.sh diff       print work in progress (changes on top of pin + series) as a patch
#
# Work in progress is never discarded silently: a reset refuses to run while there are unstaged changes or
# new files, unless ZLLVM_DISCARD=1 is set.
# ZLLVM_ASSERTIONS=ON builds a second candidate with assertions in its own directory, for running tests.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
. "$here/env.sh"
baseline_src=$ZLLVM_LLVM_SRC
src=$ZLLVM_CACHE/candidate/llvm-project
build=$ZLLVM_CACHE/build/$LLVM_TAG-candidate
[ "${ZLLVM_ASSERTIONS:-OFF}" != ON ] || build=$build-asserts
patches=$here/../patches/$LLVM_TAG
mode=${1:-reset}
# Work in progress: anything that is not a staged change of the series (unstaged edits, new files).
wip() { git -C "$src" status --porcelain | grep -q -v '^[MADR]  '; }

case $mode in
reset)
  "$here/fetch-llvm.sh"
  if [ ! -d "$src/.git" ]; then
    mkdir -p "$(dirname "$src")"
    # APFS clone: instant and shares blocks with the baseline source until a file is changed.
    cp -c -R "$baseline_src" "$src" 2>/dev/null || cp -R "$baseline_src" "$src"
    git -C "$src" update-index -q --refresh   # the copy has new file times; refresh once so later diffs are fast
  fi
  [ "$(git -C "$src" rev-parse HEAD)" = "$LLVM_SHA" ] || { echo "error: candidate tree is not at the pin $LLVM_SHA" >&2; exit 1; }
  if wip && [ -z "${ZLLVM_DISCARD:-}" ]; then
    echo "error: $src has work in progress; export it with '$0 diff' or set ZLLVM_DISCARD=1" >&2
    exit 1
  fi
  # Skip the reset when the series is unchanged, so file times stay put and the next build is incremental.
  want=$(mktemp)
  if [ -f "$patches/series" ]; then
    grep -v -e '^#' -e '^$' "$patches/series" | while read -r name; do cat "$patches/$name"; done >"$want"
  fi
  stamp=$(shasum -a 256 <"$want" | cut -d' ' -f1)
  if [ "$(cat "$src/.git/zllvm-series" 2>/dev/null || true)" != "$stamp" ] || wip; then
    git -C "$src" reset -q --hard "$LLVM_SHA"
    git -C "$src" clean -q -f -d
    [ ! -s "$want" ] || git -C "$src" apply --index "$want"
    echo "$stamp" >"$src/.git/zllvm-series"
  fi
  rm -f "$want"
  ;;
build) [ -d "$src/.git" ] || { echo "error: no candidate tree; run '$0' first" >&2; exit 1; } ;;
diff)
  git -C "$src" add -N -- .   # so that new files are part of the patch
  exec git -C "$src" diff
  ;;
*) echo "usage: $0 [reset|build|diff]" >&2; exit 2 ;;
esac

ZLLVM_CANDIDATE=1 ZLLVM_LLVM_SRC=$src ZLLVM_LLVM_BUILD=$build "$here/build-llvm.sh"

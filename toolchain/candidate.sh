#!/bin/sh
# Candidate LLVM: the pinned source plus the patches listed in patches/<tag>/series, built next to the baseline
# with the same configuration. The baseline source and build are never modified.
#
#   toolchain/candidate.sh            reset the candidate tree to pin + series, then build
#   toolchain/candidate.sh build      build the tree as it is (keeps work in progress)
#   toolchain/candidate.sh diff       print work in progress (changes on top of pin + series) as a patch
#
# Reset refuses both unstaged and staged work not belonging to the selected
# or previously verified series, unless ZLLVM_DISCARD=1 is explicitly set.
# ZLLVM_ASSERTIONS=ON uses a separate assertions build.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
. "$here/env.sh"
baseline_src=$ZLLVM_LLVM_SRC
src=$ZLLVM_CACHE/candidate/llvm-project
build=$ZLLVM_CACHE/build/$LLVM_TAG-candidate
[ "${ZLLVM_ASSERTIONS:-OFF}" != ON ] || build=$build-asserts
patches=$here/../patches/$LLVM_TAG
mode=${1:-reset}

worktree_dirty() {
  ! git -C "$src" diff --quiet -- || [ -n "$(git -C "$src" ls-files --others --exclude-standard)" ]
}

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
  # Compute the exact requested tree in a temporary index, not the live
  # candidate index. Staged user edits cannot masquerade as a series.
  scratch=$(mktemp -d)
  trap 'rm -f "$scratch/series" "$scratch/index" "$scratch/index.lock"; rmdir "$scratch"' 0
  want=$scratch/series
  : >"$want"
  if [ -f "$patches/series" ]; then
    grep -v -e '^#' -e '^$' "$patches/series" | while read -r name; do cat "$patches/$name"; done >"$want"
  fi
  stamp=$(shasum -a 256 <"$want" | cut -d' ' -f1)
  GIT_INDEX_FILE=$scratch/index git -C "$src" read-tree "$LLVM_SHA"
  [ ! -s "$want" ] || GIT_INDEX_FILE=$scratch/index git -C "$src" apply --cached "$want"
  desired=$(GIT_INDEX_FILE=$scratch/index git -C "$src" write-tree)
  original=$(git -C "$src" rev-parse "$LLVM_SHA^{tree}")
  current=$(git -C "$src" write-tree)
  recorded=$(cat "$src/.git/zllvm-series-tree" 2>/dev/null || true)
  if [ "${ZLLVM_DISCARD:-0}" != 1 ]; then
    if worktree_dirty || { [ "$current" != "$desired" ] && [ "$current" != "$original" ] && [ "$current" != "$recorded" ]; }; then
      echo "error: $src has work in progress; export it with '$0 diff' or explicitly set ZLLVM_DISCARD=1" >&2
      exit 1
    fi
  fi
  # Old caches without a tree stamp are adopted only when their index matches
  # the requested series or the pin. Preserve unchanged files for incremental builds.
  if [ "$current" != "$desired" ] || worktree_dirty; then
    git -C "$src" reset -q --hard "$LLVM_SHA"
    git -C "$src" clean -q -f -d
    [ ! -s "$want" ] || git -C "$src" apply --index "$want"
  fi
  [ "$(git -C "$src" write-tree)" = "$desired" ] || { echo "error: candidate tree does not match series" >&2; exit 1; }
  echo "$stamp" >"$src/.git/zllvm-series"
  echo "$desired" >"$src/.git/zllvm-series-tree"
  ;;
build) [ -d "$src/.git" ] || { echo "error: no candidate tree; run '$0' first" >&2; exit 1; } ;;
diff)
  [ -d "$src/.git" ] || { echo "error: no candidate tree; run '$0' first" >&2; exit 1; }
  base=$(cat "$src/.git/zllvm-series-tree" 2>/dev/null || echo "$LLVM_SHA")
  scratch=$(mktemp -d)
  trap 'rm -f "$scratch/index" "$scratch/index.lock"; rmdir "$scratch"' 0
  cp "$src/.git/index" "$scratch/index"
  GIT_INDEX_FILE=$scratch/index git -C "$src" add -N -- .
  GIT_INDEX_FILE=$scratch/index git -C "$src" diff "$base"
  ;;
*) echo "usage: $0 [reset|build|diff]" >&2; exit 2 ;;
esac

ZLLVM_CANDIDATE=1 ZLLVM_LLVM_SRC=$src ZLLVM_LLVM_BUILD=$build "$here/build-llvm.sh"

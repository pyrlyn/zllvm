#!/bin/sh
# Control toolchain: the baseline's binaries under another code signature, in a directory of their own.
#
#   toolchain/control.sh [NAME]     make (or remake) build/<tag>-control[NAME] next to the baseline build
#
# The code of a control is the baseline's, byte for byte, so nothing that a paired run reports for a control
# against the baseline is an effect of a change. A control shows what a candidate gets for being another file:
# see "Controls" in docs/measurement-protocol.md. NAME (letters and digits) makes a further, different control.
# With ZLLVM_LLVM_BUILD set to another build directory, the copy is of that build (a candidate under another
# signature); give it a NAME that says so.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
. "$here/env.sh"
name=${1:-}
case $name in *[!A-Za-z0-9]*) echo "usage: $0 [NAME]   (letters and digits)" >&2; exit 2 ;; esac
control=$ZLLVM_CACHE/build/$LLVM_TAG-control$name
[ -x "$ZLLVM_BIN/clang" ] || { echo "error: no build at $ZLLVM_BIN; run toolchain/build-llvm.sh" >&2; exit 1; }
rm -rf "$control"
mkdir -p "$control/lib"
# Clones on APFS: no data is copied until a file is signed again. Elsewhere `-c` fails, possibly half way.
copy() { cp -c -R "$1" "$2" 2>/dev/null || { rm -rf "$2"; cp -R "$1" "$2"; }; }
copy "$ZLLVM_BIN" "$control/bin"
copy "$ZLLVM_LLVM_BUILD/lib/clang" "$control/lib/clang"
for f in "$control"/bin/*; do
  # Only Mach-O files carry a signature to replace; skip links to them and scripts.
  [ -f "$f" ] && [ ! -L "$f" ] && [ "$(head -c 4 "$f" | xxd -p)" = cffaedfe ] || continue
  codesign --force --sign - --identifier "zllvm.control$name.$(basename "$f")" "$f" 2>/dev/null ||
    { echo "error: cannot sign $f" >&2; exit 1; }
done
echo "control: $control/bin"

#!/bin/sh
# Record the profile that `build-pgo.sh use` optimizes for: $ZLLVM_CACHE/profile/<tag>.profdata.
#
# Needs `build-pgo.sh generate`. Compiles, in both modes, files of the pinned LLVM tree and Zig programs of
# corpus/training. None of them is an input of the benchmarks, so a gain there is a gain on code that the
# profile has not seen.
set -eu
. "$(dirname "$0")/env.sh"
root=$(cd "$(dirname "$0")/.." && pwd)
generate=$ZLLVM_CACHE/build/$LLVM_TAG-pgo-generate
work=$(mktemp -d)
trap 'rm -rf "$work"' 0
cd "$root"
zig build "-Dllvm-config=$ZLLVM_BIN/llvm-config" "-Dllvm-exe-config=$generate/bin/llvm-config" -Dprofile-generate \
  -Doptimize=ReleaseFast --prefix "$work/out"

emit() { # name source flags...: unoptimized bitcode for both modes
  name=$1 source=$2
  shift 2
  "$ZLLVM_BIN/clang" "$@" -O0 -g -c -emit-llvm "$source" -o "$work/$name.debug.bc" &
  "$ZLLVM_BIN/clang" "$@" -O2 -Xclang -disable-llvm-passes -c -emit-llvm "$source" -o "$work/$name.release.bc" &
  wait
}
sdk=$(xcrun --sdk macosx --show-sdk-path)
lib=$ZLLVM_LLVM_SRC/llvm/lib
reference=$ZLLVM_LLVM_BUILD
for file in Support/raw_ostream Support/YAMLParser IR/Constants IR/AsmWriter Analysis/ValueTracking \
  Transforms/InstCombine/InstCombineCompares CodeGen/MachineScheduler CodeGen/SplitKit MC/MCAssembler Target/AArch64/AArch64FrameLowering; do
  emit "$(basename $file)" "$lib/$file.cpp" -isysroot "$sdk" -std=c++17 -DNDEBUG -D__STDC_CONSTANT_MACROS -D__STDC_FORMAT_MACROS \
    -D__STDC_LIMIT_MACROS -fno-exceptions -funwind-tables -fno-rtti -fPIC -fvisibility-inlines-hidden -w \
    -I"$reference/include" -I"$ZLLVM_LLVM_SRC/llvm/include" -I"$reference/lib/$(dirname $file)" -I"$lib/$(dirname $file)"
done
for file in regcomp regexec xxhash; do
  [ ! -f "$lib/Support/$file.c" ] || emit "$file" "$lib/Support/$file.c" -isysroot "$sdk" -std=c17 -w -I"$reference/include" -I"$ZLLVM_LLVM_SRC/llvm/include"
done
for mode in debug:Debug release:ReleaseFast; do
  zig build-exe corpus/training/data.zig -O "${mode#*:}" -fllvm -target aarch64-macos.27.0 -fno-emit-bin \
    --cache-dir "$work/zig-cache" "--verbose-llvm-bc=$work/data.${mode%:*}.bc"
done

mkdir "$work/raw"
for mode in debug release; do
  for input in "$work"/*.$mode.bc; do echo "$mode $input"; done
done | LLVM_PROFILE_FILE="$work/raw/%m-%p.profraw" xargs -P "${ZLLVM_JOBS:-8}" -L 1 \
  sh -c '"$0" "$1" "$2" "$2.o" 2>"$2.err" || { cat "$2.err" >&2; exit 255; }' "$work/out/bin/zllvm"
mkdir -p "$ZLLVM_CACHE/profile"
xcrun llvm-profdata merge -o "$ZLLVM_CACHE/profile/$LLVM_TAG.profdata" "$work"/raw/*.profraw
ls -l "$ZLLVM_CACHE/profile/$LLVM_TAG.profdata"

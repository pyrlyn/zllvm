#!/bin/sh
# Build the LLVM libraries that ZLLVM links, from the pinned source without a patch, for speed:
#
#   toolchain/build-pgo.sh generate    libraries that record a profile, in build/<tag>-pgo-generate
#   toolchain/build-pgo.sh use         libraries optimized with $ZLLVM_PROFILE and for link-time optimization (ThinLTO),
#                                      in build/<tag>-pgo-lto
#
# Everything else is as in build-llvm.sh, whose build is the reference and is not touched.
# See docs/D5-pgo-report.md for how the profile is recorded.
set -eu
. "$(dirname "$0")/env.sh"
reference=$ZLLVM_BIN
[ -x "$reference/llvm-tblgen" ] || { echo "error: no reference build at $reference; run toolchain/build-llvm.sh" >&2; exit 1; }
case ${1:-} in
generate)
  build=$ZLLVM_CACHE/build/$LLVM_TAG-pgo-generate
  set -- -DLLVM_BUILD_INSTRUMENTED=IR -DLLVM_VP_COUNTERS_PER_SITE=6
  ;;
use)
  build=$ZLLVM_PGO_BUILD
  profile=${ZLLVM_PROFILE:-$ZLLVM_CACHE/profile/$LLVM_TAG.profdata}
  [ -f "$profile" ] || { echo "error: no profile at $profile" >&2; exit 1; }
  set -- "-DLLVM_PROFDATA_FILE=$profile" -DLLVM_ENABLE_LTO=Thin
  ;;
*) echo "usage: $0 generate|use" >&2; exit 2 ;;
esac
"$(dirname "$0")/fetch-llvm.sh" # checks that the source is the pinned one
rm -f "$build/zllvm-stamp" # written again when the build is complete; zig-build.sh links no other
free_gb=$(df -g "$ZLLVM_CACHE" | awk 'NR==2 {print $4}')
[ "$free_gb" -ge "${ZLLVM_MIN_FREE_GB:-12}" ] || { echo "error: only ${free_gb} GiB free; need ${ZLLVM_MIN_FREE_GB:-12}" >&2; exit 1; }
cmake -G Ninja -S "$ZLLVM_LLVM_SRC/llvm" -B "$build" "$@" \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_C_COMPILER="$(xcrun -f clang)" \
  -DCMAKE_CXX_COMPILER="$(xcrun -f clang++)" \
  -DCMAKE_OSX_SYSROOT="$(xcrun --sdk macosx --show-sdk-path)" \
  -DPython3_EXECUTABLE="$(command -v python3)" \
  -DLLVM_TABLEGEN="$reference/llvm-tblgen" \
  -DLLVM_TARGETS_TO_BUILD=AArch64 \
  -DLLVM_ENABLE_ASSERTIONS=OFF \
  -DLLVM_ENABLE_ZLIB=OFF -DLLVM_ENABLE_ZSTD=OFF -DLLVM_ENABLE_LIBXML2=OFF -DLLVM_ENABLE_LIBEDIT=OFF \
  -DLLVM_ENABLE_Z3_SOLVER=OFF \
  -DLLVM_ENABLE_BINDINGS=OFF -DLLVM_INCLUDE_BENCHMARKS=OFF -DLLVM_INCLUDE_EXAMPLES=OFF -DLLVM_INCLUDE_DOCS=OFF \
  -DLLVM_INCLUDE_TESTS=OFF
# The components of build.zig.
libs=$("$reference/llvm-config" --link-static --libnames core irreader aarch64 passes | sed 's/lib\([A-Za-z0-9]*\)\.a/\1/g')
# shellcheck disable=SC2086
nice -n "${ZLLVM_NICE:-10}" ninja -C "$build" -j "${ZLLVM_JOBS:-8}" $libs llvm-config
echo "$LLVM_SHA" > "$build/zllvm-stamp"
echo "built: $build"

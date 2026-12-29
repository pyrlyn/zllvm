#!/bin/sh
# Configure and build the pinned LLVM baseline (Release, AArch64 only, static, no assertions).
# toolchain/candidate.sh reuses it with ZLLVM_LLVM_SRC and ZLLVM_LLVM_BUILD set, so both builds share one configuration.
# Hermetic: no zlib/zstd/libxml2/libedit/z3 so the result does not depend on Homebrew state.
# ZLLVM_JOBS / ZLLVM_NICE bound the load; check contention before running.
# ZLLVM_ASSERTIONS=ON builds with assertions, for testing only: never measure such a build.
set -eu
. "$(dirname "$0")/env.sh"
[ -n "${ZLLVM_CANDIDATE:-}" ] || "$(dirname "$0")/fetch-llvm.sh"
free_gb=$(df -g "$ZLLVM_CACHE" | awk 'NR==2 {print $4}')
[ "$free_gb" -ge "${ZLLVM_MIN_FREE_GB:-12}" ] || { echo "error: only ${free_gb} GiB free; need ${ZLLVM_MIN_FREE_GB:-12}" >&2; exit 1; }
cmake -G Ninja -S "$ZLLVM_LLVM_SRC/llvm" -B "$ZLLVM_LLVM_BUILD" \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_C_COMPILER="$(xcrun -f clang)" \
  -DCMAKE_CXX_COMPILER="$(xcrun -f clang++)" \
  -DCMAKE_OSX_SYSROOT="$(xcrun --sdk macosx --show-sdk-path)" \
  -DPython3_EXECUTABLE="$(command -v python3)" \
  -DLLVM_ENABLE_PROJECTS="clang;lld" \
  -DLLVM_TARGETS_TO_BUILD=AArch64 \
  -DLLVM_ENABLE_ASSERTIONS="${ZLLVM_ASSERTIONS:-OFF}" \
  -DLLVM_ENABLE_ZLIB=OFF -DLLVM_ENABLE_ZSTD=OFF -DLLVM_ENABLE_LIBXML2=OFF -DLLVM_ENABLE_LIBEDIT=OFF \
  -DLLVM_ENABLE_Z3_SOLVER=OFF \
  -DLLVM_ENABLE_BINDINGS=OFF -DLLVM_INCLUDE_BENCHMARKS=OFF -DLLVM_INCLUDE_EXAMPLES=OFF -DLLVM_INCLUDE_DOCS=OFF \
  -DLLVM_PARALLEL_LINK_JOBS=2
# shellcheck disable=SC2086
nice -n "${ZLLVM_NICE:-10}" ninja -C "$ZLLVM_LLVM_BUILD" -j "${ZLLVM_JOBS:-8}" \
  ${ZLLVM_TARGETS:-llc opt clang lld llvm-as llvm-dis llvm-link llvm-objdump llvm-dwarfdump llvm-size llvm-nm FileCheck not count llvm-config llvm-readobj split-file}
echo "built: $ZLLVM_BIN"

/* Runtime kernel: driver for the BLAKE3 implementation that ships in the
   pinned LLVM tree (llvm/lib/Support/BLAKE3; real-world C with a NEON path). */
#include "../common.h"
#include "llvm-c/blake3.h"

int main(int argc, char **argv) {
  enum { N = 1 << 20 };
  static unsigned char buf[N]; unsigned char out[LLVM_BLAKE3_OUT_LEN]; uint64_t seed = zu(2);
  int rounds = 8 * zscale(argc, argv);
  for (int i = 0; i < N; i++) buf[i] = (unsigned char)zrand(&seed);
  for (int r = 0; r < rounds; r++) {
    llvm_blake3_hasher hasher;
    llvm_blake3_hasher_init(&hasher);
    llvm_blake3_hasher_update(&hasher, buf, (size_t)N - (size_t)(r % 1000));
    llvm_blake3_hasher_update(&hasher, out, r ? sizeof out : 0);
    llvm_blake3_hasher_finalize(&hasher, out, sizeof out);
    memcpy(buf + (r * 64) % (N - 64), out, sizeof out);
  }
  zout("blake3", zhash(out, sizeof out));
  return 0;
}

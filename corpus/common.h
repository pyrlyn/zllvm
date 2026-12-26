/* Shared helpers for the ZLLVM corpus programs. Every program prints
   "name hexvalue" lines; the smoke runner compares them with corpus/expect. */
#ifndef ZLLVM_CORPUS_COMMON_H
#define ZLLVM_CORPUS_COMMON_H
#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define ZNOINLINE __attribute__((noinline))

/* Values read through a volatile are opaque to the optimizer, so the tested
   operations reach instruction selection instead of being constant-folded. */
static volatile uint64_t z_zero;
static inline uint64_t zu(uint64_t x) { return x ^ z_zero; }
static inline int64_t zi(int64_t x) { return (int64_t)zu((uint64_t)x); }
static inline double zd(double x) { uint64_t u; memcpy(&u, &x, 8); u = zu(u); memcpy(&x, &u, 8); return x; }
static inline float zf(float x) { uint32_t u; memcpy(&u, &x, 4); u = (uint32_t)zu(u); memcpy(&x, &u, 4); return x; }

static inline uint64_t zmix(uint64_t h, uint64_t v) {
  h ^= v + 0x9e3779b97f4a7c15ull + (h << 6) + (h >> 2);
  return h * 0xff51afd7ed558ccdull;
}
/* NaN sign and payload are unspecified for arithmetic results: canonicalize. */
static inline uint64_t zdbits(double x) { uint64_t u; if (x != x) return 0x7ff8000000000000ull; memcpy(&u, &x, 8); return u; }
static inline uint64_t zfbits(float x) { uint32_t u; if (x != x) return 0x7fc00000u; memcpy(&u, &x, 4); return u; }
static inline uint64_t zrand(uint64_t *s) { /* splitmix64 */
  uint64_t z = (*s += 0x9e3779b97f4a7c15ull);
  z = (z ^ (z >> 30)) * 0xbf58476d1ce4e5b9ull;
  z = (z ^ (z >> 27)) * 0x94d049bb133111ebull;
  return z ^ (z >> 31);
}
static inline uint64_t zhash(const void *p, size_t n) {
  const unsigned char *b = (const unsigned char *)p; uint64_t h = 0xcbf29ce484222325ull;
  for (size_t i = 0; i < n; i++) h = (h ^ b[i]) * 0x100000001b3ull;
  return h;
}
static inline void zout(const char *name, uint64_t v) { printf("%s %016" PRIx64 "\n", name, v); }
static inline int zscale(int argc, char **argv) { int s = argc > 1 ? atoi(argv[1]) : 1; return s > 0 ? s : 1; }
#endif

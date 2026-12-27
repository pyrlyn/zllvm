/* Runtime kernel: byte-oriented LZ compressor and decompressor with a hash
   table match finder (loads, compares, unpredictable branches, copies). */
#include "../common.h"

enum { HASH_BITS = 15, MIN_MATCH = 4, MAX_MATCH = 255 + MIN_MATCH, MAX_DIST = 65535 };

/* Token stream: 0x00 len-1 <literals...> for 1..256 literals, or 0x01 len-MIN_MATCH dist_lo dist_hi. */
static size_t compress(const unsigned char *in, size_t n, unsigned char *out) {
  static int32_t table[1 << HASH_BITS]; size_t i = 0, o = 0, lit = 0;
  for (size_t k = 0; k < (size_t)1 << HASH_BITS; k++) table[k] = -1;
  while (i < n) {
    size_t best = 0, dist = 0;
    if (i + MIN_MATCH <= n) {
      uint32_t v; memcpy(&v, in + i, 4);
      uint32_t slot = (v * 2654435761u) >> (32 - HASH_BITS); int32_t cand = table[slot]; table[slot] = (int32_t)i;
      if (cand >= 0 && i - (size_t)cand <= MAX_DIST) {
        size_t len = 0, limit = n - i < MAX_MATCH ? n - i : MAX_MATCH;
        while (len < limit && in[(size_t)cand + len] == in[i + len]) len++;
        if (len >= MIN_MATCH) { best = len; dist = i - (size_t)cand; }
      }
    }
    if (best == 0) { lit++; i++; if (lit < 256 && i < n) continue; }
    if (lit) { out[o++] = 0; out[o++] = (unsigned char)(lit - 1); memcpy(out + o, in + i - lit, lit); o += lit; lit = 0; }
    if (best) { out[o++] = 1; out[o++] = (unsigned char)(best - MIN_MATCH); out[o++] = (unsigned char)dist; out[o++] = (unsigned char)(dist >> 8); i += best; }
  }
  return o;
}

static size_t decompress(const unsigned char *in, size_t n, unsigned char *out) {
  size_t i = 0, o = 0;
  while (i < n) {
    if (in[i] == 0) { size_t len = (size_t)in[i + 1] + 1; memcpy(out + o, in + i + 2, len); o += len; i += 2 + len; }
    else { size_t len = (size_t)in[i + 1] + MIN_MATCH, dist = (size_t)in[i + 2] | (size_t)in[i + 3] << 8;
           for (size_t k = 0; k < len; k++) out[o + k] = out[o + k - dist];   /* may overlap */
           o += len; i += 4; }
  }
  return o;
}

int main(int argc, char **argv) {
  static const char *const words[] = {"compile", "link", "register", "allocate", "select", "schedule", "branch", "vector", "lower",
                                      "emit", "object", "symbol", "relocation", "frame", "stack", "debug", "inline", "loop"};
  size_t n = (size_t)(1 << 19) * (size_t)zscale(argc, argv), len = 0; uint64_t seed = zu(9);
  unsigned char *src = malloc(n + 16), *packed = malloc(n + n / 128 + 64), *back = malloc(n + 16);
  if (!src || !packed || !back) return 1;
  while (len < n) {   /* word soup with occasional noise: compressible but not trivially */
    uint64_t r = zrand(&seed); const char *w = words[r % 18]; size_t wl = strlen(w);
    if ((r >> 8) % 7 == 0) { src[len++] = (unsigned char)(r >> 16); continue; }
    if (len + wl + 1 > n) wl = n - len - 1;
    memcpy(src + len, w, wl); len += wl; src[len++] = ' ';
  }
  size_t packed_len = compress(src, n, packed), back_len = decompress(packed, packed_len, back);
  zout("packed_len", packed_len); zout("packed_hash", zhash(packed, packed_len));
  zout("roundtrip", (uint64_t)(back_len == n && memcmp(src, back, n) == 0));
  free(src); free(packed); free(back);
  return 0;
}

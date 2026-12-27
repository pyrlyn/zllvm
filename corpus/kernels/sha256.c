/* Runtime kernel: SHA-256 written from the FIPS 180-4 description (rotates, 32-bit adds). */
#include "../common.h"

static const uint32_t K[64] = {
  0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5, 0xd807aa98, 0x12835b01, 0x243185be,
  0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa,
  0x5cb0a9dc, 0x76f988da, 0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967, 0x27b70a85,
  0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3,
  0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070, 0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f,
  0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2};

static inline uint32_t ror(uint32_t x, int n) { return (x >> n) | (x << (32 - n)); }

static void compress(uint32_t s[8], const unsigned char *p) {
  uint32_t w[64], a = s[0], b = s[1], c = s[2], d = s[3], e = s[4], f = s[5], g = s[6], h = s[7];
  for (int i = 0; i < 16; i++) w[i] = (uint32_t)p[4 * i] << 24 | (uint32_t)p[4 * i + 1] << 16 | (uint32_t)p[4 * i + 2] << 8 | p[4 * i + 3];
  for (int i = 16; i < 64; i++) {
    uint32_t s0 = ror(w[i - 15], 7) ^ ror(w[i - 15], 18) ^ (w[i - 15] >> 3), s1 = ror(w[i - 2], 17) ^ ror(w[i - 2], 19) ^ (w[i - 2] >> 10);
    w[i] = w[i - 16] + s0 + w[i - 7] + s1;
  }
  for (int i = 0; i < 64; i++) {
    uint32_t t1 = h + (ror(e, 6) ^ ror(e, 11) ^ ror(e, 25)) + ((e & f) ^ (~e & g)) + K[i] + w[i];
    uint32_t t2 = (ror(a, 2) ^ ror(a, 13) ^ ror(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
    h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
  }
  s[0] += a; s[1] += b; s[2] += c; s[3] += d; s[4] += e; s[5] += f; s[6] += g; s[7] += h;
}

static void sha256(const unsigned char *data, size_t len, unsigned char out[32]) {
  uint32_t s[8] = {0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19};
  unsigned char tail[128]; size_t full = len / 64 * 64, rem = len - full, pad = rem < 56 ? 64 : 128; uint64_t bits = (uint64_t)len * 8;
  for (size_t i = 0; i < full; i += 64) compress(s, data + i);
  memset(tail, 0, sizeof tail); memcpy(tail, data + full, rem); tail[rem] = 0x80;
  for (int i = 0; i < 8; i++) tail[pad - 1 - (size_t)i] = (unsigned char)(bits >> (8 * i));
  for (size_t i = 0; i < pad; i += 64) compress(s, tail + i);
  for (int i = 0; i < 8; i++) { out[4 * i] = (unsigned char)(s[i] >> 24); out[4 * i + 1] = (unsigned char)(s[i] >> 16); out[4 * i + 2] = (unsigned char)(s[i] >> 8); out[4 * i + 3] = (unsigned char)s[i]; }
}

int main(int argc, char **argv) {
  enum { N = 1 << 18 };
  static unsigned char buf[N]; unsigned char digest[32]; uint64_t seed = zu(1);
  int rounds = 4 * zscale(argc, argv);
  sha256((const unsigned char *)"abc", 3, digest);
  zout("abc_prefix", (uint64_t)digest[0] << 24 | (uint64_t)digest[1] << 16 | (uint64_t)digest[2] << 8 | digest[3]);   /* ba7816bf */
  for (int i = 0; i < N; i++) buf[i] = (unsigned char)zrand(&seed);
  for (int r = 0; r < rounds; r++) {
    sha256(buf, (size_t)N - (size_t)(r % 70), digest);   /* varying tail lengths */
    memcpy(buf + (r * 32) % (N - 32), digest, 32);
  }
  zout("digest", zhash(digest, 32));
  return 0;
}

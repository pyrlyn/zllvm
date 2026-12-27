/* Vectors: generic vector types (including wider-than-register ones that need
   splitting), NEON intrinsics, and loops that vectorize at -O2 but must match
   the scalar -O0 result bit for bit. */
#include "../common.h"
#include <arm_neon.h>

typedef int32_t v4i __attribute__((vector_size(16)));
typedef uint32_t v4u __attribute__((vector_size(16)));
typedef uint8_t v16b __attribute__((vector_size(16)));
typedef uint64_t v8q __attribute__((vector_size(64)));    /* four registers wide */
typedef double v4d __attribute__((vector_size(32)));
typedef float v4f __attribute__((vector_size(16)));

ZNOINLINE static uint64_t generic(uint64_t r, uint64_t q) {
  uint64_t h = 0;
  v4u a = {(uint32_t)r, (uint32_t)(r >> 32), (uint32_t)q, (uint32_t)(q >> 32)}, b = {3, 0xfffffffbu, (uint32_t)(r >> 7), 1u << 20};
  v4u sh = {1, 5, 9, 31}, c = a + b * a - (a ^ b), d = (a << sh) | (v4u)((v4i)a >> (v4i)sh);
  v4u gt = (v4u)((v4i)a > (v4i)b), m = gt & c, e = (gt & c) | (~gt & d), f = __builtin_shufflevector(c, d, 7, 0, 5, 2);
  h = zmix(h, zhash(&c, sizeof c)); h = zmix(h, zhash(&d, sizeof d)); h = zmix(h, zhash(&m, sizeof m));
  h = zmix(h, zhash(&e, sizeof e)); h = zmix(h, zhash(&f, sizeof f));
  v16b bytes; for (int i = 0; i < 16; i++) bytes[i] = (uint8_t)(r >> (i * 4));
  v16b rev = __builtin_shufflevector(bytes, bytes, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0), bsum = bytes + rev * (v16b){3, 3, 3, 3, 3, 3, 3, 3, 5, 5, 5, 5, 5, 5, 5, 5};
  h = zmix(h, zhash(&bsum, sizeof bsum));
  v8q w; for (int i = 0; i < 8; i++) w[i] = r * (uint64_t)(i + 1) + q;
  v8q w2 = w * w + (w >> 3) - (w << 11), wgt = (v8q)(w > w2), wsel = (wgt & w) | (~wgt & w2);
  h = zmix(h, zhash(&w2, sizeof w2)); h = zmix(h, zhash(&wsel, sizeof wsel));
  v4d dv = {(double)(int32_t)r, (double)(int32_t)q * 0.5, 1.0 / 3.0, -2.0}, dv2 = dv * dv - dv / (v4d){3.0, 7.0, 9.0, 11.0};
  v4f fv = __builtin_convertvector((v4i)a, v4f), fv2 = fv * (v4f){0.5f, 0.25f, 2.0f, -1.0f} + fv;
  v4i back = __builtin_convertvector(__builtin_convertvector((v4i)(b & 0xffffff), v4f) * (v4f){1.5f, -2.5f, 0.5f, 1.0f}, v4i);
  for (int i = 0; i < 4; i++) { h = zmix(h, zdbits(dv2[i])); h = zmix(h, zfbits(fv2[i])); }
  h = zmix(h, zhash(&back, sizeof back));
  return h;
}

ZNOINLINE static uint64_t neon(uint64_t r, uint64_t q) {
  uint64_t h = 0; uint8_t raw[16]; memcpy(raw, &r, 8); memcpy(raw + 8, &q, 8);
  uint8x16_t b = vld1q_u8(raw), sat = vqaddq_u8(b, vdupq_n_u8(200)), cnt = vcntq_u8(b), rv = vrev64q_u8(b);
  uint8x16_t tbl = vqtbl1q_u8(b, vandq_u8(rv, vdupq_n_u8(31)));   /* out-of-range indices give zero */
  uint32x4_t u = vreinterpretq_u32_u8(b), mla = vmlaq_u32(u, u, vdupq_n_u32(2654435761u));
  uint64x2_t wide = vmull_u32(vget_low_u32(u), vget_high_u32(u)), pad = vpaddlq_u32(mla);
  int16x8_t s16 = vreinterpretq_s16_u8(b), qd = vqdmulhq_s16(s16, vdupq_n_s16(12345)), ab = vabdq_s16(s16, qd);
  float64x2_t fd = vcvtq_f64_s64(vreinterpretq_s64_u8(b)), fm = vfmaq_f64(fd, fd, vdupq_n_f64(0.5));
  float32x4_t ff = vcvtq_f32_s32(vreinterpretq_s32_u8(b)), fr = vrndnq_f32(vmulq_f32(ff, vdupq_n_f32(0.001f)));
  uint8_t out[16];
  vst1q_u8(out, veorq_u8(veorq_u8(sat, cnt), tbl)); h = zmix(h, zhash(out, 16));
  h = zmix(h, vgetq_lane_u64(wide, 0) ^ vgetq_lane_u64(wide, 1)); h = zmix(h, vgetq_lane_u64(pad, 0) + vgetq_lane_u64(pad, 1));
  h = zmix(h, (uint64_t)vmaxvq_u8(b) | (uint64_t)vminvq_u8(b) << 8 | (uint64_t)vaddvq_u32(mla) << 16);
  h = zmix(h, (uint64_t)(uint16_t)vaddvq_s16(ab)); h = zmix(h, zdbits(vgetq_lane_f64(fm, 0)) ^ zdbits(vgetq_lane_f64(fm, 1)));
  h = zmix(h, zfbits(vgetq_lane_f32(fr, 1)) ^ (uint64_t)zfbits(vgetq_lane_f32(fr, 2)) << 32);
  return h;
}

/* Scalar loops: integer results are exact, and the floating-point sum keeps
   source order because fast-math is off. */
ZNOINLINE static uint64_t loops(uint64_t seed, int n) {
  enum { N = 1024 };
  static uint32_t a[N], b[N]; static uint8_t bytes[N]; static double d[N]; static float f[N]; static int16_t s[N];
  uint64_t h = 0;
  for (int rep = 0; rep < n; rep++) {
    for (int i = 0; i < N; i++) {
      uint64_t r = zrand(&seed);
      a[i] = (uint32_t)r; b[i] = (uint32_t)(r >> 32); bytes[i] = (uint8_t)(r >> 13); s[i] = (int16_t)(r >> 20);
      d[i] = (double)(int32_t)r / 4096.0; f[i] = (float)(int16_t)(r >> 40) * 0.125f;
    }
    uint32_t dot = 0, mx = 0; uint64_t bsum = 0; uint32_t ssum = 0; double dsum = 0.0; float fsum = 0.0f; unsigned cnt = 0;
    for (int i = 0; i < N; i++) dot += a[i] * b[i];
    for (int i = 0; i < N; i++) mx = a[i] > mx ? a[i] : mx;
    for (int i = 0; i < N; i++) bsum += bytes[i];
    for (int i = 0; i < N; i++) ssum += (uint32_t)(s[i] * s[i]) >> 4;
    for (int i = 0; i < N; i++) dsum += d[i] * 1.5;
    for (int i = 0; i < N; i++) fsum += f[i] * f[i];
    for (int i = 0; i < N; i++) cnt += (a[i] & 0x80) != 0 && b[i] > a[i];
    for (int i = 0; i < N; i++) a[i] = (a[i] << 3) ^ (b[i] >> 5) ^ bytes[i];              /* map */
    for (int i = 1; i < N; i++) b[i] += b[i - 1];                                         /* loop-carried: not vectorizable */
    for (int i = 0; i < N - 4; i++) bytes[i] = (uint8_t)(bytes[i + 4] + (bytes[i] >> 1)); /* forward overlap */
    h = zmix(h, dot ^ (uint64_t)mx << 32); h = zmix(h, bsum + ssum); h = zmix(h, zdbits(dsum)); h = zmix(h, zfbits(fsum) + cnt);
    h = zmix(h, zhash(a, sizeof a) ^ zhash(b, sizeof b) ^ zhash(bytes, sizeof bytes));
  }
  return h;
}

int main(int argc, char **argv) {
  int n = 200 * zscale(argc, argv);
  uint64_t seed = zu(17), hg = 0, hn = 0;
  for (int i = 0; i < n; i++) {
    uint64_t r = zrand(&seed), q = zrand(&seed);
    hg = zmix(hg, generic(r, q)); hn = zmix(hn, neon(r, q));
  }
  zout("generic", hg); zout("neon", hn); zout("loops", loops(zu(4), n / 20 + 1));
  return 0;
}

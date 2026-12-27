#include "abi.h"
#include <complex.h>

static uint64_t mf(uint64_t h, float f) { return zmix(h, zfbits(f)); }
static uint64_t md(uint64_t h, double d) { return zmix(h, zdbits(d)); }
static uint64_t mi(uint64_t h, int64_t i) { return zmix(h, (uint64_t)i); }
static uint64_t mw(uint64_t h, unsigned __int128 w) { return zmix(zmix(h, (uint64_t)(w >> 64)), (uint64_t)w); }

uint64_t abi_ints(int8_t a0, int16_t a1, int32_t a2, int64_t a3, uint8_t a4, uint16_t a5, uint32_t a6, uint64_t a7,
                  int8_t s0, int16_t s1, int8_t s2, int32_t s3, int64_t s4, uint8_t s5) {
  uint64_t h = 1;
  h = mi(h, a0); h = mi(h, a1); h = mi(h, a2); h = mi(h, a3); h = mi(h, a4); h = mi(h, a5); h = mi(h, a6); h = zmix(h, a7);
  h = mi(h, s0); h = mi(h, s1); h = mi(h, s2); h = mi(h, s3); h = mi(h, s4); h = mi(h, s5);
  return h;
}

uint64_t abi_fps(double d0, float f1, double d2, float f3, double d4, float f5, double d6, float f7,
                 float s0, double s1, float s2, float s3) {
  uint64_t h = 2;
  h = md(h, d0); h = mf(h, f1); h = md(h, d2); h = mf(h, f3); h = md(h, d4); h = mf(h, f5); h = md(h, d6); h = mf(h, f7);
  h = mf(h, s0); h = md(h, s1); h = mf(h, s2); h = mf(h, s3);
  return h;
}

uint64_t abi_mixed(int32_t i0, double d0, int64_t i1, float f0, S8 s8, HF3 hf, S16 s16, int8_t c, HD4 hd, S24 s24,
                   SCD scd, uint16_t u, SMIX m, S3 s3) {
  uint64_t h = 3;
  h = mi(h, i0); h = md(h, d0); h = mi(h, i1); h = mf(h, f0); h = mi(h, s8.a); h = mi(h, s8.b);
  h = mf(h, hf.x); h = mf(h, hf.y); h = mf(h, hf.z); h = mi(h, s16.a); h = mi(h, s16.b); h = mi(h, c);
  h = md(h, hd.a); h = md(h, hd.b); h = md(h, hd.c); h = md(h, hd.d); h = mi(h, s24.a); h = mi(h, s24.b); h = mi(h, s24.c);
  h = mi(h, scd.c); h = md(h, scd.d); h = mi(h, u); h = mi(h, m.a); h = mi(h, m.b); h = mi(h, m.c); h = mi(h, m.d);
  h = mi(h, s3.a); h = mi(h, s3.b); h = mi(h, s3.c);
  return h;
}

uint64_t abi_gpr_exhaust(int64_t a0, int64_t a1, int64_t a2, int64_t a3, int64_t a4, int64_t a5, int64_t a6,
                         S16 on_stack, int64_t after, S8 s8, int8_t tail) {
  uint64_t h = 4;
  h = mi(h, a0); h = mi(h, a1); h = mi(h, a2); h = mi(h, a3); h = mi(h, a4); h = mi(h, a5); h = mi(h, a6);
  h = mi(h, on_stack.a); h = mi(h, on_stack.b); h = mi(h, after); h = mi(h, s8.a); h = mi(h, s8.b); h = mi(h, tail);
  return h;
}

uint64_t abi_fpr_exhaust(double d0, double d1, double d2, double d3, double d4, double d5, HF3 on_stack, double after,
                         float f, HD4 hd) {
  uint64_t h = 5;
  h = md(h, d0); h = md(h, d1); h = md(h, d2); h = md(h, d3); h = md(h, d4); h = md(h, d5);
  h = mf(h, on_stack.x); h = mf(h, on_stack.y); h = mf(h, on_stack.z); h = md(h, after); h = mf(h, f);
  h = md(h, hd.a); h = md(h, hd.b); h = md(h, hd.c); h = md(h, hd.d);
  return h;
}

uint64_t abi_wide(int32_t pad, __int128 v, S128 s, unsigned __int128 u, V4I vi, V2D vd, _Complex double z, _Complex float zf) {
  uint64_t h = 6;
  h = mi(h, pad); h = mw(h, (unsigned __int128)v); h = mw(h, (unsigned __int128)s.v); h = mi(h, s.t); h = mw(h, u);
  for (int i = 0; i < 4; i++) h = mi(h, vi[i]);
  h = md(h, vd[0]); h = md(h, vd[1]); h = md(h, creal(z)); h = md(h, cimag(z)); h = mf(h, crealf(zf)); h = mf(h, cimagf(zf));
  return h;
}

S8 ret_s8(int32_t x) { S8 r = {x, ~x}; return r; }
S16 ret_s16(int64_t x) { S16 r = {x, x ^ 0x5555}; return r; }
S24 ret_s24(int64_t x) { S24 r = {x, (int64_t)((uint64_t)x + 1), (int64_t)((uint64_t)x + 2)}; return r; }
SCD ret_scd(double x) { SCD r = {(char)(int64_t)x, x * 0.5}; return r; }
S3 ret_s3(int x) { S3 r = {(char)x, (char)(x >> 8), (char)(x >> 16)}; return r; }
HF3 ret_hf3(float x) { HF3 r = {x, x * 2.0f, -x}; return r; }
HD4 ret_hd4(double x) { HD4 r = {x, x + 0.25, x * 4.0, -x}; return r; }
F5 ret_f5(float x) { F5 r = {{x, x + 1.0f, x + 2.0f, x + 3.0f, x + 4.0f}}; return r; }
SBIG ret_big(int x) { SBIG r; for (int i = 0; i < 100; i++) r.bytes[i] = (unsigned char)(x + i * 7); return r; }
S128 ret_s128(int32_t t, __int128 v) { S128 r = {(__int128)((unsigned __int128)v * 3), (int32_t)((uint32_t)t + 1)}; return r; }
__int128 ret_i128(int64_t hi, uint64_t lo) { return (__int128)(((unsigned __int128)(uint64_t)hi << 64) | lo); }
V4I ret_v4i(V4I a, V4I b) { return (V4I)((V4U)a * (V4U)b - (V4U)(a ^ b)); }
V2D ret_v2d(V2D a, double b) { V2D r = {a[1] * b, a[0] - b}; return r; }
_Complex double ret_cplx(_Complex double a, _Complex float b) { return a * 2.0 + (_Complex double)b; }
bool ret_bool(int64_t x) { return (x & 0x100) != 0; }
int8_t ret_i8(int64_t x) { return (int8_t)(uint8_t)x; }
uint16_t ret_u16(int64_t x) { return (uint16_t)((uint64_t)x * 3); }
float ret_float(double x) { return (float)(x * 0.125); }

static uint64_t va_walk(const char *fmt, va_list ap) {
  uint64_t h = 7;
  for (; *fmt; fmt++) {
    switch (*fmt) {
    case 'i': h = mi(h, va_arg(ap, int)); break;
    case 'l': h = mi(h, va_arg(ap, int64_t)); break;
    case 'd': h = md(h, va_arg(ap, double)); break;
    case 's': { S16 s = va_arg(ap, S16); h = mi(h, s.a); h = mi(h, s.b); break; }
    case 'h': { HF3 f = va_arg(ap, HF3); h = mf(h, f.x); h = mf(h, f.y); h = mf(h, f.z); break; }
    case 'b': { S24 b = va_arg(ap, S24); h = mi(h, b.a); h = mi(h, b.b); h = mi(h, b.c); break; }
    case 'p': h = mi(h, *va_arg(ap, int64_t *)); break;
    case 'w': h = mw(h, (unsigned __int128)va_arg(ap, __int128)); break;
    default: h = zmix(h, 0xbad); break;
    }
  }
  return h;
}

uint64_t abi_va(const char *fmt, ...) {
  va_list ap, ap2;
  va_start(ap, fmt);
  va_copy(ap2, ap);
  uint64_t h = va_walk(fmt, ap);
  h = zmix(h, va_walk(fmt, ap2));   /* a copied list must replay the same arguments */
  va_end(ap2);
  va_end(ap);
  return h;
}

uint64_t abi_callback(abi_cb cb, uint64_t seed) {
  uint64_t h = 8;
  for (int i = 0; i < 4; i++) {
    S16 s = {(int64_t)(seed + (uint64_t)i), (int64_t)(seed * 3)};
    HF3 f = {(float)i, (float)(seed & 255), -1.5f};
    S24 b = {(int64_t)seed, i, -(int64_t)i};
    h = zmix(h, cb(s, f, (int8_t)(seed >> i), (double)i * 0.5, b));
  }
  return h;
}

uint64_t abi_frames(int depth, uint64_t x) {
  _Alignas(64) volatile unsigned char big[64];
  size_t n = (size_t)(x & 255) + 1;
  volatile unsigned char *dyn = (volatile unsigned char *)__builtin_alloca(n);
  uint64_t ok = (((uintptr_t)big & 63) == 0) && (((uintptr_t)__builtin_frame_address(0) & 15) == 0);
  dyn[0] = (unsigned char)x; dyn[n - 1] = (unsigned char)depth; big[0] = 1; big[63] = 2;
  /* Outgoing stack arguments below a dynamic allocation. */
  uint64_t r = abi_ints((int8_t)x, (int16_t)x, (int32_t)x, (int64_t)x, (uint8_t)depth, 6, 7, x, -1, -2, -3, depth, -5, 250);
  if (depth > 0) r += abi_frames(depth - 1, x * 31 + r);
  return r * 2 + ok + dyn[0] + dyn[n - 1] + big[63] + big[0];
}

uint64_t abi_bigframe(uint64_t x) {
  volatile unsigned char buf[70000];   /* frame offsets beyond the immediate ranges */
  buf[0] = (unsigned char)x; buf[69999] = (unsigned char)(x >> 8); buf[35000] = 3;
  return zmix(x, (uint64_t)(buf[0] + buf[69999] * 256 + buf[35000]));
}

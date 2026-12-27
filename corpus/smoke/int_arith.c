/* Integer semantics: division, shifts, bit builtins, overflow, 128-bit, compares. */
#include "../common.h"

ZNOINLINE static uint64_t div_ops(int64_t a, int64_t b) {
  uint64_t h = 1, ua = (uint64_t)a, ub = (uint64_t)b;
  int32_t a32 = (int32_t)a, b32 = (int32_t)b;
  uint32_t ua32 = (uint32_t)a, ub32 = (uint32_t)b;
  if (b != 0 && !(a == INT64_MIN && b == -1)) { h = zmix(h, (uint64_t)(a / b)); h = zmix(h, (uint64_t)(a % b)); }
  if (ub != 0) { h = zmix(h, ua / ub); h = zmix(h, ua % ub); }
  if (b32 != 0 && !(a32 == INT32_MIN && b32 == -1)) { h = zmix(h, (uint64_t)(a32 / b32)); h = zmix(h, (uint64_t)(a32 % b32)); }
  if (ub32 != 0) { h = zmix(h, ua32 / ub32); h = zmix(h, ua32 % ub32); }
  /* Division by constants: magic-number multiply and shift paths. */
  h = zmix(h, (uint64_t)(a / 3)); h = zmix(h, (uint64_t)(a % 7)); h = zmix(h, (uint64_t)(a / -5));
  h = zmix(h, (uint64_t)(a / 1000000007)); h = zmix(h, (uint64_t)(a / 4096)); h = zmix(h, (uint64_t)(a % 1024));
  h = zmix(h, ua / 10); h = zmix(h, ua % 255); h = zmix(h, ua / 0xffffffffull);
  h = zmix(h, (uint64_t)(a32 / 10)); h = zmix(h, (uint64_t)(a32 % 10)); h = zmix(h, ua32 / 641u); h = zmix(h, ua32 % 65537u);
  return h;
}

ZNOINLINE static uint64_t shift_ops(uint64_t x, unsigned s) {
  uint64_t h = 2; unsigned s6 = s & 63, s5 = s & 31;
  uint32_t x32 = (uint32_t)x; int64_t sx = (int64_t)x; int32_t sx32 = (int32_t)x;
  h = zmix(h, x << s6); h = zmix(h, x >> s6); h = zmix(h, (uint64_t)(sx >> s6));
  h = zmix(h, (uint32_t)(x32 << s5)); h = zmix(h, x32 >> s5); h = zmix(h, (uint64_t)(sx32 >> s5));
  h = zmix(h, (x << s6) | (x >> ((64 - s6) & 63)));                    /* rotate left */
  h = zmix(h, (uint32_t)((x32 >> s5) | (x32 << ((32 - s5) & 31))));    /* rotate right, 32-bit */
  h = zmix(h, (x >> 13) & 0x1ff);                                      /* unsigned bitfield extract */
  h = zmix(h, (uint64_t)(((int64_t)(x << 20)) >> 47));                 /* signed bitfield extract */
  h = zmix(h, (x & ~(0xffull << 24)) | ((uint64_t)(s & 0xff) << 24));  /* bitfield insert */
  h = zmix(h, (uint64_t)(int8_t)x); h = zmix(h, (uint64_t)(int16_t)x); h = zmix(h, (uint64_t)(int32_t)x);
  h = zmix(h, (uint8_t)x); h = zmix(h, (uint16_t)x);
  return h;
}

ZNOINLINE static uint64_t bit_ops(uint64_t x) {
  uint64_t h = 3; uint32_t x32 = (uint32_t)x;
  h = zmix(h, (uint64_t)__builtin_clzll(x | 1)); h = zmix(h, (uint64_t)__builtin_ctzll(x | (1ull << 63)));
  h = zmix(h, (uint64_t)__builtin_clz(x32 | 1)); h = zmix(h, (uint64_t)__builtin_ctz(x32 | 0x80000000u));
  h = zmix(h, (uint64_t)__builtin_popcountll(x)); h = zmix(h, (uint64_t)__builtin_popcount(x32));
  h = zmix(h, (uint64_t)__builtin_parityll(x));
  h = zmix(h, __builtin_bswap64(x)); h = zmix(h, __builtin_bswap32(x32)); h = zmix(h, __builtin_bswap16((uint16_t)x));
  h = zmix(h, __builtin_bitreverse64(x)); h = zmix(h, __builtin_bitreverse32(x32));
  h = zmix(h, x & (x - 1)); h = zmix(h, x & (0 - x)); h = zmix(h, x ^ (x >> 1)); h = zmix(h, ~x | (x << 3)); h = zmix(h, x & ~(x >> 5));
  return h;
}

ZNOINLINE static uint64_t wide_ops(uint64_t a, uint64_t b) {
  uint64_t h = 4, ru; int64_t sa = (int64_t)a, sb = (int64_t)b, r64; int32_t r32;
  h = zmix(h, (uint64_t)__builtin_add_overflow(sa, sb, &r64)); h = zmix(h, (uint64_t)r64);
  h = zmix(h, (uint64_t)__builtin_sub_overflow(sa, sb, &r64)); h = zmix(h, (uint64_t)r64);
  h = zmix(h, (uint64_t)__builtin_mul_overflow(sa, sb, &r64)); h = zmix(h, (uint64_t)r64);
  h = zmix(h, (uint64_t)__builtin_add_overflow((int32_t)a, (int32_t)b, &r32)); h = zmix(h, (uint64_t)r32);
  h = zmix(h, (uint64_t)__builtin_mul_overflow((int32_t)a, (int32_t)b, &r32)); h = zmix(h, (uint64_t)r32);
  h = zmix(h, (uint64_t)__builtin_add_overflow(a, b, &ru)); h = zmix(h, ru);
  h = zmix(h, (uint64_t)__builtin_mul_overflow(a, b, &ru)); h = zmix(h, ru);
  unsigned __int128 w = (unsigned __int128)a * b;
  h = zmix(h, (uint64_t)(w >> 64)); h = zmix(h, (uint64_t)w);
  __int128 sw = (__int128)sa * sb;
  h = zmix(h, (uint64_t)(sw >> 64)); h = zmix(h, (uint64_t)(sw >> (b & 127)));
  unsigned __int128 n = ((unsigned __int128)a << 64) | b, d = (unsigned __int128)(b | 1) << (a & 31);
  h = zmix(h, (uint64_t)(n / d)); h = zmix(h, (uint64_t)((n / d) >> 64)); h = zmix(h, (uint64_t)(n % d));
  h = zmix(h, (uint64_t)((n + d) >> 64)); h = zmix(h, (uint64_t)((n - d) >> 61));
  return h;
}

ZNOINLINE static uint64_t cmp_ops(int64_t a, int64_t b) {
  uint64_t h = 5, ua = (uint64_t)a, ub = (uint64_t)b; int32_t a32 = (int32_t)a, b32 = (int32_t)b;
  h = zmix(h, (uint64_t)((a < b) | ((a <= b) << 1) | ((a > b) << 2) | ((a >= b) << 3) | ((a == b) << 4) | ((a != b) << 5)));
  h = zmix(h, (uint64_t)((ua < ub) | ((ua <= ub) << 1) | ((ua > ub) << 2) | ((ua >= ub) << 3)));
  h = zmix(h, (uint64_t)((a32 < b32) | (((uint32_t)a32 < (uint32_t)b32) << 1) | (((int8_t)a < (int8_t)b) << 2) | (((uint16_t)a < (uint16_t)b) << 3)));
  h = zmix(h, (uint64_t)(a < b ? a : b)); h = zmix(h, ua > ub ? ua : ub);
  h = zmix(h, a < 0 ? 0 - ua : ua);                                     /* abs without overflow */
  h = zmix(h, (uint64_t)(a32 > 100 ? 100 : a32 < -100 ? -100 : a32));   /* clamp */
  h = zmix(h, (a & 1) ? ua + 1 : ub - 1);                               /* conditional increment */
  h = zmix(h, (uint64_t)((a > 0) - (a < 0)));                           /* sign */
  h = zmix(h, (a == 0 || b == 0) ? 7 : (a < 0 && b < 0) ? 11 : 13);     /* compare chains */
  uint64_t sat = ua + ub; if (sat < ua) sat = UINT64_MAX; h = zmix(h, sat);
  return h;
}

static uint64_t hd, hs, hb, hw, hc;
static void feed(uint64_t a, uint64_t b) {
  hd = zmix(hd, div_ops((int64_t)a, (int64_t)b));
  hs = zmix(hs, shift_ops(a, (unsigned)b));
  hb = zmix(hb, bit_ops(a ^ b));
  hw = zmix(hw, wide_ops(a, b));
  hc = zmix(hc, cmp_ops((int64_t)a, (int64_t)b));
}

int main(int argc, char **argv) {
  static const uint64_t edges[] = {0, 1, 2, 3, 7, 63, 64, 255, 256, 0x7fff, 0x8000, 0xffff, 0x7fffffff, 0x80000000ull,
    0xffffffffull, 0x100000000ull, 0x7fffffffffffffffull, 0x8000000000000000ull, 0xffffffffffffffffull,
    0xfffffffffffffffeull, 0x5555555555555555ull, 0xaaaaaaaaaaaaaaaaull};
  enum { NE = sizeof edges / sizeof edges[0] };
  int n = 2000 * zscale(argc, argv);
  uint64_t seed = zu(42);
  for (int i = 0; i < NE; i++)
    for (int j = 0; j < NE; j++) feed(zu(edges[i]), zu(edges[j]));
  for (int i = 0; i < n; i++) {
    uint64_t a = zrand(&seed), b = zrand(&seed);
    if (i & 1) b >>= a & 63;   /* small divisors and mixed magnitudes */
    if (i & 2) a >>= b & 63;
    feed(a, b);
  }
  zout("div", hd); zout("shift", hs); zout("bits", hb); zout("wide", hw); zout("cmp", hc);
  return 0;
}

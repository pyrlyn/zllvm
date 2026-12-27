/* Floating-point semantics: IEEE arithmetic, exactly rounded library ops,
   compares with NaN, conversions. Built with -ffp-contract=off, so fused
   multiply-add happens only where fma() is called explicitly. */
#include "../common.h"
#include <float.h>
#include <math.h>

ZNOINLINE static uint64_t d_ops(double a, double b) {
  uint64_t h = 1;
  h = zmix(h, zdbits(a + b)); h = zmix(h, zdbits(a - b)); h = zmix(h, zdbits(a * b)); h = zmix(h, zdbits(a / b));
  h = zmix(h, zdbits(-a)); h = zmix(h, zdbits(fabs(b))); h = zmix(h, zdbits(copysign(a, b)));
  h = zmix(h, zdbits(sqrt(fabs(a)))); h = zmix(h, zdbits(fma(a, b, a)));
  h = zmix(h, zdbits(floor(a))); h = zmix(h, zdbits(ceil(a))); h = zmix(h, zdbits(trunc(a)));
  h = zmix(h, zdbits(rint(a))); h = zmix(h, zdbits(round(a)));
  h = zmix(h, (uint64_t)((a < b) | ((a <= b) << 1) | ((a > b) << 2) | ((a >= b) << 3) | ((a == b) << 4) | ((a != b) << 5) |
                         ((a != a) << 6) | (isinf(b) ? 128 : 0) | (isless(a, b) ? 256 : 0) | (isunordered(a, b) ? 512 : 0)));
  h = zmix(h, zdbits(a < b ? a : b));
  h = zmix(h, zdbits(a * b + a));          /* must stay unfused */
  if (!(fabs(a) > FLT_MAX)) h = zmix(h, zfbits((float)a));
  return h;
}

ZNOINLINE static uint64_t f_ops(float a, float b) {
  uint64_t h = 2;
  h = zmix(h, zfbits(a + b)); h = zmix(h, zfbits(a - b)); h = zmix(h, zfbits(a * b)); h = zmix(h, zfbits(a / b));
  h = zmix(h, zfbits(sqrtf(fabsf(a)))); h = zmix(h, zfbits(fmaf(a, b, b))); h = zmix(h, zfbits(-b));
  h = zmix(h, zfbits(floorf(a))); h = zmix(h, zfbits(rintf(b))); h = zmix(h, zdbits((double)a * (double)b));
  h = zmix(h, (uint64_t)((a < b) | ((a == b) << 1) | ((a >= b) << 2) | ((b != b) << 3)));
  if (a > -2147483000.0f && a < 2147483000.0f) h = zmix(h, (uint64_t)(int32_t)a);
  if (b > -1.0f && b < 4294967000.0f) h = zmix(h, (uint64_t)(uint32_t)b);
  return h;
}

ZNOINLINE static uint64_t conv_ops(double a, int64_t i) {
  uint64_t h = 3;
  h = zmix(h, zfbits((float)i)); h = zmix(h, zdbits((double)i));
  h = zmix(h, zdbits((double)(uint64_t)i)); h = zmix(h, zfbits((float)(uint64_t)i));
  h = zmix(h, zdbits((double)(int32_t)i)); h = zmix(h, zfbits((float)(uint32_t)i));
  h = zmix(h, zdbits((double)(int8_t)i)); h = zmix(h, zfbits((float)(uint16_t)i));
  if (a > -9.2e18 && a < 9.2e18) { h = zmix(h, (uint64_t)(int64_t)a); h = zmix(h, (uint64_t)llrint(a)); }
  if (a > -1.0 && a < 1.8e19) h = zmix(h, (uint64_t)a);
  if (a > -2147483648.5 && a < 2147483647.5) h = zmix(h, (uint64_t)(int32_t)a);
  if (a > -1.0 && a < 4294967295.5) h = zmix(h, (uint64_t)(uint32_t)a);
  if (a > -32768.5 && a < 32767.5) h = zmix(h, (uint64_t)(int16_t)a);
  if (a > -1.0 && a < 255.5) h = zmix(h, (uint64_t)(uint8_t)a);
  return h;
}

/* Compensated summation: any reassociation or contraction changes the bits. */
ZNOINLINE static uint64_t accum(int n) {
  double s = zd(0.0), c = 0.0; float fs = zf(0.0f);
  for (int i = 0; i < n; i++) {
    double x = 1.0 / (double)(i + 1), y = x - c, t = s + y;
    c = (t - s) - y; s = t;
    fs += (float)x * 1.5f;
  }
  return zmix(zmix(zdbits(s), zdbits(c)), zfbits(fs));
}

int main(int argc, char **argv) {
  static const double edges[] = {0.0, -0.0, 1.0, -1.0, 0.5, 1.5, 2.5, -2.5, 0.1, 3.0, 1e-300, 1e300, 4503599627370496.0,
    9007199254740993.0, 2147483648.0, -2147483649.0, 4294967296.0, 9.3e18, 1.9e19, 16777217.0, 1e-45, 3.5e38,
    DBL_MIN, DBL_TRUE_MIN, DBL_MAX, -DBL_MAX, DBL_EPSILON, FLT_MAX, FLT_MIN, FLT_TRUE_MIN, INFINITY, -INFINITY, NAN};
  enum { NE = sizeof edges / sizeof edges[0] };
  int n = 2000 * zscale(argc, argv);
  uint64_t seed = zu(7), hdd = 0, hf = 0, hc = 0;
  for (int i = 0; i < NE; i++)
    for (int j = 0; j < NE; j++) {
      double a = zd(edges[i]), b = zd(edges[j]);
      hdd = zmix(hdd, d_ops(a, b));
      if (!(fabs(a) > FLT_MAX) && !(fabs(b) > FLT_MAX)) hf = zmix(hf, f_ops((float)a, (float)b));
      hc = zmix(hc, conv_ops(a, (int64_t)zdbits(b)));
    }
  for (int i = 0; i < n; i++) {
    uint64_t ra = zrand(&seed), rb = zrand(&seed); double a, b; float fa, fb; uint32_t wa = (uint32_t)ra, wb = (uint32_t)rb;
    if (i & 1) { a = (double)(int64_t)ra / 65536.0; b = (double)(int32_t)rb * 0.001; }   /* ordinary magnitudes */
    else { memcpy(&a, &ra, 8); memcpy(&b, &rb, 8); }                                     /* every bit pattern */
    if (i & 2) { fa = (float)(int32_t)wa / 256.0f; fb = (float)(int16_t)wb * 0.25f; }
    else { memcpy(&fa, &wa, 4); memcpy(&fb, &wb, 4); }
    hdd = zmix(hdd, d_ops(a, b)); hf = zmix(hf, f_ops(fa, fb)); hc = zmix(hc, conv_ops(a, (int64_t)rb));
  }
  zout("double", hdd); zout("float", hf); zout("conv", hc); zout("accum", accum(n));
  return 0;
}

#include "abi.h"
#include <complex.h>

static uint64_t my_callback(S16 s, HF3 f, int8_t c, double d, S24 b) {
  uint64_t h = zmix((uint64_t)s.a, (uint64_t)s.b);
  h = zmix(h, zfbits(f.x)); h = zmix(h, zfbits(f.y)); h = zmix(h, zfbits(f.z));
  h = zmix(h, (uint64_t)(int64_t)c); h = zmix(h, zdbits(d));
  return zmix(zmix(zmix(h, (uint64_t)b.a), (uint64_t)b.b), (uint64_t)b.c);
}

int main(int argc, char **argv) {
  int n = 50 * zscale(argc, argv);
  uint64_t seed = zu(99), hargs = 0, hret = 0, hva = 0, hframe = 0;
  for (int i = 0; i < n; i++) {
    uint64_t r = zrand(&seed), q = zrand(&seed);
    double d = (double)(int64_t)r / 1024.0; float f = (float)(int32_t)q * 0.5f;
    S8 s8 = {(int32_t)r, (int32_t)q}; S16 s16 = {(int64_t)r, (int64_t)q}; S24 s24 = {(int64_t)q, (int64_t)r, i};
    SCD scd = {(char)r, d}; S3 s3 = {(char)q, (char)(q >> 8), (char)(q >> 16)};
    HF3 hf = {f, f + 1.0f, f * 0.25f}; HD4 hd = {d, d + 1.0, -d, d * 0.5};
    SMIX m = {(int8_t)r, (int16_t)q, (int32_t)(r >> 7), (int64_t)(q >> 3)};
    __int128 w = (__int128)(int64_t)r * (int64_t)q; S128 s128 = {(__int128)((unsigned __int128)w - 1), (int32_t)q};
    V4I vi = {(int32_t)r, (int32_t)(r >> 32), (int32_t)q, (int32_t)(q >> 32)}; V2D vd = {d, d * 3.0};

    /* Narrow arguments are passed with computed values, so extension must be done by the right side. */
    hargs = zmix(hargs, abi_ints((int8_t)r, (int16_t)(r >> 8), (int32_t)(r >> 16), (int64_t)r, (uint8_t)q, (uint16_t)(q >> 8),
                                 (uint32_t)(q >> 16), q, (int8_t)(r * q), (int16_t)(r + q), (int8_t)(r >> 60), (int32_t)(r ^ q),
                                 (int64_t)(r - q), (uint8_t)(r >> 3)));
    hargs = zmix(hargs, abi_fps(d, f, d + 1.0, f + 1.0f, d * 2.0, f * 2.0f, -d, -f, f - 3.0f, d - 3.0, f * 0.5f, 7.25f));
    hargs = zmix(hargs, abi_mixed((int32_t)q, d, (int64_t)r, f, s8, hf, s16, (int8_t)(q >> 5), hd, s24, scd, (uint16_t)r, m, s3));
    hargs = zmix(hargs, abi_gpr_exhaust(1, (int64_t)r, 3, (int64_t)q, 5, 6, i, s16, (int64_t)(r ^ q), s8, (int8_t)i));
    hargs = zmix(hargs, abi_fpr_exhaust(d, 1.5, d * d, 2.5, -0.0, (double)i, hf, d + 0.125, f, hd));
    hargs = zmix(hargs, abi_wide(i, w, s128, (unsigned __int128)r << 61, vi, vd, d + 2.0 * I, f - 1.0f * I));

    S8 r8 = ret_s8((int32_t)r); S16 r16 = ret_s16((int64_t)q); S24 r24 = ret_s24((int64_t)r); SCD rcd = ret_scd(d);
    S3 r3 = ret_s3((int)q); HF3 rhf = ret_hf3(f); HD4 rhd = ret_hd4(d); F5 rf5 = ret_f5(f); SBIG rb = ret_big(i);
    S128 r128 = ret_s128((int32_t)r, w); __int128 ri = ret_i128((int64_t)r, q);
    V4I rvi = ret_v4i(vi, (V4I)((V4U)vi + 1)); V2D rvd = ret_v2d(vd, d); _Complex double rz = ret_cplx(d + 1.0 * I, f + 2.0f * I);
    hret = zmix(hret, zhash(&r8, sizeof r8)); hret = zmix(hret, zhash(&r16, sizeof r16)); hret = zmix(hret, zhash(&r24, sizeof r24));
    hret = zmix(hret, (uint64_t)rcd.c); hret = zmix(hret, zdbits(rcd.d)); hret = zmix(hret, zhash(&r3, sizeof r3));
    hret = zmix(hret, zfbits(rhf.x) ^ zfbits(rhf.y) << 1 ^ zfbits(rhf.z) << 2);
    hret = zmix(hret, zdbits(rhd.a) ^ zdbits(rhd.b) << 1 ^ zdbits(rhd.c) << 2 ^ zdbits(rhd.d) << 3);
    for (int k = 0; k < 5; k++) hret = zmix(hret, zfbits(rf5.f[k]));
    hret = zmix(hret, zhash(rb.bytes, sizeof rb.bytes)); hret = zmix(hret, (uint64_t)(r128.v >> 64) ^ (uint64_t)r128.v);
    hret = zmix(hret, (uint64_t)r128.t); hret = zmix(hret, (uint64_t)(ri >> 64) + (uint64_t)ri);
    hret = zmix(hret, zhash(&rvi, sizeof rvi)); hret = zmix(hret, zdbits(rvd[0]) ^ zdbits(rvd[1]) << 1);
    hret = zmix(hret, zdbits(creal(rz)) ^ zdbits(cimag(rz)) << 1);
    hret = zmix(hret, (uint64_t)ret_bool((int64_t)r) | (uint64_t)(int64_t)ret_i8((int64_t)q) << 1);
    hret = zmix(hret, (uint64_t)ret_u16((int64_t)r) | (uint64_t)zfbits(ret_float(d)) << 16);

    int64_t pointee = (int64_t)(r + q);
    hva = zmix(hva, abi_va("ildsh", (int)r, (int64_t)q, d, s16, hf));
    hva = zmix(hva, abi_va("dddddddddiiiiiiiiil", d, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 1, 2, 3, 4, 5, 6, 7, 8, (int)q, (int64_t)r));
    hva = zmix(hva, abi_va("bpwihs", s24, &pointee, w, i, hf, s16));
    hva = zmix(hva, abi_va(""));
  }
  for (int i = 0; i < zscale(argc, argv); i++) {
    hframe = zmix(hframe, abi_callback(my_callback, zrand(&seed)));
    hframe = zmix(hframe, abi_frames(12, zrand(&seed)));
    hframe = zmix(hframe, abi_bigframe(zrand(&seed)));
  }
  zout("args", hargs); zout("returns", hret); zout("varargs", hva); zout("frames", hframe);
  return 0;
}

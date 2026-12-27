/* Calling-convention test: abi_main.c calls abi_callee.c. The smoke runner also
   builds the two files with different compilers and requires identical output. */
#ifndef ZLLVM_CORPUS_ABI_H
#define ZLLVM_CORPUS_ABI_H
#include "../common.h"
#include <stdarg.h>
#include <stdbool.h>
#include <stddef.h>

typedef struct { int32_t a, b; } S8;
typedef struct { int64_t a, b; } S16;
typedef struct { int64_t a, b, c; } S24;                 /* larger than 16 bytes: passed indirectly */
typedef struct { char c; double d; } SCD;
typedef struct { char a, b, c; } S3;
typedef struct { float x, y, z; } HF3;                   /* homogeneous float aggregate */
typedef struct { double a, b, c, d; } HD4;               /* homogeneous float aggregate, 4 doubles */
typedef struct { float f[5]; } F5;                       /* five members: not homogeneous */
typedef struct { int8_t a; int16_t b; int32_t c; int64_t d; } SMIX;
typedef struct { __int128 v; int32_t t; } S128;          /* 16-byte alignment */
typedef struct { unsigned char bytes[100]; } SBIG;
typedef int32_t V4I __attribute__((vector_size(16)));
typedef uint32_t V4U __attribute__((vector_size(16)));
typedef double V2D __attribute__((vector_size(16)));
typedef uint64_t (*abi_cb)(S16, HF3, int8_t, double, S24);

uint64_t abi_ints(int8_t a0, int16_t a1, int32_t a2, int64_t a3, uint8_t a4, uint16_t a5, uint32_t a6, uint64_t a7,
                  int8_t s0, int16_t s1, int8_t s2, int32_t s3, int64_t s4, uint8_t s5);
uint64_t abi_fps(double d0, float f1, double d2, float f3, double d4, float f5, double d6, float f7,
                 float s0, double s1, float s2, float s3);
uint64_t abi_mixed(int32_t i0, double d0, int64_t i1, float f0, S8 s8, HF3 h, S16 s16, int8_t c, HD4 hd, S24 s24,
                   SCD scd, uint16_t u, SMIX m, S3 s3);
uint64_t abi_gpr_exhaust(int64_t a0, int64_t a1, int64_t a2, int64_t a3, int64_t a4, int64_t a5, int64_t a6,
                         S16 on_stack, int64_t after, S8 s8, int8_t tail);
uint64_t abi_fpr_exhaust(double d0, double d1, double d2, double d3, double d4, double d5, HF3 on_stack, double after,
                         float f, HD4 hd);
uint64_t abi_wide(int32_t pad, __int128 v, S128 s, unsigned __int128 u, V4I vi, V2D vd, _Complex double z, _Complex float zf);

S8 ret_s8(int32_t x);
S16 ret_s16(int64_t x);
S24 ret_s24(int64_t x);
SCD ret_scd(double x);
S3 ret_s3(int x);
HF3 ret_hf3(float x);
HD4 ret_hd4(double x);
F5 ret_f5(float x);
SBIG ret_big(int x);
S128 ret_s128(int32_t t, __int128 v);
__int128 ret_i128(int64_t hi, uint64_t lo);
V4I ret_v4i(V4I a, V4I b);
V2D ret_v2d(V2D a, double b);
_Complex double ret_cplx(_Complex double a, _Complex float b);
bool ret_bool(int64_t x);
int8_t ret_i8(int64_t x);
uint16_t ret_u16(int64_t x);
float ret_float(double x);

/* fmt: i=int, l=int64_t, d=double, s=S16, h=HF3, b=S24, p=pointer to int64_t, w=__int128 */
uint64_t abi_va(const char *fmt, ...);
uint64_t abi_callback(abi_cb cb, uint64_t seed);
uint64_t abi_frames(int depth, uint64_t x);
uint64_t abi_bigframe(uint64_t x);
#endif

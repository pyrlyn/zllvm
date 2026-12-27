/* Control flow: switch shapes, loops, goto, computed goto, setjmp/longjmp,
   recursion and indirect calls. */
#include "../common.h"
#include <setjmp.h>

ZNOINLINE static uint64_t sw_dense(unsigned x) {   /* jump table */
  switch (x & 15) {
  case 0: return 11;
  case 1: return x * 3u;
  case 2: return x ^ 0xabcu;
  case 3: return x >> 2;
  case 4: return x + 100u;
  case 5: return ~x;
  case 6: return x * x;
  case 7: return x | 0x80u;
  case 8: return x & 0xf0u;
  case 9: return 9;
  case 10: return x - 10u;
  case 11: return x << 3;
  default: return x ^ 0x55u;
  }
}

ZNOINLINE static uint64_t sw_sparse(int x) {   /* compare tree */
  switch (x) {
  case -100000: return 1;
  case -7: return 2;
  case 0: return 3;
  case 9: return 4;
  case 100: return 5;
  case 1000: return 6;
  case 65536: return 7;
  case 0x7fffffff: return 8;
  default: return (uint64_t)(unsigned)x * 2u;
  }
}

ZNOINLINE static uint64_t sw_bits(unsigned x) {   /* bit-test lowering */
  switch (x & 63) {
  case 1: case 3: case 8: case 21: case 34: case 55: return 1;
  case 2: case 5: case 13: return 2;
  default: return 0;
  }
}

ZNOINLINE static uint64_t sw_fall(unsigned x) {
  uint64_t r = x;
  switch (x % 6) {
  case 0: r += 1; __attribute__((fallthrough));
  case 1: r *= 3; __attribute__((fallthrough));
  case 2: r ^= 0x1234; break;
  case 3: r -= 7; __attribute__((fallthrough));
  case 4: r <<= 2; break;
  default: r = ~r;
  }
  return r;
}

ZNOINLINE static uint64_t duff(const unsigned char *src, int count) {
  uint64_t h = 0; int n = (count + 3) / 4;
  if (count <= 0) return 0;
  switch (count % 4) {
  case 0: do { h = h * 31 + *src++; __attribute__((fallthrough));
  case 3:      h = h * 31 + *src++; __attribute__((fallthrough));
  case 2:      h = h * 31 + *src++; __attribute__((fallthrough));
  case 1:      h = h * 31 + *src++;
          } while (--n > 0);
  }
  return h;
}

ZNOINLINE static uint64_t computed_goto(const unsigned char *prog, int n, uint64_t acc) {
  static void *const tab[] = {&&op_add, &&op_mul, &&op_xor, &&op_rot, &&op_skip};
  int pc = 0;
#define NEXT() do { if (pc >= n) goto op_end; goto *tab[prog[pc++] % 5]; } while (0)
  NEXT();
op_add: acc += 0x1234567; NEXT();
op_mul: acc *= 0x9e3779b97f4a7c15ull; NEXT();
op_xor: acc ^= acc >> 29; NEXT();
op_rot: acc = (acc << 7) | (acc >> 57); NEXT();
op_skip: pc++; NEXT();
op_end:
#undef NEXT
  return acc;
}

ZNOINLINE static uint64_t state_machine(const unsigned char *in, int n) {
  uint64_t words = 0, digits = 0, other = 0; int i = 0;
idle:
  if (i >= n) goto done;
  if (in[i] >= 'a' && in[i] <= 'z') { words++; goto word; }
  if (in[i] >= '0' && in[i] <= '9') goto number;
  other++; i++; goto idle;
word:
  i++;
  if (i < n && in[i] >= 'a' && in[i] <= 'z') goto word;
  goto idle;
number:
  digits++; i++;
  if (i < n && in[i] >= '0' && in[i] <= '9') goto number;
  goto idle;
done:
  return words * 1000003u + digits * 1009u + other;
}

static jmp_buf jb;
static volatile uint64_t depth_seen;
ZNOINLINE static void thrower(int depth, int v) {
  if (depth == 0) longjmp(jb, v);
  thrower(depth - 1, v + 1);
  depth_seen++;   /* never reached; keeps the call out of tail position */
}
ZNOINLINE static uint64_t sj(int v) {
  volatile uint64_t keep = (uint64_t)v * 3;
  volatile double fkeep = (double)v * 0.5;
  int r = setjmp(jb);
  if (r == 0) { keep += 5; fkeep += 1.0; thrower(v & 7, (v & 0xff) | 1); return 0; }
  return keep + (uint64_t)r + zdbits(fkeep);
}

ZNOINLINE static uint64_t fib(unsigned n) { return n < 2 ? n : fib(n - 1) + fib(n - 2); }
ZNOINLINE static uint64_t ack(uint64_t m, uint64_t n) { return m == 0 ? n + 1 : n == 0 ? ack(m - 1, 1) : ack(m - 1, ack(m, n - 1)); }
static int is_odd(unsigned n);
ZNOINLINE static int is_even(unsigned n) { return n == 0 ? 1 : is_odd(n - 1); }
ZNOINLINE static int is_odd(unsigned n) { return n == 0 ? 0 : is_even(n - 1); }

static uint64_t f_inc(uint64_t x) { return x + 1; }
static uint64_t f_dbl(uint64_t x) { return x * 2; }
static uint64_t f_sq(uint64_t x) { return x * x; }
static uint64_t f_neg(uint64_t x) { return 0 - x; }
typedef uint64_t (*fn_t)(uint64_t);
static const fn_t fns[] = {f_inc, f_dbl, f_sq, f_neg};

static volatile int side;
static int bump(int v) { side++; return v; }

ZNOINLINE static uint64_t loops(uint64_t x) {
  uint64_t h = 0, a = x | 1, b = (x >> 32) | 1; int steps = 0;
  while (b != 0) { uint64_t t = a % b; a = b; b = t; steps++; }         /* gcd */
  h = zmix(h, a + (uint64_t)steps);
  uint64_t c = (x & 0xffff) + 1; steps = 0;
  do { c = (c & 1) ? 3 * c + 1 : c >> 1; steps++; } while (c != 1);     /* collatz */
  h = zmix(h, (uint64_t)steps);
  int found = -1;
  for (int i = 0; i < 20; i++) {                                         /* nested loops with early exits */
    for (int j = 0; j < 20; j++) {
      if (((x >> (i & 31)) ^ (uint64_t)j) % 23 == 7) { found = i * 100 + j; goto out; }
      if (j > i) break;
      if ((i + j) & 1) continue;
      h += (uint64_t)(i * j);
    }
  }
out:
  h = zmix(h, (uint64_t)found);
  side = 0;
  int sc = (bump(x & 1) && bump(x & 2)) || (bump(x & 4) && !bump(x & 8)) ? bump(5) : bump(0) ? 1 : 2;   /* short circuits */
  h = zmix(h, (uint64_t)(sc * 16 + side));
  uint64_t v = x;
  for (int i = 0; i < 16; i++) v = fns[(v >> 3) & 3](v);                 /* indirect calls */
  return zmix(h, v);
}

int main(int argc, char **argv) {
  int n = 300 * zscale(argc, argv);
  uint64_t seed = zu(5), hsw = 0, hgoto = 0, hjmp = 0, hrec = 0, hloop = 0;
  unsigned char buf[64];
  for (int i = 0; i < n; i++) {
    uint64_t r = zrand(&seed);
    static const int sparse_keys[] = {-100000, -7, 0, 9, 100, 1000, 65536, 0x7fffffff, 5, -1};
    hsw = zmix(hsw, sw_dense((unsigned)r)); hsw = zmix(hsw, sw_sparse(sparse_keys[r % 10])); hsw = zmix(hsw, sw_sparse((int)(r >> 40)));
    hsw = zmix(hsw, sw_bits((unsigned)(r >> 8))); hsw = zmix(hsw, sw_fall((unsigned)(r >> 16)));
    for (int k = 0; k < 64; k++) buf[k] = (unsigned char)(zrand(&seed) % 40 + (k % 3 == 0 ? '0' : 'a' - 10));
    hgoto = zmix(hgoto, duff(buf, (int)(r % 65))); hgoto = zmix(hgoto, computed_goto(buf, 64, r));
    hgoto = zmix(hgoto, state_machine(buf, 64));
    hjmp = zmix(hjmp, sj((int)(r & 0xffff)));
    hloop = zmix(hloop, loops(r));
  }
  hrec = zmix(hrec, fib(22)); hrec = zmix(hrec, ack(2, 300)); hrec = zmix(hrec, (uint64_t)(is_even(1001) * 2 + is_odd(1001)));
  zout("switch", hsw); zout("goto", hgoto); zout("setjmp", hjmp); zout("recursion", hrec); zout("loops", hloop);
  return 0;
}

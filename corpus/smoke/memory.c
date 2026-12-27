/* Memory: block operations, aggregates, bitfields, globals with relocations,
   thread-local storage, atomics, heap. */
#include "../common.h"
#include <stdatomic.h>
#include <stddef.h>

struct Bits { unsigned a : 3; int b : 5; unsigned c : 11; int d : 13; uint64_t e : 40; unsigned f : 1; int64_t g : 23; };
struct __attribute__((packed)) Packed { uint8_t tag; uint64_t q; uint16_t w; uint32_t d; double f; };
union Pun { uint64_t u; double d; uint8_t b[8]; struct { uint32_t lo, hi; } w; };
struct Flex { uint32_t n; uint16_t items[]; };
struct Node { const struct Node *next; int v; };
struct Big { uint64_t w[40]; };

static int garr[16] = {3, 1, 4, 1, 5, 9, 2, 6, 5, 3, 5, 8, 9, 7, 9, 3};
static int *const gptrs[] = {&garr[0], &garr[5], &garr[15]};
static const char *const names[] = {"alpha", "beta", "gamma", "delta"};
static const struct Node n3 = {0, 3}, n2 = {&n3, 20}, n1 = {&n2, 100};
static uint64_t sq(uint64_t x) { return x * x; }
static uint64_t tw(uint64_t x) { return x + x; }
static uint64_t (*const fptrs[])(uint64_t) = {sq, tw};
static _Thread_local uint64_t tls_counter = 5;
_Thread_local uint64_t tls_arr[4] = {1, 2, 3, 4};
static unsigned char zeros[1 << 16];

ZNOINLINE static uint64_t block_ops(uint64_t seed) {
  unsigned char a[320], b[320]; uint64_t h = 0;
  for (int i = 0; i < 320; i++) { a[i] = (unsigned char)zrand(&seed); b[i] = (unsigned char)(i * 7); }
  for (size_t len = 0; len < 140; len += (len % 5) + 1)
    for (size_t off = 0; off < 9; off += (len % 3) + 1) {
      memcpy(b + off, a + (len & 7), len);
      memmove(a + off, a + 3, len);          /* overlapping, both directions over the loop */
      memmove(a + 3, a + off, len);
      memset(b + 140 + len, (int)len, off * 5);
      h = zmix(h, zhash(a, sizeof a) ^ zhash(b, sizeof b));
      h = zmix(h, (uint64_t)((memcmp(a, b, len + 1) > 0) + 2 * (memcmp(a + off, a + off, len) == 0)));
    }
  /* Fixed sizes: inline expansion of copies, sets and struct assignment. */
#define FIX(N) do { struct { unsigned char x[N]; } s, d; unsigned char raw[N]; \
    memset(&s, (int)(seed + N), sizeof s); s.x[N - 1] = (unsigned char)(seed >> 8); s.x[0] ^= 0x5a; \
    d = s; memcpy(raw, &d, N); h = zmix(h, zhash(raw, N)); memset(raw, 0, N); h = zmix(h, raw[N / 2]); } while (0)
  FIX(1); FIX(2); FIX(3); FIX(4); FIX(7); FIX(8); FIX(15); FIX(16); FIX(17); FIX(31); FIX(32); FIX(33);
  FIX(63); FIX(64); FIX(65); FIX(127); FIX(128); FIX(255); FIX(256); FIX(1000);
#undef FIX
  return h;
}

ZNOINLINE static struct Big big_by_value(struct Big x, unsigned k) { x.w[k % 40] ^= k; return x; }

ZNOINLINE static uint64_t aggregates(uint64_t r) {
  uint64_t h = 0;
  struct Bits bf; memset(&bf, 0, sizeof bf);
  bf.a = (unsigned)r; bf.b = (int)(r >> 3); bf.c = (unsigned)(r >> 8); bf.d = (int)(r >> 19); bf.e = r >> 5; bf.f = (unsigned)(r >> 63); bf.g = (int64_t)(r >> 11);
  bf.c += 3; bf.b -= 1; bf.e *= 3;
  h = zmix(h, bf.a); h = zmix(h, (uint64_t)bf.b); h = zmix(h, bf.c); h = zmix(h, (uint64_t)bf.d); h = zmix(h, bf.e); h = zmix(h, bf.f); h = zmix(h, (uint64_t)bf.g);
  struct Packed p = {(uint8_t)r, r * 3, (uint16_t)(r >> 4), (uint32_t)(r >> 9), (double)(r >> 12)};
  struct Packed pa[3]; pa[0] = p; pa[1] = p; pa[1].q++; pa[2] = pa[1]; pa[2].f *= 2.0;   /* unaligned fields */
  h = zmix(h, pa[2].q + pa[1].w + pa[0].d + zdbits(pa[2].f) + sizeof(struct Packed) + offsetof(struct Packed, f));
  union Pun u; u.d = (double)(int64_t)r; h = zmix(h, u.u); u.w.hi ^= 0x80000000u; h = zmix(h, zdbits(u.d)); u.b[0] = 1; h = zmix(h, u.w.lo);
  struct Flex *fx = malloc(sizeof *fx + 6 * sizeof fx->items[0]);
  if (!fx) return 0;
  fx->n = 6; for (uint32_t i = 0; i < fx->n; i++) fx->items[i] = (uint16_t)(r >> i);
  h = zmix(h, zhash(fx->items, 6 * sizeof fx->items[0])); free(fx);
  struct Big bg; for (int i = 0; i < 40; i++) bg.w[i] = r + (uint64_t)i;
  struct Big bg2 = big_by_value(bg, (unsigned)r); h = zmix(h, zhash(&bg2, sizeof bg2) ^ zhash(&bg, sizeof bg));
  int vla_n = (int)(r % 17) + 1; uint32_t vla[vla_n];
  for (int i = 0; i < vla_n; i++) vla[i] = (uint32_t)(r >> i) * (uint32_t)(i + 1);
  h = zmix(h, zhash(vla, sizeof vla));
  int grid[4][5]; for (int i = 0; i < 4; i++) for (int j = 0; j < 5; j++) grid[i][j] = (int)(r >> (i + j)) & 0xff;
  h = zmix(h, (uint64_t)(grid[r % 4][(r >> 2) % 5] + grid[3][4]) + (uint64_t)(&grid[3][4] - &grid[0][0]));
  return h;
}

ZNOINLINE static uint64_t globals(uint64_t r) {
  uint64_t h = 0; unsigned k = (unsigned)r;
  h = zmix(h, (uint64_t)(*gptrs[k % 3] + (int)(gptrs[2] - gptrs[0]))); (*gptrs[1])++;
  h = zmix(h, zhash(names[k % 4], strlen(names[k % 4])));
  for (const struct Node *n = &n1; n; n = n->next) h = zmix(h, (uint64_t)n->v);
  h = zmix(h, fptrs[k & 1](r)); h = zmix(h, (uint64_t)(fptrs[0] != fptrs[1]));
  tls_counter += r & 0xff; tls_arr[k & 3] ^= r; h = zmix(h, tls_counter + tls_arr[0] + tls_arr[1] + tls_arr[2] + tls_arr[3]);
  zeros[k & 0xffff] = (unsigned char)(zeros[(k >> 5) & 0xffff] + 1); h = zmix(h, zeros[k & 0xffff]);
  static uint64_t persistent = 17; persistent = persistent * 31 + r; h = zmix(h, persistent);
  return h;
}

ZNOINLINE static uint64_t atomics(uint64_t r) {
  static _Atomic uint64_t a64; static _Atomic uint32_t a32; static _Atomic uint16_t a16; static _Atomic uint8_t a8;
  static _Atomic(int *) ap; static atomic_flag flag = ATOMIC_FLAG_INIT;
  uint64_t h = 0;
  h = zmix(h, atomic_fetch_add(&a64, r)); h = zmix(h, atomic_fetch_sub(&a32, (uint32_t)r)); h = zmix(h, atomic_fetch_or(&a16, (uint16_t)r));
  h = zmix(h, atomic_fetch_and(&a8, (uint8_t)~r)); h = zmix(h, atomic_fetch_xor(&a64, r >> 3)); h = zmix(h, atomic_exchange(&a32, (uint32_t)(r >> 7)));
  uint64_t expect = atomic_load_explicit(&a64, memory_order_relaxed);
  h = zmix(h, (uint64_t)atomic_compare_exchange_strong(&a64, &expect, expect + 1));
  expect ^= 1; h = zmix(h, (uint64_t)atomic_compare_exchange_strong(&a64, &expect, 0)); h = zmix(h, expect);   /* failing compare writes back */
  uint8_t e8 = atomic_load(&a8);
  while (!atomic_compare_exchange_weak_explicit(&a8, &e8, (uint8_t)(e8 * 3 + 1), memory_order_acq_rel, memory_order_relaxed)) {}
  h = zmix(h, atomic_load(&a8));
  int *old = atomic_exchange(&ap, &garr[r & 15]); h = zmix(h, old ? (uint64_t)(old - garr) : 99);
  h = zmix(h, (uint64_t)atomic_flag_test_and_set(&flag)); if (r & 1) atomic_flag_clear(&flag);
  atomic_store_explicit(&a16, (uint16_t)(r >> 20), memory_order_release); h = zmix(h, atomic_load_explicit(&a16, memory_order_acquire));
  return h;
}

struct LNode { struct LNode *next; uint64_t v; };
ZNOINLINE static uint64_t heap(uint64_t seed, int n) {
  struct LNode *head = 0; uint64_t h = 0; size_t cap = 4, len = 0;
  uint64_t *vec = malloc(cap * sizeof *vec);
  if (!vec) return 0;
  for (int i = 0; i < n; i++) {
    struct LNode *nd = malloc(sizeof *nd); if (!nd) break;
    nd->v = zrand(&seed); nd->next = head; head = nd;
    if (len == cap) { cap *= 2; uint64_t *nv = realloc(vec, cap * sizeof *vec); if (!nv) break; vec = nv; }
    vec[len++] = nd->v ^ (uint64_t)i;
    if ((nd->v & 3) == 0 && head->next) { struct LNode *dead = head->next; head->next = dead->next; free(dead); }
  }
  while (head) { struct LNode *nx = head->next; h = zmix(h, head->v); free(head); head = nx; }
  h = zmix(h, zhash(vec, len * sizeof *vec)); free(vec);
  return h;
}

int main(int argc, char **argv) {
  int n = 60 * zscale(argc, argv);
  uint64_t seed = zu(11), hblk = 0, hagg = 0, hglob = 0, hatom = 0;
  for (int i = 0; i < n; i++) {
    uint64_t r = zrand(&seed);
    if (i % 6 == 0) hblk = zmix(hblk, block_ops(r));
    hagg = zmix(hagg, aggregates(r)); hglob = zmix(hglob, globals(r)); hatom = zmix(hatom, atomics(r));
  }
  zout("block", hblk); zout("aggregate", hagg); zout("global", hglob); zout("atomic", hatom); zout("heap", heap(zu(3), 40 * n));
  return 0;
}

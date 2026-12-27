/* Runtime kernel: open-addressing string hash map with insert, lookup and
   delete (pointer chasing, string compares, cache misses). */
#include "../common.h"

struct Slot { char *key; uint64_t value; uint64_t hash; };
struct Map { struct Slot *slots; size_t cap, used, tombs; };
static char tombstone;

static uint64_t hash_str(const char *s) { uint64_t h = 0xcbf29ce484222325ull; for (; *s; s++) h = (h ^ (unsigned char)*s) * 0x100000001b3ull; return h ^ (h >> 29); }

static struct Slot *find(struct Map *m, const char *key, uint64_t h, int for_insert) {
  struct Slot *first_free = 0;
  for (size_t i = h & (m->cap - 1);; i = (i + 1) & (m->cap - 1)) {
    struct Slot *s = &m->slots[i];
    if (!s->key) return for_insert ? (first_free ? first_free : s) : 0;
    if (s->key == &tombstone) { if (!first_free) first_free = s; continue; }
    if (s->hash == h && strcmp(s->key, key) == 0) return s;
  }
}

static int grow(struct Map *m) {
  struct Map bigger = {calloc(m->cap * 2, sizeof(struct Slot)), m->cap * 2, 0, 0};
  if (!bigger.slots) return 0;
  for (size_t i = 0; i < m->cap; i++) {
    struct Slot *s = &m->slots[i];
    if (s->key && s->key != &tombstone) { *find(&bigger, s->key, s->hash, 1) = *s; bigger.used++; }
  }
  free(m->slots); *m = bigger;
  return 1;
}

static int put(struct Map *m, const char *key, uint64_t value) {
  if ((m->used + m->tombs + 1) * 4 > m->cap * 3 && !grow(m)) return 0;
  uint64_t h = hash_str(key); struct Slot *s = find(m, key, h, 1);
  if (s->key && s->key != &tombstone) { s->value += value; return 1; }
  if (s->key == &tombstone) m->tombs--;
  size_t len = strlen(key) + 1; s->key = malloc(len); if (!s->key) return 0;
  memcpy(s->key, key, len); s->value = value; s->hash = h; m->used++;
  return 1;
}

static void del(struct Map *m, const char *key) {
  struct Slot *s = find(m, key, hash_str(key), 0);
  if (s) { free(s->key); s->key = &tombstone; m->used--; m->tombs++; }
}

int main(int argc, char **argv) {
  int n = 60000 * zscale(argc, argv); uint64_t seed = zu(14), h = 0, hits = 0; char key[32];
  struct Map m = {calloc(64, sizeof(struct Slot)), 64, 0, 0};
  if (!m.slots) return 1;
  for (int i = 0; i < n; i++) {
    uint64_t r = zrand(&seed);
    snprintf(key, sizeof key, "%s-%u", (r & 1) ? "node" : "edge", (unsigned)((r >> 8) % (unsigned)(n / 2 + 1)));
    if (!put(&m, key, r >> 40)) return 1;
    if (i % 5 == 4) { snprintf(key, sizeof key, "node-%u", (unsigned)((r >> 24) % (unsigned)(n / 2 + 1))); del(&m, key); }
  }
  for (int i = 0; i < n; i++) {
    snprintf(key, sizeof key, "%s-%u", (i & 2) ? "node" : "edge", (unsigned)i % (unsigned)(n / 2 + 1));
    struct Slot *s = find(&m, key, hash_str(key), 0);
    if (s) { hits++; h += s->value * (uint64_t)(i + 1); }
  }
  zout("used", m.used); zout("hits", hits); zout("values", h);
  for (size_t i = 0; i < m.cap; i++) if (m.slots[i].key && m.slots[i].key != &tombstone) free(m.slots[i].key);
  free(m.slots);
  return 0;
}

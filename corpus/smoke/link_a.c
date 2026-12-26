#include "link.h"

/* Linker-defined bounds of the custom section that both files add entries to. */
extern const struct Entry set_start __asm("section$start$__DATA$zl_set");
extern const struct Entry set_end __asm("section$end$__DATA$zl_set");

ZL_ENTRY(a_first, 7);

uint64_t weak_overridden(void) { return 2; }
static uint64_t local_name(void) { return 0xa; }
static int dtor_marker;

__attribute__((constructor)) static void ctor_a(void) { dtor_marker = 123; }
__attribute__((destructor)) static void dtor_a(void) { printf("destructor %d\n", dtor_marker); }

int main(int argc, char **argv) {
  int n = 100 * zscale(argc, argv);
  uint64_t seed = zu(21), h = 0, hset = 0, count = 0;
  for (int i = 0; i < n; i++) {
    uint64_t r = zrand(&seed);
    h = zmix(h, b_touch(r)); h = zmix(h, (uint64_t)ext_table[r & 7]); h = zmix(h, zhash(ext_names[r % 3], strlen(ext_names[r % 3])));
    h = zmix(h, shared_fn(r)); h = zmix(h, tls_shared + (uint64_t)ext_counter);
  }
  for (const struct Entry *e = &set_start; e < &set_end; e++) { hset += e->value ^ zhash(e->name, strlen(e->name)); count++; }
  zout("cross", h);
  zout("weak", weak_overridden() * 16 + weak_kept());
  zout("static", local_name() * 16 + b_local_name());
  zout("hidden", b_hidden_sum());
  zout("fnptr", (uint64_t)(b_get_shared_fn() == shared_fn));
  zout("section", hset + count * 1000000);
  zout("ctors", zhash(ctor_log_b, strlen(ctor_log_b)) + strlen(ctor_log_b));
  return 0;
}

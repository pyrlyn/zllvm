#include "link.h"

int ext_counter = 40;
const int ext_table[8] = {2, 3, 5, 7, 11, 13, 17, 19};
const char *const ext_names[3] = {"one", "two", "three"};
_Thread_local uint64_t tls_shared = 1000;
unsigned char ext_bss[1 << 20];
char ctor_log_b[16];
static int ctor_pos;

ZL_ENTRY(b_first, 100);
ZL_ENTRY(b_second, 2000);

__attribute__((weak)) uint64_t weak_overridden(void) { return 1; }
__attribute__((weak)) uint64_t weak_kept(void) { return 5; }
__attribute__((visibility("hidden"))) uint64_t hidden_value = 77;
__attribute__((visibility("hidden"))) uint64_t hidden_fn(uint64_t x) { return x * hidden_value; }

static uint64_t local_name(void) { return 0xb; }
uint64_t b_local_name(void) { return local_name(); }
uint64_t shared_fn(uint64_t x) { return x * 3 + 1; }
uint64_t (*b_get_shared_fn(void))(uint64_t) { return shared_fn; }
uint64_t b_hidden_sum(void) { return hidden_fn(2) + hidden_value; }

uint64_t b_touch(uint64_t x) {
  ext_counter += 2; tls_shared += x & 0xf;
  ext_bss[x & 0xfffff] = (unsigned char)x;
  return (uint64_t)ext_counter + tls_shared + ext_bss[(x >> 3) & 0xfffff] + weak_overridden() * 10;
}

/* Priorities order constructors within this file: lower runs first. */
__attribute__((constructor(300))) static void ctor_late(void) { ctor_log_b[ctor_pos++] = 'c'; }
__attribute__((constructor(100))) static void ctor_early(void) { ctor_log_b[ctor_pos++] = 'a'; }
__attribute__((constructor(200))) static void ctor_mid(void) { ctor_log_b[ctor_pos++] = 'b'; }

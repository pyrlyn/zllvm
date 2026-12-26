/* Symbols, relocations and linkage across two translation units. */
#ifndef ZLLVM_CORPUS_LINK_H
#define ZLLVM_CORPUS_LINK_H
#include "../common.h"

struct Entry { const char *name; uint64_t value; };
#define ZL_ENTRY(id, val) \
  static const struct Entry entry_##id __attribute__((used, no_sanitize("address"), section("__DATA,zl_set"))) = {#id, val}

extern int ext_counter;
extern const int ext_table[8];
extern const char *const ext_names[3];
extern _Thread_local uint64_t tls_shared;
extern unsigned char ext_bss[1 << 20];
extern char ctor_log_b[16];

uint64_t weak_overridden(void);     /* weak in link_b.c, strong in link_a.c */
uint64_t weak_kept(void);           /* weak in link_b.c only */
uint64_t shared_fn(uint64_t x);
uint64_t (*b_get_shared_fn(void))(uint64_t);
uint64_t b_local_name(void);        /* each file has its own static helper named local_name */
uint64_t b_hidden_sum(void);
uint64_t b_touch(uint64_t x);
#endif

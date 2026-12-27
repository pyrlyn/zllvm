/* Runtime kernel: register bytecode interpreter with switch dispatch
   (indirect branches, load/store of virtual registers). */
#include "../common.h"

enum Op { LOADI, MOV, ADD, ADDI, MUL, MULI, AND, ANDI, SHRI, JMP, JZ, JEQI, JLE, LOAD, STORE, HALT };
struct Insn { uint8_t op, a, b, c; int32_t imm; };

static uint64_t run(const struct Insn *prog, uint64_t *reg, uint8_t *mem, uint64_t *executed) {
  uint64_t count = 0;
  for (const struct Insn *pc = prog;; pc++) {
    count++;
    switch (pc->op) {
    case LOADI: reg[pc->a] = (uint64_t)(int64_t)pc->imm; break;
    case MOV: reg[pc->a] = reg[pc->b]; break;
    case ADD: reg[pc->a] = reg[pc->b] + reg[pc->c]; break;
    case ADDI: reg[pc->a] = reg[pc->b] + (uint64_t)(int64_t)pc->imm; break;
    case MUL: reg[pc->a] = reg[pc->b] * reg[pc->c]; break;
    case MULI: reg[pc->a] = reg[pc->b] * (uint64_t)(int64_t)pc->imm; break;
    case AND: reg[pc->a] = reg[pc->b] & reg[pc->c]; break;
    case ANDI: reg[pc->a] = reg[pc->b] & (uint64_t)(int64_t)pc->imm; break;
    case SHRI: reg[pc->a] = reg[pc->b] >> pc->imm; break;
    case JMP: pc = prog + pc->imm - 1; break;
    case JZ: if (reg[pc->a] == 0) pc = prog + pc->imm - 1; break;
    case JEQI: if (reg[pc->a] == pc->b) pc = prog + pc->imm - 1; break;
    case JLE: if (reg[pc->a] <= reg[pc->b]) pc = prog + pc->imm - 1; break;
    case LOAD: reg[pc->a] = mem[reg[pc->b]]; break;
    case STORE: mem[reg[pc->b]] = (uint8_t)reg[pc->a]; break;
    default: *executed += count; return reg[6];
    }
  }
}

int main(int argc, char **argv) {
  /* r6 = total number of halving/tripling steps needed to reach 1, summed over 1..r5 */
  static const struct Insn steps[] = {
    /* 0 */ {LOADI, 0, 0, 0, 1}, {LOADI, 6, 0, 0, 0},
    /* 2 */ {MOV, 1, 0, 0, 0},
    /* 3 */ {JEQI, 1, 1, 0, 12}, {ANDI, 2, 1, 0, 1}, {JZ, 2, 0, 0, 9}, {MULI, 1, 1, 0, 3}, {ADDI, 1, 1, 0, 1}, {JMP, 0, 0, 0, 10},
    /* 9 */ {SHRI, 1, 1, 0, 1},
    /* 10 */ {ADDI, 6, 6, 0, 1}, {JMP, 0, 0, 0, 3},
    /* 12 */ {ADDI, 0, 0, 0, 1}, {JLE, 0, 5, 0, 2}, {HALT, 0, 0, 0, 0}};
  /* r6 = number of unmarked cells in a sieve over mem[2..r5) */
  static const struct Insn sieve[] = {
    /* 0 */ {LOADI, 0, 0, 0, 2}, {LOADI, 6, 0, 0, 0}, {LOADI, 7, 0, 0, 1},
    /* 3 */ {LOAD, 1, 0, 0, 0}, {JEQI, 1, 1, 0, 11}, {ADDI, 6, 6, 0, 1}, {ADD, 2, 0, 0, 0},
    /* 7 */ {JLE, 5, 2, 0, 11}, {STORE, 7, 2, 0, 0}, {ADD, 2, 2, 0, 0}, {JMP, 0, 0, 0, 7},
    /* 11 */ {ADDI, 0, 0, 0, 1}, {ADDI, 3, 0, 0, 1}, {JLE, 3, 5, 0, 3}, {HALT, 0, 0, 0, 0}};
  int scale = zscale(argc, argv); uint64_t reg[8] = {0}, executed = 0;
  enum { MEM = 1 << 16 }; static uint8_t mem[MEM + 8];
  reg[5] = zu(3000) * (uint64_t)scale;
  zout("steps", run(steps, reg, mem, &executed));
  uint64_t primes = 0;
  for (int rep = 0; rep < scale; rep++) {
    memset(mem, 0, sizeof mem); memset(reg, 0, sizeof reg); reg[5] = zu(MEM);
    primes += run(sieve, reg, mem, &executed);
  }
  zout("sieve", primes); zout("executed", executed);
  return 0;
}

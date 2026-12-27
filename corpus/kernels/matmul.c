/* Runtime kernel: dense matrix products in double and 32-bit integer
   (nested loops, strided access; candidates for vectorization and unrolling). */
#include "../common.h"

enum { N = 96 };
static double a[N][N], b[N][N], c[N][N];
static uint32_t ia[N][N], ib[N][N], ic[N][N];

int main(int argc, char **argv) {
  int reps = 2 * zscale(argc, argv); uint64_t seed = zu(6), h = 0;
  for (int i = 0; i < N; i++)
    for (int j = 0; j < N; j++) {
      uint64_t r = zrand(&seed);
      a[i][j] = (double)(int32_t)r / 65536.0; b[i][j] = (double)(int16_t)(r >> 32) / 512.0;
      ia[i][j] = (uint32_t)r; ib[i][j] = (uint32_t)(r >> 29);
    }
  for (int rep = 0; rep < reps; rep++) {
    for (int i = 0; i < N; i++)
      for (int j = 0; j < N; j++) {   /* column walk of b: strided loads, ordered reduction */
        double s = 0.0; uint32_t is = 0;
        for (int k = 0; k < N; k++) { s += a[i][k] * b[k][j]; is += ia[i][k] * ib[k][j]; }
        c[i][j] = s; ic[i][j] = is;
      }
    for (int i = 0; i < N; i++)
      for (int j = 0; j < N; j++) { a[i][j] = c[j][i] * 1e-3 + b[i][j]; ia[i][j] = ic[j][i] ^ ib[i][j]; }
    h = zmix(h, zhash(c, sizeof c) ^ zhash(ic, sizeof ic));
  }
  zout("matmul", h);
  return 0;
}

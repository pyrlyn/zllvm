/* Runtime kernel: enumerate permutations and count prefix reversals until the
   first element is 1 (integer, branchy, small arrays). */
#include "../common.h"

int main(int argc, char **argv) {
  int n = 8 + zscale(argc, argv); if (n > 12) n = 12;
  int perm[12], work[12], count[12], max_flips = 0, r = n; uint64_t checksum = 0, index = 0;
  for (int i = 0; i < n; i++) perm[i] = i;
  for (;;) {
    for (; r > 1; r--) count[r - 1] = r;
    if (perm[0] != 0) {
      int flips = 0, k;
      for (int i = 0; i < n; i++) work[i] = perm[i];
      while ((k = work[0]) != 0) {
        for (int i = 0, j = k; i < j; i++, j--) { int t = work[i]; work[i] = work[j]; work[j] = t; }
        flips++;
      }
      if (flips > max_flips) max_flips = flips;
      checksum += (index & 1) ? (uint64_t)-(int64_t)flips : (uint64_t)flips;
    }
    for (;;) {   /* next permutation by rotating prefixes */
      if (r == n) { zout("checksum", checksum); zout("max_flips", (uint64_t)max_flips); return 0; }
      int first = perm[0];
      for (int i = 0; i < r; i++) perm[i] = perm[i + 1];
      perm[r] = first;
      if (--count[r] > 0) break;
      r++;
    }
    index++;
  }
}

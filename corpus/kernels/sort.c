/* Runtime kernel: three hand-written sorts plus libc qsort through a comparator
   (compare-and-swap loops, recursion, indirect calls). */
#include "../common.h"

static void insertion(uint64_t *v, size_t n) {
  for (size_t i = 1; i < n; i++) { uint64_t x = v[i]; size_t j = i; while (j > 0 && v[j - 1] > x) { v[j] = v[j - 1]; j--; } v[j] = x; }
}

static void quick(uint64_t *v, size_t n) {
  while (n > 16) {
    uint64_t x = v[0], y = v[n / 2], z = v[n - 1], pivot = x < y ? (y < z ? y : x < z ? z : x) : (x < z ? x : y < z ? z : y);
    size_t i = 0, j = n - 1;
    for (;;) {
      while (v[i] < pivot) i++;
      while (v[j] > pivot) j--;
      if (i >= j) break;
      uint64_t t = v[i]; v[i] = v[j]; v[j] = t; i++; j--;
    }
    size_t left = j + 1;
    if (left < n - left) { quick(v, left); v += left; n -= left; } else { quick(v + left, n - left); n = left; }
  }
  insertion(v, n);
}

static void sift(uint64_t *v, size_t root, size_t n) {
  for (;;) {
    size_t child = 2 * root + 1; if (child >= n) return;
    if (child + 1 < n && v[child] < v[child + 1]) child++;
    if (v[root] >= v[child]) return;
    uint64_t t = v[root]; v[root] = v[child]; v[child] = t; root = child;
  }
}
static void heap(uint64_t *v, size_t n) {
  for (size_t i = n / 2; i-- > 0;) sift(v, i, n);
  for (size_t end = n; end-- > 1;) { uint64_t t = v[0]; v[0] = v[end]; v[end] = t; sift(v, 0, end); }
}

static void merge(uint64_t *v, uint64_t *tmp, size_t n) {
  if (n < 2) return;
  size_t mid = n / 2, i = 0, j = mid, k = 0;
  merge(v, tmp, mid); merge(v + mid, tmp, n - mid);
  while (i < mid && j < n) tmp[k++] = v[j] < v[i] ? v[j++] : v[i++];
  while (i < mid) tmp[k++] = v[i++];
  while (j < n) tmp[k++] = v[j++];
  memcpy(v, tmp, n * sizeof *v);
}

static int by_low_bits(const void *pa, const void *pb) {
  uint64_t a = *(const uint64_t *)pa & 0xffffff, b = *(const uint64_t *)pb & 0xffffff;
  return a < b ? -1 : a > b ? 1 : 0;
}

int main(int argc, char **argv) {
  size_t n = (size_t)40000 * (size_t)zscale(argc, argv); uint64_t seed = zu(12), h = 0;
  uint64_t *src = malloc(n * sizeof *src), *v = malloc(n * sizeof *v), *tmp = malloc(n * sizeof *tmp);
  if (!src || !v || !tmp) return 1;
  for (size_t i = 0; i < n; i++) src[i] = zrand(&seed) >> (i % 3 == 0 ? 40 : 0);   /* many duplicates in a third */
  memcpy(v, src, n * sizeof *v); quick(v, n); h = zmix(h, zhash(v, n * sizeof *v));
  memcpy(v, src, n * sizeof *v); heap(v, n); h = zmix(h, zhash(v, n * sizeof *v));
  memcpy(v, src, n * sizeof *v); merge(v, tmp, n); h = zmix(h, zhash(v, n * sizeof *v));
  memcpy(v, src, n * sizeof *v); qsort(v, n, sizeof *v, by_low_bits);
  uint64_t lows = 0; for (size_t i = 0; i < n; i++) lows = lows * 31 + (v[i] & 0xffffff);   /* order of equal keys is unspecified */
  zout("sorted", h); zout("qsort", lows);
  free(src); free(v); free(tmp);
  return 0;
}

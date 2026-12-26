/* Runtime kernel: escape-time iteration over a grid (double precision, data-dependent loop exits). */
#include "../common.h"

int main(int argc, char **argv) {
  int size = 96 * zscale(argc, argv), limit = 300; uint64_t total = 0, h = 0;
  double scale = zd(3.0) / (double)size;
  for (int y = 0; y < size; y++) {
    uint64_t row = 0;
    for (int x = 0; x < size; x++) {
      double cr = (double)x * scale - 2.25, ci = (double)y * scale - 1.5, zr = 0.0, zi = 0.0; int it = 0;
      while (it < limit && zr * zr + zi * zi <= 4.0) { double t = zr * zr - zi * zi + cr; zi = 2.0 * zr * zi + ci; zr = t; it++; }
      row += (uint64_t)it;
    }
    total += row; h = zmix(h, row);
  }
  zout("total", total); zout("rows", h);
  return 0;
}

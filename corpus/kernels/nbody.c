/* Runtime kernel: gravitational N-body integration (double precision, sqrt). */
#include "../common.h"
#include <math.h>

struct Body { double x, y, z, vx, vy, vz, m; };

static void advance(struct Body *b, int n, double dt) {
  for (int i = 0; i < n; i++)
    for (int j = i + 1; j < n; j++) {
      double dx = b[i].x - b[j].x, dy = b[i].y - b[j].y, dz = b[i].z - b[j].z;
      double d2 = dx * dx + dy * dy + dz * dz, mag = dt / (d2 * sqrt(d2));
      b[i].vx -= dx * b[j].m * mag; b[i].vy -= dy * b[j].m * mag; b[i].vz -= dz * b[j].m * mag;
      b[j].vx += dx * b[i].m * mag; b[j].vy += dy * b[i].m * mag; b[j].vz += dz * b[i].m * mag;
    }
  for (int i = 0; i < n; i++) { b[i].x += dt * b[i].vx; b[i].y += dt * b[i].vy; b[i].z += dt * b[i].vz; }
}

static double energy(const struct Body *b, int n) {
  double e = 0.0;
  for (int i = 0; i < n; i++) {
    e += 0.5 * b[i].m * (b[i].vx * b[i].vx + b[i].vy * b[i].vy + b[i].vz * b[i].vz);
    for (int j = i + 1; j < n; j++) {
      double dx = b[i].x - b[j].x, dy = b[i].y - b[j].y, dz = b[i].z - b[j].z;
      e -= b[i].m * b[j].m / sqrt(dx * dx + dy * dy + dz * dz);
    }
  }
  return e;
}

int main(int argc, char **argv) {
  struct Body b[6] = {
    {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 40.0},      {5.0, -1.0, 0.2, 0.6, 2.7, -0.03, 0.04},
    {8.5, 4.0, -0.4, -1.0, 1.8, 0.02, 0.011},  {13.0, -15.0, -0.2, 1.1, 0.9, -0.01, 0.0017},
    {15.5, -26.0, 0.2, 0.98, 0.6, -0.03, 0.002}, {-3.0, 2.0, 0.5, -1.9, -2.6, 0.1, 0.0005}};
  int steps = 20000 * zscale(argc, argv);
  for (int i = 0; i < 6; i++) b[i].m = zd(b[i].m);
  zout("energy_before", zdbits(energy(b, 6)));
  for (int s = 0; s < steps; s++) advance(b, 6, 0.01);
  zout("energy_after", zdbits(energy(b, 6)));
  zout("position", zdbits(b[1].x) ^ zdbits(b[2].y) ^ zdbits(b[5].z));
  return 0;
}

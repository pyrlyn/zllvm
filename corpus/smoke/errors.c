/* Error paths: errno, signal delivery and return, non-local exit from a
   handler, atexit ordering and a non-zero exit status (expected status: 3). */
#include "../common.h"
#include <errno.h>
#include <setjmp.h>
#include <signal.h>

static volatile sig_atomic_t handled;
static sigjmp_buf sjb;

static void on_usr1(int sig) { handled += sig == SIGUSR1 ? 1 : 100; }
static void on_usr2(int sig) { siglongjmp(sjb, sig); }

static void exit_first(void) { puts("atexit registered first, runs last"); }
static void exit_second(void) { puts("atexit registered second, runs first"); fflush(stdout); }

ZNOINLINE static uint64_t errno_checks(void) {
  uint64_t h = 0;
  errno = 0; FILE *f = fopen("/nonexistent/zllvm/corpus", "r"); h = zmix(h, (uint64_t)(f == 0) * 2 + (errno == ENOENT));
  if (f) fclose(f);
  errno = 0; long v = strtol("99999999999999999999999", 0, 10); h = zmix(h, (uint64_t)(errno == ERANGE) + (uint64_t)v);
  errno = 0; v = strtol("-42zz", 0, 10); h = zmix(h, (uint64_t)(errno == 0) + (uint64_t)v);
  return h;
}

ZNOINLINE static uint64_t signal_checks(uint64_t r) {
  struct sigaction sa; memset(&sa, 0, sizeof sa); sigemptyset(&sa.sa_mask);
  /* Live values in callee-saved and floating-point registers must survive the handler. */
  uint64_t a = r * 3, b = r ^ 0xabcdef, c = r >> 7; double x = (double)(r & 0xfff) * 0.25, y = x * x + 1.0;
  sa.sa_handler = on_usr1; if (sigaction(SIGUSR1, &sa, 0) != 0) return 1;
  for (int i = 0; i < 5; i++) raise(SIGUSR1);
  sa.sa_handler = on_usr2; if (sigaction(SIGUSR2, &sa, 0) != 0) return 2;
  volatile uint64_t stage = 10;
  int sig = sigsetjmp(sjb, 1);   /* saves the signal mask, so SIGUSR2 can be raised again */
  if (sig == 0) { stage = 20; raise(SIGUSR2); stage = 99; }
  else if (stage == 20) { stage = 30; if (sigsetjmp(sjb, 1) == 0) raise(SIGUSR2); else stage = 40; }
  return zmix(zmix(zmix(a + b + c, zdbits(x + y)), stage), (uint64_t)handled);
}

int main(int argc, char **argv) {
  uint64_t seed = zu(13), h = 0;
  if (atexit(exit_first) != 0 || atexit(exit_second) != 0) return 1;
  for (int i = 0; i < 20 * zscale(argc, argv); i++) { handled = 0; h = zmix(h, signal_checks(zrand(&seed))); }
  zout("errno", errno_checks()); zout("signals", h);
  exit(3);
}

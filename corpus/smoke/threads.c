/* Threads: per-thread TLS, atomics under contention, mutex-protected state.
   Results are schedule-independent. */
#include "../common.h"
#include <pthread.h>
#include <stdatomic.h>

enum { NTHREADS = 6 };
static _Atomic uint64_t shared_sum;
static _Atomic uint32_t cas_counter;
static uint64_t locked_total;
static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static _Thread_local uint64_t tls_acc = 3;
static _Thread_local unsigned char tls_buf[256];

struct Job { int id; int iters; uint64_t result; };

static void *worker(void *arg) {
  struct Job *job = (struct Job *)arg;
  uint64_t seed = zu((uint64_t)job->id * 1000 + 1), local = 0;
  for (int i = 0; i < job->iters; i++) {
    uint64_t r = zrand(&seed);
    tls_acc += r & 0xff; tls_buf[r & 255]++;
    atomic_fetch_add_explicit(&shared_sum, r & 0xffff, memory_order_relaxed);
    uint32_t old = atomic_load(&cas_counter);
    while (!atomic_compare_exchange_weak(&cas_counter, &old, old + 1)) {}
    pthread_mutex_lock(&lock); locked_total += r >> 48; pthread_mutex_unlock(&lock);
    local = zmix(local, r);
  }
  job->result = zmix(local, tls_acc + zhash(tls_buf, sizeof tls_buf));
  return job;
}

int main(int argc, char **argv) {
  int iters = 2000 * zscale(argc, argv);
  pthread_t th[NTHREADS]; struct Job jobs[NTHREADS]; uint64_t h = 0;
  for (int i = 0; i < NTHREADS; i++) {
    jobs[i].id = i; jobs[i].iters = iters; jobs[i].result = 0;
    if (pthread_create(&th[i], 0, worker, &jobs[i]) != 0) { puts("pthread_create failed"); return 1; }
  }
  for (int i = 0; i < NTHREADS; i++) {
    void *ret = 0;
    if (pthread_join(th[i], &ret) != 0 || ret != &jobs[i]) { puts("pthread_join failed"); return 1; }
    h = zmix(h, jobs[i].result);
  }
  zout("per_thread", h); zout("atomic_sum", atomic_load(&shared_sum)); zout("cas", atomic_load(&cas_counter));
  zout("locked", locked_total); zout("main_tls", tls_acc);
  return 0;
}

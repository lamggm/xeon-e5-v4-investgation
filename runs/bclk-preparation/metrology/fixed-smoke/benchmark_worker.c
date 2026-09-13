#define _GNU_SOURCE
#include <errno.h>
#include <inttypes.h>
#include <math.h>
#include <sched.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

#define VERSION "scalar-batch-v1"
#define EXPECTED UINT32_C(4142101520)
#define MAX_SAMPLES 65536
static volatile uint32_t seed = UINT32_C(0x12345678);
struct sample { uint64_t ws, we, ts, te, blocks; };

static uint64_t now(clockid_t clock) {
    struct timespec ts;
    if (clock_gettime(clock, &ts)) { perror("clock_gettime"); exit(4); }
    return (uint64_t)ts.tv_sec * UINT64_C(1000000000) + (uint64_t)ts.tv_nsec;
}
__attribute__((noinline)) static uint32_t scalar_block(void) {
    uint32_t x = seed;
    for (unsigned i = 0; i < 4096; ++i) {
        x ^= x << 13; x ^= x >> 17; x ^= x << 5;
    }
    return x;
}
static uint64_t count(const char *s, uint64_t max) {
    char *end; errno = 0;
    if (!*s || strspn(s, "0123456789") != strlen(s)) exit(2);
    unsigned long long n = strtoull(s, &end, 10);
    if (errno || *end || !n || n > max) exit(2);
    return n;
}
static void mask(const cpu_set_t *set) {
    int first = 1;
    putchar('[');
    for (int cpu = 0; cpu < CPU_SETSIZE; ++cpu)
        if (CPU_ISSET(cpu, set)) { printf("%s%d", first ? "" : ",", cpu); first = 0; }
    putchar(']');
}
static void timing(const struct sample *s) {
    printf("\"wall_start_ns\":%" PRIu64 ",\"wall_end_ns\":%" PRIu64
           ",\"thread_start_ns\":%" PRIu64 ",\"thread_end_ns\":%" PRIu64
           ",\"blocks\":%" PRIu64 ",\"result\":%" PRIu32 ",\"verified\":true",
           s->ws, s->we, s->ts, s->te, s->blocks, EXPECTED);
}
int main(int argc, char **argv) {
    if ((argc != 5 && argc != 6) || strcmp(argv[3], "--batch")) return 2;
    int duration = !strcmp(argv[1], "--seconds");
    if (!duration && strcmp(argv[1], "--blocks")) return 2;
    int inject = argc == 6 && !strcmp(argv[5], "--inject-error");
    if (argc == 6 && !inject) return 2;
    uint64_t target = 0, duration_ns = 0, batch = count(argv[4], 256);
    if (duration) {
        char *end; errno = 0;
        if (strspn(argv[2], "0123456789.") != strlen(argv[2])) return 2;
        double seconds = strtod(argv[2], &end);
        if (errno || !*argv[2] || *end || !isfinite(seconds) || seconds < 0.001 || seconds > 0.25) return 2;
        duration_ns = (uint64_t)(seconds * 1e9);
    } else target = count(argv[2], 4096);
    struct sample *samples = calloc(MAX_SAMPLES, sizeof *samples);
    if (!samples) return 4;
    cpu_set_t initial, final;
    if (sched_getaffinity(0, sizeof initial, &initial)) return 4;
    int cpu_start = sched_getcpu();
    if (cpu_start < 0) return 4;
    alarm(2);
    struct sample full = { .ws = now(CLOCK_MONOTONIC), .ts = now(CLOCK_THREAD_CPUTIME_ID) };
    uint64_t ws = full.ws, ts = full.ts, blocks = 0;
    unsigned n = 0;
    while (duration ? ws - full.ws < duration_ns : blocks < target) {
        if (n == MAX_SAMPLES) { free(samples); return 4; }
        uint64_t take = !duration && target - blocks < batch ? target - blocks : batch;
        for (uint64_t j = 0; j < take; ++j) {
            uint32_t result = scalar_block();
            if (inject) result ^= 1;
            if (result != EXPECTED) {
                printf("{\"type\":\"computation_error\",\"verified\":false,\"block\":%" PRIu64 ",\"result\":%" PRIu32 "}\n", blocks + j, result);
                free(samples); return 3;
            }
        }
        uint64_t te = now(CLOCK_THREAD_CPUTIME_ID), we = now(CLOCK_MONOTONIC);
        samples[n++] = (struct sample){ws, we, ts, te, take};
        ws = we; ts = te; blocks += take;
    }
    if (sched_getaffinity(0, sizeof final, &final)) return 4;
    int cpu_end = sched_getcpu();
    if (cpu_end < 0) return 4;
    full.te = now(CLOCK_THREAD_CPUTIME_ID); full.we = now(CLOCK_MONOTONIC); full.blocks = blocks;
    for (unsigned i = 0; i < n; ++i) {
        printf("{\"type\":\"batch\",\"seq\":%u,", i); timing(&samples[i]); puts("}");
    }
    printf("{\"type\":\"summary\",\"version\":\"%s\",\"mode\":\"%s\",\"requested_duration_ns\":%" PRIu64 ",\"sample_count\":%u,", VERSION, duration ? "duration" : "fixed", duration_ns, n);
    timing(&full);
    printf(",\"cpu_start\":%d,\"cpu_end\":%d,\"affinity_start\":", cpu_start, cpu_end);
    mask(&initial); printf(",\"affinity_end\":"); mask(&final); puts("}");
    free(samples);
    if (fflush(stdout) || ferror(stdout)) return 4;
    alarm(0);
    return 0;
}

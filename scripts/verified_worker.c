#define _GNU_SOURCE
#include <errno.h>
#include <inttypes.h>
#include <sched.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

static volatile uint32_t seed = UINT32_C(0x12345678);
static double now(void) {
    struct timespec ts;
    if (clock_gettime(CLOCK_MONOTONIC, &ts)) { perror("clock_gettime"); exit(4); }
    return (double)ts.tv_sec + (double)ts.tv_nsec / 1e9;
}
__attribute__((noinline)) static uint32_t scalar_block(void) {
    uint32_t x = seed;
    for (unsigned i = 0; i < 4096; ++i) {
        x ^= x << 13; x ^= x >> 17; x ^= x << 5;
    }
    return x;
}
__attribute__((noinline)) static double sse2_block(void) {
    volatile double x = 1.0;
    for (unsigned i = 0; i < 4096; ++i) { x = x * 0.5; x = x * 2.0; }
    return x;
}
int main(int argc, char **argv) {
    if (argc != 3 && argc != 4) return 2;
    int scalar = strcmp(argv[1], "scalar") == 0;
    if (!scalar && strcmp(argv[1], "sse2")) return 2;
    int inject = argc == 4 && strcmp(argv[3], "--inject-error") == 0;
    if (argc == 4 && !inject) return 2;
    char *end = NULL; errno = 0;
    long seconds = strtol(argv[2], &end, 10);
    if (errno || *end || !*argv[2] || (seconds != 0 && seconds != 3 && seconds != 5)) return 2;
    cpu_set_t affinity;
    if (sched_getaffinity(0, sizeof affinity, &affinity)) return 4;
    alarm((unsigned)seconds + 1);
    double start = now(), result = 0;
    uint64_t blocks = 0;
    do {
        result = scalar ? (double)scalar_block() : sse2_block();
        if (inject) result += 1.0;
        if (result != (scalar ? 4142101520.0 : 1.0)) {
            fprintf(stderr, "COMPUTATION_ERROR kind=%s block=%" PRIu64 " result=%.17g\n", argv[1], blocks, result);
            return 3;
        }
        ++blocks;
    } while (now() - start < (double)seconds);
    alarm(0);
    printf("{\"kind\":\"%s\",\"verified\":true,\"blocks\":%" PRIu64 ",\"result\":%.17g,\"elapsed\":%.9f,\"affinity\":[",
           argv[1], blocks, result, now() - start);
    int first = 1;
    for (int cpu = 0; cpu < CPU_SETSIZE; ++cpu) {
        if (CPU_ISSET(cpu, &affinity)) { printf("%s%d", first ? "" : ",", cpu); first = 0; }
    }
    puts("]}");
    return 0;
}

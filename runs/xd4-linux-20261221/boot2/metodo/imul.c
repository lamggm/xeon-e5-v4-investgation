// Carga escalar curta. Sem MSR, sem AVX, sem acesso a arquivo ou dispositivo.
#define _GNU_SOURCE
#include <inttypes.h>
#include <signal.h>
#include <sched.h>
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <time.h>
#include <unistd.h>
#include <sys/prctl.h>
static uint64_t ns(void) {
    struct timespec t;
    if (clock_gettime(CLOCK_MONOTONIC,&t)) _exit(30);
    return (uint64_t)t.tv_sec*1000000000+t.tv_nsec;
}
static uint64_t cycles(void) {
    unsigned lo, hi;
    __asm__ volatile("lfence; rdtsc; lfence" : "=a"(lo), "=d"(hi) :: "memory");
    return ((uint64_t)hi<<32)|lo;
}
static uint64_t ref(uint64_t k, uint64_t n){
    uint64_t x=1;
    for(;n;n>>=1,k*=k) if(n&1)x*=k;
    return x;
}
#define COUNT (65536u*8u)
__attribute__((noinline)) static uint64_t chain(uint64_t x){
    unsigned i=65536;
    __asm__ volatile (
        "1:\n\t.rept 8\n\timulq $1000003,%[x],%[x]\n\t.endr\n\t"
        "subl $1,%[i]\n\tjnz 1b"
        : [x] "+&r" (x), [i] "+r" (i) :: "cc");
    return x;
}
int main(int argc, char **argv){
    if(argc!=3||getuid()==0||geteuid()==0)return 1;
    int cpu=atoi(argv[1]),ms=atoi(argv[2]);
    if(cpu<0||cpu>27||ms<200||ms>6000)return 2;
    alarm(10);
    if(prctl(PR_SET_PDEATHSIG,SIGTERM)||getppid()==1)return 3;
    cpu_set_t set;
    CPU_ZERO(&set);CPU_SET(cpu,&set);
    if(sched_setaffinity(0,sizeof(set),&set)||sched_getcpu()!=cpu)return 4;
    uint64_t y=0x123456789abcdef1ull+2*cpu, init=y, factor=ref(1000003,COUNT);
    puts("pronto");fflush(stdout);
    if(getchar()!='X')return 5;
    uint64_t n=0, start=ns(), tsc0=cycles(),end=start;
    do {
        uint64_t z=chain(y);
        if(z!=y*factor)return 6;
        y=z;n+=COUNT;end=ns();
    }while(end-start<(uint64_t)ms*1000000);
    uint64_t dt=cycles()-tsc0;
    if(sched_getcpu()!=cpu || init*ref(1000003,n)!=y)return 7;
    printf("{\"cpu\":%d,\"n\":%"PRIu64",\"ns\":%"PRIu64",\"tsc\":%"PRIu64",\"seed\":%"PRIu64",\"result\":%"PRIu64"}\n",cpu,n,end-start,dt,init,y);
    return 0;
}

// Relógios somente para leitura. Destinado à XD4 deste boot.
#define _GNU_SOURCE
#include <sched.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/io.h>
#include <sys/mman.h>
#include <unistd.h>
#include <fcntl.h>
#include <time.h>
typedef uint64_t U;
typedef uint32_t I;
static inline U ts(void){
    I a,d;
    __asm__ volatile("lfence;rdtsc;lfence":"=a"(a),"=d"(d)::"memory");
    return (U)d<<32|a;
}
typedef struct {I a,clk,dt;} Pair;
enum {N=65536};
static Pair v[N];
int main(void){
    cpu_set_t set;
    CPU_ZERO(&set);CPU_SET(1,&set);
    if(sched_setaffinity(0,sizeof(set),&set)||ioperm(0x408,4,1)) return 1;
    int f=open("/dev/hpet",O_RDONLY);
    if(f<0)return 2;
    volatile U *hp=mmap(NULL,4096,PROT_READ,MAP_SHARED,f,0);
    if(hp==MAP_FAILED||(hp[0]>>32)!=69841279)return 3;
    I seed=17;
    for(int r=0;r<8;r++){
        I pm=r&1, mask=pm?0xffffff:0xffffffff;
        I c0=0;
        U t0=ts();
        for(int i=0;i<N;i++){
            U a=ts();
            I c=pm?inl(0x408):(I)hp[0xf0/8];
            U b=ts();
            if(b-t0>1000000000ULL||b<a)return 4;
            if(!i)c0=c;
            v[i]=(Pair){(I)(a-t0),(c-c0)&mask,(I)(b-a)};
            if(r>=4){
                seed=1664525*seed+1013904223;
                for(I j=seed>>27;j;j--) __asm__ volatile("pause":::"memory");
            }
        }
        if(v[N-1].clk==0||fwrite(v,sizeof(Pair),N,stdout)!=N)return 5;
        struct timespec delay={0,30000000};
        if(nanosleep(&delay,NULL))return 6;
    }
    return !!fflush(stdout);
}

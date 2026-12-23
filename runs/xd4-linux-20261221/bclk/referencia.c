#define _GNU_SOURCE
#include <sched.h>
#include <stdint.h>
#include <stdio.h>
#include <sys/io.h>
#include <sys/mman.h>
#include <unistd.h>
#include <fcntl.h>
#include <inttypes.h>
#include <time.h>
typedef uint64_t U;
static U ticks(void){
    uint32_t a,d;
    __asm__ volatile("lfence;rdtsc;lfence":"=a"(a),"=d"(d)::"memory");
    return (U)d<<32|a;
}
typedef struct {U t,h,span;uint32_t pm;} Pair;
static Pair edge(volatile U *hp){
    Pair best={.span=UINT64_MAX};
    for(int k=0;k<8;k++){
        U a=ticks();
        uint32_t pm=inl(0x408)&0xffffff;
        U h=hp?hp[0xf0/8]:0;
        U b=ticks();
        if(b-a<best.span)best=(Pair){(a+b)/2,h,b-a,pm};
    }
    return best;
}
int main(void){
    cpu_set_t set;CPU_ZERO(&set);CPU_SET(1,&set);
    if(sched_setaffinity(0,sizeof(set),&set)||ioperm(0x408,4,1))return 1;
    int f=open("/dev/hpet",O_RDONLY);
    volatile U *hp=f<0?NULL:mmap(NULL,4096,PROT_READ,MAP_SHARED,f,0);
    if(hp==MAP_FAILED)hp=NULL;
    U fs=hp?(hp[0]>>32):0;
    printf("pm_ticks,hpet_ticks,period_fs,tsc_ticks,edge_max_cycles,tsc_pm_mhz,bclk_pm_mhz,tsc_hpet_mhz,bclk_hpet_mhz\n");
    for(int k=0;k<7;k++){
        Pair a=edge(hp);
        struct timespec delay={0,400000000};
        if(nanosleep(&delay,NULL))return 2;
        Pair b=edge(hp);
        uint32_t pm=(b.pm-a.pm)&0xffffff;
        if(pm<1400000||pm>2000000)return 3;
        U h=(uint32_t)(b.h-a.h);
        double t=(b.t-a.t)*3.579545/pm, th=fs&&h?(b.t-a.t)*1e9/h/fs:0;
        printf("%u,%"PRIu64",%"PRIu64",%"PRIu64",%"PRIu64",%.6f,%.6f,%.6f,%.6f\n",pm,h,fs,b.t-a.t,a.span>b.span?a.span:b.span,t,t/24,th,th/24);
    }
    return 0;
}

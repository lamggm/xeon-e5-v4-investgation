#define _GNU_SOURCE
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <sched.h>
#include <inttypes.h>
#include <time.h>
#include <unistd.h>
#include <signal.h>
#include <sys/prctl.h>
#include <pthread.h>

typedef uint64_t U;
enum { W=5, N=8192*8, STEP=250000000 };
static U ns(int clock){
    struct timespec ts;
    if(clock_gettime(clock,&ts)) _exit(31);
    return (U)ts.tv_sec*1000000000+ts.tv_nsec;
}
static U ticks(void){
    unsigned a,d;
    __asm__ volatile("lfence;rdtsc;lfence":"=a"(a),"=d"(d)::"memory");
    return ((U)d<<32)|a;
}
static inline U block(U x){
    unsigned k=8192;
    __asm__ volatile("1:\n.rept 8\nimulq $1000003,%[x],%[x]\n.endr\nsubl $1,%[k]\njnz 1b"
        :[x]"+&r"(x),[k]"+r"(k)::"cc");
    return x;
}
typedef struct {U start,end,cycles,running,count,result;} Sample;
static Sample rows[28][W];
static pthread_barrier_t ready,go;
static U start;
static void *work(void *arg){
    int i=(int)(uintptr_t)arg;
    cpu_set_t cpus;
    CPU_ZERO(&cpus); CPU_SET(i,&cpus);
    if(sched_setaffinity(0,sizeof(cpus),&cpus)||sched_getcpu()!=i)_exit(2);
    U f=1000003;
    for(int k=0;k<16;k++) f*=f;
    pthread_barrier_wait(&ready);
    pthread_barrier_wait(&go);
    struct timespec t={start/1000000000,start%1000000000};
    if(clock_nanosleep(CLOCK_MONOTONIC,TIMER_ABSTIME,&t,0))_exit(3);
    for(int j=0;j<W;j++){
        Sample *s=&rows[i][j];
        U limit=start+(U)(j+1)*STEP, x=0x123456789abcdef1ULL+2*i+64*j;
        s->start=ns(CLOCK_MONOTONIC);
        U now=s->start, c=ns(CLOCK_THREAD_CPUTIME_ID), a=ticks();
        while(now<limit){
            U v=block(x);
            if(v!=x*f)_exit(4);
            x=v;
            s->count+=N;
            now=ns(CLOCK_MONOTONIC);
        }
        s->cycles=ticks()-a; s->running=ns(CLOCK_THREAD_CPUTIME_ID)-c;
        s->end=now; s->result=x;
        if(sched_getcpu()!=i || !s->count)_exit(5);
    }
    return NULL;
}
int main(int argc,char **argv){
    if(argc!=2||getuid()==0||geteuid()==0||prctl(PR_SET_PDEATHSIG,SIGTERM)||getppid()==1)return 1;
    alarm(6);
    unsigned long mask=strtoul(argv[1],NULL,16);
    if(!mask||mask>>28)return 6;
    pthread_t workers[28];
    int n=__builtin_popcountl(mask);
    if(pthread_barrier_init(&ready,NULL,n+1)||pthread_barrier_init(&go,NULL,n+1))return 7;
    for(int i=0;i<28;i++)if(mask>>i&1)
        if(pthread_create(&workers[i],NULL,work,(void *)(uintptr_t)i))return 8;
    pthread_barrier_wait(&ready);
    puts("ok");fflush(stdout);
    if(scanf("%"SCNu64,&start)!=1)return 9;
    U now=ns(CLOCK_MONOTONIC);
    if(start<now||start>now+300000000)return 10;
    pthread_barrier_wait(&go);
    for(int i=0;i<28;i++)if(mask>>i&1){
        if(pthread_join(workers[i],NULL))return 11;
        for(int j=0;j<W;j++){
            Sample *s=&rows[i][j];
            printf("%d %d %"PRIu64" %"PRIu64" %"PRIu64" %"PRIu64" %"PRIu64" %"PRIu64"\n",
                i,j,s->start,s->end,s->cycles,s->running,s->count,s->result);
        }
    }
    return 0;
}

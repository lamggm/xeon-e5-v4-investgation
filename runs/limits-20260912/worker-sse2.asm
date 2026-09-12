
scripts/verified_worker:     file format elf64-x86-64


Disassembly of section .init:

Disassembly of section .plt:

Disassembly of section .text:

0000000000001680 <sse2_block>:
    1680:	48 8b 05 41 0a 00 00 	mov    0xa41(%rip),%rax        # 20c8 <_IO_stdin_used+0xc8>
    1687:	f2 0f 10 0d 41 0a 00 	movsd  0xa41(%rip),%xmm1        # 20d0 <_IO_stdin_used+0xd0>
    168e:	00 
    168f:	48 89 44 24 f8       	mov    %rax,-0x8(%rsp)
    1694:	b8 00 10 00 00       	mov    $0x1000,%eax
    1699:	66 0f 1f 44 00 00    	nopw   0x0(%rax,%rax,1)
    169f:	66 66 2e 0f 1f 84 00 	data16 cs nopw 0x0(%rax,%rax,1)
    16a6:	00 00 00 00 
    16aa:	66 66 2e 0f 1f 84 00 	data16 cs nopw 0x0(%rax,%rax,1)
    16b1:	00 00 00 00 
    16b5:	66 66 2e 0f 1f 84 00 	data16 cs nopw 0x0(%rax,%rax,1)
    16bc:	00 00 00 00 
    16c0:	f2 0f 10 44 24 f8    	movsd  -0x8(%rsp),%xmm0
    16c6:	f2 0f 59 c1          	mulsd  %xmm1,%xmm0
    16ca:	f2 0f 11 44 24 f8    	movsd  %xmm0,-0x8(%rsp)
    16d0:	f2 0f 10 44 24 f8    	movsd  -0x8(%rsp),%xmm0
    16d6:	f2 0f 58 c0          	addsd  %xmm0,%xmm0
    16da:	f2 0f 11 44 24 f8    	movsd  %xmm0,-0x8(%rsp)
    16e0:	83 e8 01             	sub    $0x1,%eax
    16e3:	75 db                	jne    16c0 <sse2_block+0x40>
    16e5:	f2 0f 10 44 24 f8    	movsd  -0x8(%rsp),%xmm0
    16eb:	c3                   	ret

Disassembly of section .fini:

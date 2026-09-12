
scripts/verified_worker:     file format elf64-x86-64


Disassembly of section .init:

Disassembly of section .plt:

Disassembly of section .text:

0000000000001640 <scalar_block>:
    1640:	8b 05 2a 2a 00 00    	mov    0x2a2a(%rip),%eax        # 4070 <seed>
    1646:	b9 00 10 00 00       	mov    $0x1000,%ecx
    164b:	66 2e 0f 1f 84 00 00 	cs nopw 0x0(%rax,%rax,1)
    1652:	00 00 00 
    1655:	66 66 2e 0f 1f 84 00 	data16 cs nopw 0x0(%rax,%rax,1)
    165c:	00 00 00 00 
    1660:	89 c2                	mov    %eax,%edx
    1662:	c1 e2 0d             	shl    $0xd,%edx
    1665:	31 d0                	xor    %edx,%eax
    1667:	89 c2                	mov    %eax,%edx
    1669:	c1 ea 11             	shr    $0x11,%edx
    166c:	31 c2                	xor    %eax,%edx
    166e:	89 d0                	mov    %edx,%eax
    1670:	c1 e0 05             	shl    $0x5,%eax
    1673:	31 d0                	xor    %edx,%eax
    1675:	83 e9 01             	sub    $0x1,%ecx
    1678:	75 e6                	jne    1660 <scalar_block+0x20>
    167a:	c3                   	ret

Disassembly of section .fini:

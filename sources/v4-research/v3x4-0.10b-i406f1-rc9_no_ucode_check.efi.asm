
/home/lamggm/.cache/xeon-v4-research/v3x4-0.10b-i406f1-rc9_no_ucode_check.efi:     file format pei-x86-64


Disassembly of section .text:

0000000000000280 <.text>:
     280:	53                   	push   rbx
     281:	89 c8                	mov    eax,ecx
     283:	50                   	push   rax
     284:	52                   	push   rdx
     285:	0f a2                	cpuid
     287:	4d 85 c9             	test   r9,r9
     28a:	74 03                	je     0x28f
     28c:	41 89 09             	mov    DWORD PTR [r9],ecx
     28f:	59                   	pop    rcx
     290:	e3 02                	jrcxz  0x294
     292:	89 01                	mov    DWORD PTR [rcx],eax
     294:	4c 89 c1             	mov    rcx,r8
     297:	e3 02                	jrcxz  0x29b
     299:	89 19                	mov    DWORD PTR [rcx],ebx
     29b:	48 8b 4c 24 38       	mov    rcx,QWORD PTR [rsp+0x38]
     2a0:	e3 02                	jrcxz  0x2a4
     2a2:	89 11                	mov    DWORD PTR [rcx],edx
     2a4:	58                   	pop    rax
     2a5:	5b                   	pop    rbx
     2a6:	c3                   	ret
     2a7:	cc                   	int3
     2a8:	48 83 ec 28          	sub    rsp,0x28
     2ac:	48 8b 42 60          	mov    rax,QWORD PTR [rdx+0x60]
     2b0:	48 89 05 71 26 00 00 	mov    QWORD PTR [rip+0x2671],rax        # 0x2928
     2b7:	48 8b 42 58          	mov    rax,QWORD PTR [rdx+0x58]
     2bb:	48 89 05 76 26 00 00 	mov    QWORD PTR [rip+0x2676],rax        # 0x2938
     2c2:	48 89 0d 67 26 00 00 	mov    QWORD PTR [rip+0x2667],rcx        # 0x2930
     2c9:	48 89 15 50 26 00 00 	mov    QWORD PTR [rip+0x2650],rdx        # 0x2920
     2d0:	e8 07 00 00 00       	call   0x2dc
     2d5:	48 83 c4 28          	add    rsp,0x28
     2d9:	c3                   	ret
     2da:	cc                   	int3
     2db:	cc                   	int3
     2dc:	40 53                	rex push rbx
     2de:	48 83 ec 40          	sub    rsp,0x40
     2e2:	48 8b 42 40          	mov    rax,QWORD PTR [rdx+0x40]
     2e6:	48 8b da             	mov    rbx,rdx
     2e9:	48 8d 15 70 1a 00 00 	lea    rdx,[rip+0x1a70]        # 0x1d60
     2f0:	48 8b c8             	mov    rcx,rax
     2f3:	ff 50 08             	call   QWORD PTR [rax+0x8]
     2f6:	48 85 c0             	test   rax,rax
     2f9:	0f 88 f6 00 00 00    	js     0x3f5
     2ff:	41 b9 02 00 00 00    	mov    r9d,0x2
     305:	4c 8d 05 e4 1a 00 00 	lea    r8,[rip+0x1ae4]        # 0x1df0
     30c:	48 8d 15 05 1b 00 00 	lea    rdx,[rip+0x1b05]        # 0x1e18
     313:	48 8d 0d 2e 1b 00 00 	lea    rcx,[rip+0x1b2e]        # 0x1e48
     31a:	e8 3d 0c 00 00       	call   0xf5c
     31f:	48 8b cb             	mov    rcx,rbx
     322:	e8 f5 00 00 00       	call   0x41c
     327:	48 85 c0             	test   rax,rax
     32a:	0f 88 c5 00 00 00    	js     0x3f5
     330:	48 8b 0d 11 26 00 00 	mov    rcx,QWORD PTR [rip+0x2611]        # 0x2948
     337:	48 81 c1 30 03 00 00 	add    rcx,0x330
     33e:	e8 a1 01 00 00       	call   0x4e4
     343:	48 85 c0             	test   rax,rax
     346:	0f 88 a9 00 00 00    	js     0x3f5
     34c:	e8 47 02 00 00       	call   0x598
     351:	48 85 c0             	test   rax,rax
     354:	0f 88 9b 00 00 00    	js     0x3f5
     35a:	48 8b 15 ff 25 00 00 	mov    rdx,QWORD PTR [rip+0x25ff]        # 0x2960
     361:	eb 79                	jmp    0x3dc
     363:	48 69 c2 98 01 00 00 	imul   rax,rdx,0x198
     36a:	4c 8b 84 08 80 01 00 	mov    r8,QWORD PTR [rax+rcx*1+0x180]
     371:	00 
     372:	4c 39 81 38 03 00 00 	cmp    QWORD PTR [rcx+0x338],r8
     379:	75 09                	jne    0x384
     37b:	33 c9                	xor    ecx,ecx
     37d:	e8 46 06 00 00       	call   0x9c8
     382:	eb 47                	jmp    0x3cb
     384:	48 8b 05 cd 25 00 00 	mov    rax,QWORD PTR [rip+0x25cd]        # 0x2958
     38b:	48 8d 15 36 06 00 00 	lea    rdx,[rip+0x636]        # 0x9c8
     392:	48 83 64 24 30 00    	and    QWORD PTR [rsp+0x30],0x0
     398:	45 33 c9             	xor    r9d,r9d
     39b:	48 83 64 24 28 00    	and    QWORD PTR [rsp+0x28],0x0
     3a1:	48 8b c8             	mov    rcx,rax
     3a4:	48 c7 44 24 20 40 42 	mov    QWORD PTR [rsp+0x20],0xf4240
     3ab:	0f 00 
     3ad:	ff 50 18             	call   QWORD PTR [rax+0x18]
     3b0:	48 85 c0             	test   rax,rax
     3b3:	79 16                	jns    0x3cb
     3b5:	48 8b 15 a4 25 00 00 	mov    rdx,QWORD PTR [rip+0x25a4]        # 0x2960
     3bc:	48 8d 0d cd 1a 00 00 	lea    rcx,[rip+0x1acd]        # 0x1e90
     3c3:	4c 8b c0             	mov    r8,rax
     3c6:	e8 91 0b 00 00       	call   0xf5c
     3cb:	48 8b 15 8e 25 00 00 	mov    rdx,QWORD PTR [rip+0x258e]        # 0x2960
     3d2:	48 ff c2             	inc    rdx
     3d5:	48 89 15 84 25 00 00 	mov    QWORD PTR [rip+0x2584],rdx        # 0x2960
     3dc:	48 8b 0d 65 25 00 00 	mov    rcx,QWORD PTR [rip+0x2565]        # 0x2948
     3e3:	48 8b 81 30 03 00 00 	mov    rax,QWORD PTR [rcx+0x330]
     3ea:	48 3b 10             	cmp    rdx,QWORD PTR [rax]
     3ed:	0f 82 70 ff ff ff    	jb     0x363
     3f3:	eb 07                	jmp    0x3fc
     3f5:	48 8b 0d 4c 25 00 00 	mov    rcx,QWORD PTR [rip+0x254c]        # 0x2948
     3fc:	80 b9 40 03 00 00 01 	cmp    BYTE PTR [rcx+0x340],0x1
     403:	75 0c                	jne    0x411
     405:	48 8d 0d 04 1b 00 00 	lea    rcx,[rip+0x1b04]        # 0x1f10
     40c:	e8 4b 0b 00 00       	call   0xf5c
     411:	33 c0                	xor    eax,eax
     413:	48 83 c4 40          	add    rsp,0x40
     417:	5b                   	pop    rbx
     418:	c3                   	ret
     419:	cc                   	int3
     41a:	cc                   	int3
     41b:	cc                   	int3
     41c:	48 89 5c 24 08       	mov    QWORD PTR [rsp+0x8],rbx
     421:	55                   	push   rbp
     422:	48 8b ec             	mov    rbp,rsp
     425:	48 83 ec 30          	sub    rsp,0x30
     429:	ba 48 03 00 00       	mov    edx,0x348
     42e:	c7 45 f0 05 a6 dd 3f 	mov    DWORD PTR [rbp-0x10],0x3fdda605
     435:	48 8b d9             	mov    rbx,rcx
     438:	c7 45 f4 6e a7 46 4f 	mov    DWORD PTR [rbp-0xc],0x4f46a76e
     43f:	c7 45 f8 ad 29 12 f4 	mov    DWORD PTR [rbp-0x8],0xf41229ad
     446:	c7 45 fc 53 1b 3d 08 	mov    DWORD PTR [rbp-0x4],0x83d1b53
     44d:	e8 52 0a 00 00       	call   0xea4
     452:	48 89 05 ef 24 00 00 	mov    QWORD PTR [rip+0x24ef],rax        # 0x2948
     459:	48 85 c0             	test   rax,rax
     45c:	75 0c                	jne    0x46a
     45e:	48 b8 09 00 00 00 00 	movabs rax,0x8000000000000009
     465:	00 00 80 
     468:	eb 6f                	jmp    0x4d9
     46a:	ba 48 03 00 00       	mov    edx,0x348
     46f:	48 8b c8             	mov    rcx,rax
     472:	e8 8d 09 00 00       	call   0xe04
     477:	4c 8b 5b 60          	mov    r11,QWORD PTR [rbx+0x60]
     47b:	4c 8d 05 d6 24 00 00 	lea    r8,[rip+0x24d6]        # 0x2958
     482:	33 d2                	xor    edx,edx
     484:	48 8d 4d f0          	lea    rcx,[rbp-0x10]
     488:	41 ff 93 40 01 00 00 	call   QWORD PTR [r11+0x140]
     48f:	48 8b d8             	mov    rbx,rax
     492:	48 85 c0             	test   rax,rax
     495:	79 14                	jns    0x4ab
     497:	48 8d 0d f2 1a 00 00 	lea    rcx,[rip+0x1af2]        # 0x1f90
     49e:	48 8b d3             	mov    rdx,rbx
     4a1:	e8 b6 0a 00 00       	call   0xf5c
     4a6:	48 8b c3             	mov    rax,rbx
     4a9:	eb 2e                	jmp    0x4d9
     4ab:	48 8b 05 a6 24 00 00 	mov    rax,QWORD PTR [rip+0x24a6]        # 0x2958
     4b2:	48 8b 15 8f 24 00 00 	mov    rdx,QWORD PTR [rip+0x248f]        # 0x2948
     4b9:	48 8b c8             	mov    rcx,rax
     4bc:	48 81 c2 38 03 00 00 	add    rdx,0x338
     4c3:	ff 50 30             	call   QWORD PTR [rax+0x30]
     4c6:	48 8b d8             	mov    rbx,rax
     4c9:	48 85 c0             	test   rax,rax
     4cc:	79 09                	jns    0x4d7
     4ce:	48 8d 0d 2b 1b 00 00 	lea    rcx,[rip+0x1b2b]        # 0x2000
     4d5:	eb c7                	jmp    0x49e
     4d7:	33 c0                	xor    eax,eax
     4d9:	48 8b 5c 24 40       	mov    rbx,QWORD PTR [rsp+0x40]
     4de:	48 83 c4 30          	add    rsp,0x30
     4e2:	5d                   	pop    rbp
     4e3:	c3                   	ret
     4e4:	48 89 5c 24 08       	mov    QWORD PTR [rsp+0x8],rbx
     4e9:	48 89 74 24 10       	mov    QWORD PTR [rsp+0x10],rsi
     4ee:	48 89 7c 24 18       	mov    QWORD PTR [rsp+0x18],rdi
     4f3:	41 56                	push   r14
     4f5:	48 83 ec 40          	sub    rsp,0x40
     4f9:	be 18 00 00 00       	mov    esi,0x18
     4fe:	4c 8b f1             	mov    r14,rcx
     501:	8b d6                	mov    edx,esi
     503:	e8 9c 09 00 00       	call   0xea4
     508:	33 ff                	xor    edi,edi
     50a:	48 8b d8             	mov    rbx,rax
     50d:	48 85 c0             	test   rax,rax
     510:	75 0c                	jne    0x51e
     512:	48 b8 09 00 00 00 00 	movabs rax,0x8000000000000009
     519:	00 00 80 
     51c:	eb 64                	jmp    0x582
     51e:	48 8b d6             	mov    rdx,rsi
     521:	48 8b cb             	mov    rcx,rbx
     524:	e8 db 08 00 00       	call   0xe04
     529:	48 8b 05 28 24 00 00 	mov    rax,QWORD PTR [rip+0x2428]        # 0x2958
     530:	48 8d 73 08          	lea    rsi,[rbx+0x8]
     534:	4c 8d 43 10          	lea    r8,[rbx+0x10]
     538:	48 8b d6             	mov    rdx,rsi
     53b:	48 8b c8             	mov    rcx,rax
     53e:	ff 10                	call   QWORD PTR [rax]
     540:	48 85 c0             	test   rax,rax
     543:	78 3d                	js     0x582
     545:	48 39 3e             	cmp    QWORD PTR [rsi],rdi
     548:	76 30                	jbe    0x57a
     54a:	48 8b 05 07 24 00 00 	mov    rax,QWORD PTR [rip+0x2407]        # 0x2958
     551:	4c 8d 44 24 20       	lea    r8,[rsp+0x20]
     556:	48 8b d7             	mov    rdx,rdi
     559:	48 8b c8             	mov    rcx,rax
     55c:	ff 50 08             	call   QWORD PTR [rax+0x8]
     55f:	48 8b 0b             	mov    rcx,QWORD PTR [rbx]
     562:	8b 44 24 2c          	mov    eax,DWORD PTR [rsp+0x2c]
     566:	48 3b c1             	cmp    rax,rcx
     569:	74 07                	je     0x572
     56b:	48 8d 41 01          	lea    rax,[rcx+0x1]
     56f:	48 89 03             	mov    QWORD PTR [rbx],rax
     572:	48 ff c7             	inc    rdi
     575:	48 3b 3e             	cmp    rdi,QWORD PTR [rsi]
     578:	72 d0                	jb     0x54a
     57a:	48 ff 03             	inc    QWORD PTR [rbx]
     57d:	33 c0                	xor    eax,eax
     57f:	49 89 1e             	mov    QWORD PTR [r14],rbx
     582:	48 8b 5c 24 50       	mov    rbx,QWORD PTR [rsp+0x50]
     587:	48 8b 74 24 58       	mov    rsi,QWORD PTR [rsp+0x58]
     58c:	48 8b 7c 24 60       	mov    rdi,QWORD PTR [rsp+0x60]
     591:	48 83 c4 40          	add    rsp,0x40
     595:	41 5e                	pop    r14
     597:	c3                   	ret
     598:	48 8b c4             	mov    rax,rsp
     59b:	48 89 58 08          	mov    QWORD PTR [rax+0x8],rbx
     59f:	48 89 70 10          	mov    QWORD PTR [rax+0x10],rsi
     5a3:	48 89 78 18          	mov    QWORD PTR [rax+0x18],rdi
     5a7:	4c 89 60 20          	mov    QWORD PTR [rax+0x20],r12
     5ab:	55                   	push   rbp
     5ac:	41 56                	push   r14
     5ae:	41 57                	push   r15
     5b0:	48 8d 68 a1          	lea    rbp,[rax-0x5f]
     5b4:	48 81 ec 90 00 00 00 	sub    rsp,0x90
     5bb:	48 8d 0d a6 1a 00 00 	lea    rcx,[rip+0x1aa6]        # 0x2068
     5c2:	e8 95 09 00 00       	call   0xf5c
     5c7:	4c 8b 0d 7a 23 00 00 	mov    r9,QWORD PTR [rip+0x237a]        # 0x2948
     5ce:	45 33 ff             	xor    r15d,r15d
     5d1:	4c 89 7d e7          	mov    QWORD PTR [rbp-0x19],r15
     5d5:	41 8b f7             	mov    esi,r15d
     5d8:	4c 89 7d ef          	mov    QWORD PTR [rbp-0x11],r15
     5dc:	41 8b ff             	mov    edi,r15d
     5df:	41 8b df             	mov    ebx,r15d
     5e2:	49 8b 81 30 03 00 00 	mov    rax,QWORD PTR [r9+0x330]
     5e9:	45 8d 67 01          	lea    r12d,[r15+0x1]
     5ed:	4c 39 78 08          	cmp    QWORD PTR [rax+0x8],r15
     5f1:	0f 86 da 00 00 00    	jbe    0x6d1
     5f7:	48 8b 05 5a 23 00 00 	mov    rax,QWORD PTR [rip+0x235a]        # 0x2958
     5fe:	4c 8d 45 f7          	lea    r8,[rbp-0x9]
     602:	48 8b d3             	mov    rdx,rbx
     605:	48 8b c8             	mov    rcx,rax
     608:	ff 50 08             	call   QWORD PTR [rax+0x8]
     60b:	49 03 f4             	add    rsi,r12
     60e:	44 39 65 0b          	cmp    DWORD PTR [rbp+0xb],r12d
     612:	75 07                	jne    0x61b
     614:	49 3b fc             	cmp    rdi,r12
     617:	49 0f 45 fc          	cmovne rdi,r12
     61b:	4c 8b 0d 26 23 00 00 	mov    r9,QWORD PTR [rip+0x2326]        # 0x2948
     622:	49 8b 81 30 03 00 00 	mov    rax,QWORD PTR [r9+0x330]
     629:	48 8b 48 08          	mov    rcx,QWORD PTR [rax+0x8]
     62d:	49 2b cc             	sub    rcx,r12
     630:	48 3b d9             	cmp    rbx,rcx
     633:	74 67                	je     0x69c
     635:	8b 45 03             	mov    eax,DWORD PTR [rbp+0x3]
     638:	4c 8b 15 21 23 00 00 	mov    r10,QWORD PTR [rip+0x2321]        # 0x2960
     63f:	49 3b c2             	cmp    rax,r10
     642:	74 42                	je     0x686
     644:	4d 69 c2 98 01 00 00 	imul   r8,r10,0x198
     64b:	48 8d 46 ff          	lea    rax,[rsi-0x1]
     64f:	33 d2                	xor    edx,edx
     651:	48 8d 4f 01          	lea    rcx,[rdi+0x1]
     655:	4b 89 84 08 90 01 00 	mov    QWORD PTR [r8+r9*1+0x190],rax
     65c:	00 
     65d:	48 f7 f1             	div    rcx
     660:	4b 89 84 08 88 01 00 	mov    QWORD PTR [r8+r9*1+0x188],rax
     667:	00 
     668:	48 8b c3             	mov    rax,rbx
     66b:	48 2b c6             	sub    rax,rsi
     66e:	49 8b f4             	mov    rsi,r12
     671:	49 03 c4             	add    rax,r12
     674:	4d 03 d4             	add    r10,r12
     677:	4b 89 84 08 80 01 00 	mov    QWORD PTR [r8+r9*1+0x180],rax
     67e:	00 
     67f:	4c 89 15 da 22 00 00 	mov    QWORD PTR [rip+0x22da],r10        # 0x2960
     686:	49 8b 81 30 03 00 00 	mov    rax,QWORD PTR [r9+0x330]
     68d:	49 03 dc             	add    rbx,r12
     690:	48 3b 58 08          	cmp    rbx,QWORD PTR [rax+0x8]
     694:	0f 82 5d ff ff ff    	jb     0x5f7
     69a:	eb 35                	jmp    0x6d1
     69c:	4c 69 05 b9 22 00 00 	imul   r8,QWORD PTR [rip+0x22b9],0x198        # 0x2960
     6a3:	98 01 00 00 
     6a7:	33 d2                	xor    edx,edx
     6a9:	48 8d 4f 01          	lea    rcx,[rdi+0x1]
     6ad:	48 8b c6             	mov    rax,rsi
     6b0:	48 2b de             	sub    rbx,rsi
     6b3:	48 f7 f1             	div    rcx
     6b6:	4b 89 b4 08 90 01 00 	mov    QWORD PTR [r8+r9*1+0x190],rsi
     6bd:	00 
     6be:	49 03 dc             	add    rbx,r12
     6c1:	4b 89 84 08 88 01 00 	mov    QWORD PTR [r8+r9*1+0x188],rax
     6c8:	00 
     6c9:	4b 89 9c 08 80 01 00 	mov    QWORD PTR [r8+r9*1+0x180],rbx
     6d0:	00 
     6d1:	49 8b 81 30 03 00 00 	mov    rax,QWORD PTR [r9+0x330]
     6d8:	4d 8b c7             	mov    r8,r15
     6db:	4c 89 3d 7e 22 00 00 	mov    QWORD PTR [rip+0x227e],r15        # 0x2960
     6e2:	4c 39 38             	cmp    QWORD PTR [rax],r15
     6e5:	0f 86 8f 02 00 00    	jbe    0x97a
     6eb:	4c 8d 1d 0e f9 ff ff 	lea    r11,[rip+0xfffffffffffff90e]        # 0x0
     6f2:	43 8b 84 83 48 24 00 	mov    eax,DWORD PTR [r11+r8*4+0x2448]
     6f9:	00 
     6fa:	49 8d 51 7c          	lea    rdx,[r9+0x7c]
     6fe:	49 69 c8 98 01 00 00 	imul   rcx,r8,0x198
     705:	45 33 c0             	xor    r8d,r8d
     708:	4c 89 7c 24 20       	mov    QWORD PTR [rsp+0x20],r15
     70d:	48 03 d1             	add    rdx,rcx
     710:	42 89 44 09 78       	mov    DWORD PTR [rcx+r9*1+0x78],eax
     715:	45 33 c9             	xor    r9d,r9d
     718:	41 8b cc             	mov    ecx,r12d
     71b:	e8 60 fb ff ff       	call   0x280
     720:	49 8b f7             	mov    rsi,r15
     723:	49 8b df             	mov    rbx,r15
     726:	48 8d 45 f3          	lea    rax,[rbp-0xd]
     72a:	8d 8b 02 00 00 80    	lea    ecx,[rbx-0x7ffffffe]
     730:	48 89 44 24 20       	mov    QWORD PTR [rsp+0x20],rax
     735:	4c 8d 4d ef          	lea    r9,[rbp-0x11]
     739:	4c 8d 45 eb          	lea    r8,[rbp-0x15]
     73d:	48 8d 55 e7          	lea    rdx,[rbp-0x19]
     741:	e8 3a fb ff ff       	call   0x280
     746:	48 8d 7d e7          	lea    rdi,[rbp-0x19]
     74a:	41 be 04 00 00 00    	mov    r14d,0x4
     750:	48 8d 4d 0f          	lea    rcx,[rbp+0xf]
     754:	41 b8 04 00 00 00    	mov    r8d,0x4
     75a:	48 03 ce             	add    rcx,rsi
     75d:	48 8b d7             	mov    rdx,rdi
     760:	e8 eb 04 00 00       	call   0xc50
     765:	48 83 c6 04          	add    rsi,0x4
     769:	48 83 c7 04          	add    rdi,0x4
     76d:	4d 2b f4             	sub    r14,r12
     770:	75 de                	jne    0x750
     772:	49 03 dc             	add    rbx,r12
     775:	48 83 fb 03          	cmp    rbx,0x3
     779:	72 ab                	jb     0x726
     77b:	48 8b 1d de 21 00 00 	mov    rbx,QWORD PTR [rip+0x21de]        # 0x2960
     782:	4c 8d 4d 0f          	lea    r9,[rbp+0xf]
     786:	4c 8b 1d bb 21 00 00 	mov    r11,QWORD PTR [rip+0x21bb]        # 0x2948
     78d:	4c 69 d3 98 01 00 00 	imul   r10,rbx,0x198
     794:	4d 8d 83 80 00 00 00 	lea    r8,[r11+0x80]
     79b:	44 88 7d 40          	mov    BYTE PTR [rbp+0x40],r15b
     79f:	4d 03 c2             	add    r8,r10
     7a2:	49 8b c8             	mov    rcx,r8
     7a5:	74 63                	je     0x80a
     7a7:	8a 55 0f             	mov    dl,BYTE PTR [rbp+0xf]
     7aa:	49 8b c7             	mov    rax,r15
     7ad:	84 d2                	test   dl,dl
     7af:	74 16                	je     0x7c7
     7b1:	48 83 f8 30          	cmp    rax,0x30
     7b5:	73 53                	jae    0x80a
     7b7:	49 03 c4             	add    rax,r12
     7ba:	44 38 7c 05 0f       	cmp    BYTE PTR [rbp+rax*1+0xf],r15b
     7bf:	75 f0                	jne    0x7b1
     7c1:	48 83 f8 31          	cmp    rax,0x31
     7c5:	73 43                	jae    0x80a
     7c7:	48 8d 7d 0f          	lea    rdi,[rbp+0xf]
     7cb:	48 3b cf             	cmp    rcx,rdi
     7ce:	72 0a                	jb     0x7da
     7d0:	48 8d 44 05 10       	lea    rax,[rbp+rax*1+0x10]
     7d5:	48 3b c8             	cmp    rcx,rax
     7d8:	72 30                	jb     0x80a
     7da:	48 8d 45 0f          	lea    rax,[rbp+0xf]
     7de:	48 3b c1             	cmp    rax,rcx
     7e1:	72 1f                	jb     0x802
     7e3:	49 8d 40 62          	lea    rax,[r8+0x62]
     7e7:	48 8d 7d 0f          	lea    rdi,[rbp+0xf]
     7eb:	48 3b f8             	cmp    rdi,rax
     7ee:	72 1a                	jb     0x80a
     7f0:	eb 10                	jmp    0x802
     7f2:	0f be c2             	movsx  eax,dl
     7f5:	66 89 01             	mov    WORD PTR [rcx],ax
     7f8:	48 83 c1 02          	add    rcx,0x2
     7fc:	4d 03 cc             	add    r9,r12
     7ff:	41 8a 11             	mov    dl,BYTE PTR [r9]
     802:	84 d2                	test   dl,dl
     804:	75 ec                	jne    0x7f2
     806:	66 44 89 39          	mov    WORD PTR [rcx],r15w
     80a:	4b 8b 84 1a 90 01 00 	mov    rax,QWORD PTR [r10+r11*1+0x190]
     811:	00 
     812:	48 8d 0d 8f 18 00 00 	lea    rcx,[rip+0x188f]        # 0x20a8
     819:	4f 8b 8c 1a 88 01 00 	mov    r9,QWORD PTR [r10+r11*1+0x188]
     820:	00 
     821:	48 8b d3             	mov    rdx,rbx
     824:	48 89 44 24 20       	mov    QWORD PTR [rsp+0x20],rax
     829:	e8 2e 07 00 00       	call   0xf5c
     82e:	4c 8b 05 2b 21 00 00 	mov    r8,QWORD PTR [rip+0x212b]        # 0x2960
     835:	4c 8d 1d c4 f7 ff ff 	lea    r11,[rip+0xfffffffffffff7c4]        # 0x0
     83c:	4c 8b 0d 05 21 00 00 	mov    r9,QWORD PTR [rip+0x2105]        # 0x2948
     843:	b9 ce 00 00 00       	mov    ecx,0xce
     848:	4d 69 d0 98 01 00 00 	imul   r10,r8,0x198
     84f:	43 8b 84 83 48 24 00 	mov    eax,DWORD PTR [r11+r8*4+0x2448]
     856:	00 
     857:	43 89 04 0a          	mov    DWORD PTR [r10+r9*1],eax
     85b:	0f 32                	rdmsr
     85d:	48 c1 e2 20          	shl    rdx,0x20
     861:	bf 50 01 00 00       	mov    edi,0x150
     866:	48 0b c2             	or     rax,rdx
     869:	ba 01 00 00 80       	mov    edx,0x80000001
     86e:	48 8b c8             	mov    rcx,rax
     871:	48 c1 e8 08          	shr    rax,0x8
     875:	48 c1 e9 28          	shr    rcx,0x28
     879:	0f b6 c0             	movzx  eax,al
     87c:	0f b6 c9             	movzx  ecx,cl
     87f:	4b 89 4c 0a 08       	mov    QWORD PTR [r10+r9*1+0x8],rcx
     884:	8b cf                	mov    ecx,edi
     886:	4b 89 44 0a 18       	mov    QWORD PTR [r10+r9*1+0x18],rax
     88b:	48 b8 00 00 00 00 01 	movabs rax,0x8000000100000000
     892:	00 00 80 
     895:	48 89 05 a4 20 00 00 	mov    QWORD PTR [rip+0x20a4],rax        # 0x2940
     89c:	33 c0                	xor    eax,eax
     89e:	0f 30                	wrmsr
     8a0:	0f 32                	rdmsr
     8a2:	48 c1 e2 20          	shl    rdx,0x20
     8a6:	48 0b c2             	or     rax,rdx
     8a9:	48 8b c8             	mov    rcx,rax
     8ac:	48 89 05 9d 20 00 00 	mov    QWORD PTR [rip+0x209d],rax        # 0x2950
     8b3:	48 c1 e9 20          	shr    rcx,0x20
     8b7:	80 f9 07             	cmp    cl,0x7
     8ba:	75 09                	jne    0x8c5
     8bc:	45 88 a1 40 03 00 00 	mov    BYTE PTR [r9+0x340],r12b
     8c3:	eb 08                	jmp    0x8cd
     8c5:	84 c9                	test   cl,cl
     8c7:	0f 85 e0 00 00 00    	jne    0x9ad
     8cd:	0f b6 c0             	movzx  eax,al
     8d0:	b9 20 06 00 00       	mov    ecx,0x620
     8d5:	4b 89 44 0a 10       	mov    QWORD PTR [r10+r9*1+0x10],rax
     8da:	4b 89 44 0a 20       	mov    QWORD PTR [r10+r9*1+0x20],rax
     8df:	43 8b 84 83 48 24 00 	mov    eax,DWORD PTR [r11+r8*4+0x2448]
     8e6:	00 
     8e7:	43 89 44 0a 28       	mov    DWORD PTR [r10+r9*1+0x28],eax
     8ec:	0f 32                	rdmsr
     8ee:	48 c1 e2 20          	shl    rdx,0x20
     8f2:	8b cf                	mov    ecx,edi
     8f4:	48 0b c2             	or     rax,rdx
     8f7:	ba 01 02 00 80       	mov    edx,0x80000201
     8fc:	48 c1 e8 08          	shr    rax,0x8
     900:	0f b6 c0             	movzx  eax,al
     903:	4b 89 44 0a 30       	mov    QWORD PTR [r10+r9*1+0x30],rax
     908:	48 b8 00 00 00 00 01 	movabs rax,0x8000020100000000
     90f:	02 00 80 
     912:	48 89 05 27 20 00 00 	mov    QWORD PTR [rip+0x2027],rax        # 0x2940
     919:	33 c0                	xor    eax,eax
     91b:	0f 30                	wrmsr
     91d:	0f 32                	rdmsr
     91f:	48 c1 e2 20          	shl    rdx,0x20
     923:	48 0b c2             	or     rax,rdx
     926:	48 8b c8             	mov    rcx,rax
     929:	48 89 05 20 20 00 00 	mov    QWORD PTR [rip+0x2020],rax        # 0x2950
     930:	48 c1 e9 20          	shr    rcx,0x20
     934:	80 f9 07             	cmp    cl,0x7
     937:	75 09                	jne    0x942
     939:	45 88 a1 40 03 00 00 	mov    BYTE PTR [r9+0x340],r12b
     940:	eb 04                	jmp    0x946
     942:	84 c9                	test   cl,cl
     944:	75 5e                	jne    0x9a4
     946:	0f b6 c0             	movzx  eax,al
     949:	4b 89 44 0a 38       	mov    QWORD PTR [r10+r9*1+0x38],rax
     94e:	4b 89 44 0a 48       	mov    QWORD PTR [r10+r9*1+0x48],rax
     953:	43 8b 84 83 48 24 00 	mov    eax,DWORD PTR [r11+r8*4+0x2448]
     95a:	00 
     95b:	4d 03 c4             	add    r8,r12
     95e:	43 89 44 0a 50       	mov    DWORD PTR [r10+r9*1+0x50],eax
     963:	49 8b 81 30 03 00 00 	mov    rax,QWORD PTR [r9+0x330]
     96a:	4c 89 05 ef 1f 00 00 	mov    QWORD PTR [rip+0x1fef],r8        # 0x2960
     971:	4c 3b 00             	cmp    r8,QWORD PTR [rax]
     974:	0f 82 78 fd ff ff    	jb     0x6f2
     97a:	4c 89 3d df 1f 00 00 	mov    QWORD PTR [rip+0x1fdf],r15        # 0x2960
     981:	33 c0                	xor    eax,eax
     983:	4c 8d 9c 24 90 00 00 	lea    r11,[rsp+0x90]
     98a:	00 
     98b:	49 8b 5b 20          	mov    rbx,QWORD PTR [r11+0x20]
     98f:	49 8b 73 28          	mov    rsi,QWORD PTR [r11+0x28]
     993:	49 8b 7b 30          	mov    rdi,QWORD PTR [r11+0x30]
     997:	4d 8b 63 38          	mov    r12,QWORD PTR [r11+0x38]
     99b:	49 8b e3             	mov    rsp,r11
     99e:	41 5f                	pop    r15
     9a0:	41 5e                	pop    r14
     9a2:	5d                   	pop    rbp
     9a3:	c3                   	ret
     9a4:	48 8d 0d b5 17 00 00 	lea    rcx,[rip+0x17b5]        # 0x2160
     9ab:	eb 07                	jmp    0x9b4
     9ad:	48 8d 0d 2c 17 00 00 	lea    rcx,[rip+0x172c]        # 0x20e0
     9b4:	e8 a3 05 00 00       	call   0xf5c
     9b9:	48 b8 15 00 00 00 00 	movabs rax,0x8000000000000015
     9c0:	00 00 80 
     9c3:	eb be                	jmp    0x983
     9c5:	cc                   	int3
     9c6:	cc                   	int3
     9c7:	cc                   	int3
     9c8:	48 83 ec 38          	sub    rsp,0x38
     9cc:	48 8b 15 8d 1f 00 00 	mov    rdx,QWORD PTR [rip+0x1f8d]        # 0x2960
     9d3:	48 8d 0d e6 17 00 00 	lea    rcx,[rip+0x17e6]        # 0x21c0
     9da:	e8 7d 05 00 00       	call   0xf5c
     9df:	b9 94 01 00 00       	mov    ecx,0x194
     9e4:	0f 32                	rdmsr
     9e6:	48 c1 e2 20          	shl    rdx,0x20
     9ea:	48 0b c2             	or     rax,rdx
     9ed:	48 89 05 5c 1f 00 00 	mov    QWORD PTR [rip+0x1f5c],rax        # 0x2950
     9f4:	48 0f ba e0 14       	bt     rax,0x14
     9f9:	73 10                	jae    0xa0b
     9fb:	48 8d 0d 0e 18 00 00 	lea    rcx,[rip+0x180e]        # 0x2210
     a02:	48 83 c4 38          	add    rsp,0x38
     a06:	e9 51 05 00 00       	jmp    0xf5c
     a0b:	48 69 0d 4a 1f 00 00 	imul   rcx,QWORD PTR [rip+0x1f4a],0x198        # 0x2960
     a12:	98 01 00 00 
     a16:	48 8b 05 2b 1f 00 00 	mov    rax,QWORD PTR [rip+0x1f2b]        # 0x2948
     a1d:	41 b8 f1 06 04 00    	mov    r8d,0x406f1
     a23:	8b 54 01 7c          	mov    edx,DWORD PTR [rcx+rax*1+0x7c]
     a27:	41 3b d0             	cmp    edx,r8d
     a2a:	74 10                	je     0xa3c
     a2c:	48 8d 0d 3d 18 00 00 	lea    rcx,[rip+0x183d]        # 0x2270
     a33:	48 83 c4 38          	add    rsp,0x38
     a37:	e9 20 05 00 00       	jmp    0xf5c
     a3c:	33 c0                	xor    eax,eax
     a3e:	b9 8b 00 00 00       	mov    ecx,0x8b
     a43:	33 d2                	xor    edx,edx
     a45:	0f 30                	wrmsr
     a47:	48 21 44 24 20       	and    QWORD PTR [rsp+0x20],rax
     a4c:	8d 48 01             	lea    ecx,[rax+0x1]
     a4f:	45 33 c9             	xor    r9d,r9d
     a52:	45 33 c0             	xor    r8d,r8d
     a55:	e8 26 f8 ff ff       	call   0x280
     a5a:	b9 8b 00 00 00       	mov    ecx,0x8b
     a5f:	0f 32                	rdmsr
     a61:	48 c1 e2 20          	shl    rdx,0x20
     a65:	48 0b c2             	or     rax,rdx
     a68:	48 89 05 e1 1e 00 00 	mov    QWORD PTR [rip+0x1ee1],rax        # 0x2950
     a6f:	e8 0c 00 00 00       	call   0xa80
     a74:	48 83 c4 38          	add    rsp,0x38
     a78:	e9 ef 00 00 00       	jmp    0xb6c
     a7d:	cc                   	int3
     a7e:	cc                   	int3
     a7f:	cc                   	int3
     a80:	48 83 ec 28          	sub    rsp,0x28
     a84:	48 69 05 d1 1e 00 00 	imul   rax,QWORD PTR [rip+0x1ed1],0x198        # 0x2960
     a8b:	98 01 00 00 
     a8f:	48 8b 15 b2 1e 00 00 	mov    rdx,QWORD PTR [rip+0x1eb2]        # 0x2948
     a96:	48 8d 0d 53 18 00 00 	lea    rcx,[rip+0x1853]        # 0x22f0
     a9d:	4c 8b 44 10 20       	mov    r8,QWORD PTR [rax+rdx*1+0x20]
     aa2:	48 8b 94 10 88 01 00 	mov    rdx,QWORD PTR [rax+rdx*1+0x188]
     aa9:	00 
     aaa:	e8 ad 04 00 00       	call   0xf5c
     aaf:	4c 8b 15 92 1e 00 00 	mov    r10,QWORD PTR [rip+0x1e92]        # 0x2948
     ab6:	45 33 c0             	xor    r8d,r8d
     ab9:	4c 69 0d 9c 1e 00 00 	imul   r9,QWORD PTR [rip+0x1e9c],0x198        # 0x2960
     ac0:	98 01 00 00 
     ac4:	41 8b c8             	mov    ecx,r8d
     ac7:	4b 8b 44 11 20       	mov    rax,QWORD PTR [r9+r10*1+0x20]
     acc:	48 d3 e0             	shl    rax,cl
     acf:	48 83 c1 08          	add    rcx,0x8
     ad3:	4c 0b c0             	or     r8,rax
     ad6:	48 83 f9 40          	cmp    rcx,0x40
     ada:	72 eb                	jb     0xac7
     adc:	49 8b d0             	mov    rdx,r8
     adf:	49 8b c0             	mov    rax,r8
     ae2:	48 c1 ea 20          	shr    rdx,0x20
     ae6:	b9 ad 01 00 00       	mov    ecx,0x1ad
     aeb:	0f 30                	wrmsr
     aed:	49 8b d0             	mov    rdx,r8
     af0:	b9 ae 01 00 00       	mov    ecx,0x1ae
     af5:	48 c1 ea 20          	shr    rdx,0x20
     af9:	0f 30                	wrmsr
     afb:	48 b8 00 00 00 00 00 	movabs rax,0x8000000000000000
     b02:	00 00 80 
     b05:	b9 af 01 00 00       	mov    ecx,0x1af
     b0a:	4c 0b c0             	or     r8,rax
     b0d:	49 8b d0             	mov    rdx,r8
     b10:	49 8b c0             	mov    rax,r8
     b13:	48 c1 ea 20          	shr    rdx,0x20
     b17:	0f 30                	wrmsr
     b19:	b9 20 06 00 00       	mov    ecx,0x620
     b1e:	0f 32                	rdmsr
     b20:	48 c1 e2 20          	shl    rdx,0x20
     b24:	48 8d 0d 35 18 00 00 	lea    rcx,[rip+0x1835]        # 0x2360
     b2b:	48 0b c2             	or     rax,rdx
     b2e:	4b 8b 54 11 48       	mov    rdx,QWORD PTR [r9+r10*1+0x48]
     b33:	48 89 05 16 1e 00 00 	mov    QWORD PTR [rip+0x1e16],rax        # 0x2950
     b3a:	48 25 00 ff ff ff    	and    rax,0xffffffffffffff00
     b40:	48 0b c2             	or     rax,rdx
     b43:	48 89 05 f6 1d 00 00 	mov    QWORD PTR [rip+0x1df6],rax        # 0x2940
     b4a:	e8 0d 04 00 00       	call   0xf5c
     b4f:	48 8b 15 ea 1d 00 00 	mov    rdx,QWORD PTR [rip+0x1dea]        # 0x2940
     b56:	b9 20 06 00 00       	mov    ecx,0x620
     b5b:	48 8b c2             	mov    rax,rdx
     b5e:	48 c1 ea 20          	shr    rdx,0x20
     b62:	0f 30                	wrmsr
     b64:	48 83 c4 28          	add    rsp,0x28
     b68:	c3                   	ret
     b69:	cc                   	int3
     b6a:	cc                   	int3
     b6b:	cc                   	int3
     b6c:	48 83 ec 28          	sub    rsp,0x28
     b70:	48 8d 0d 59 18 00 00 	lea    rcx,[rip+0x1859]        # 0x23d0
     b77:	e8 e0 03 00 00       	call   0xf5c
     b7c:	4c 69 05 d9 1d 00 00 	imul   r8,QWORD PTR [rip+0x1dd9],0x198        # 0x2960
     b83:	98 01 00 00 
     b87:	4c 8b 0d ba 1d 00 00 	mov    r9,QWORD PTR [rip+0x1dba]        # 0x2948
     b8e:	b9 50 01 00 00       	mov    ecx,0x150
     b93:	43 83 3c 08 00       	cmp    DWORD PTR [r8+r9*1],0x0
     b98:	74 39                	je     0xbd3
     b9a:	43 8b 04 08          	mov    eax,DWORD PTR [r8+r9*1]
     b9e:	4b 8b 54 08 10       	mov    rdx,QWORD PTR [r8+r9*1+0x10]
     ba3:	48 0b d0             	or     rdx,rax
     ba6:	48 b8 00 00 00 00 11 	movabs rax,0x8000001100000000
     bad:	00 00 80 
     bb0:	48 0b d0             	or     rdx,rax
     bb3:	48 89 15 86 1d 00 00 	mov    QWORD PTR [rip+0x1d86],rdx        # 0x2940
     bba:	48 8b c2             	mov    rax,rdx
     bbd:	48 c1 ea 20          	shr    rdx,0x20
     bc1:	0f 30                	wrmsr
     bc3:	0f 32                	rdmsr
     bc5:	48 c1 e2 20          	shl    rdx,0x20
     bc9:	48 0b c2             	or     rax,rdx
     bcc:	48 89 05 7d 1d 00 00 	mov    QWORD PTR [rip+0x1d7d],rax        # 0x2950
     bd3:	43 8b 44 08 28       	mov    eax,DWORD PTR [r8+r9*1+0x28]
     bd8:	85 c0                	test   eax,eax
     bda:	74 35                	je     0xc11
     bdc:	4b 8b 54 08 38       	mov    rdx,QWORD PTR [r8+r9*1+0x38]
     be1:	48 0b d0             	or     rdx,rax
     be4:	48 b8 00 00 00 00 11 	movabs rax,0x8000021100000000
     beb:	02 00 80 
     bee:	48 0b d0             	or     rdx,rax
     bf1:	48 89 15 48 1d 00 00 	mov    QWORD PTR [rip+0x1d48],rdx        # 0x2940
     bf8:	48 8b c2             	mov    rax,rdx
     bfb:	48 c1 ea 20          	shr    rdx,0x20
     bff:	0f 30                	wrmsr
     c01:	0f 32                	rdmsr
     c03:	48 c1 e2 20          	shl    rdx,0x20
     c07:	48 0b c2             	or     rax,rdx
     c0a:	48 89 05 3f 1d 00 00 	mov    QWORD PTR [rip+0x1d3f],rax        # 0x2950
     c11:	43 8b 44 08 50       	mov    eax,DWORD PTR [r8+r9*1+0x50]
     c16:	85 c0                	test   eax,eax
     c18:	74 2f                	je     0xc49
     c1a:	8b d0                	mov    edx,eax
     c1c:	48 b8 00 00 00 00 11 	movabs rax,0x8000031100000000
     c23:	03 00 80 
     c26:	48 0b d0             	or     rdx,rax
     c29:	48 89 15 10 1d 00 00 	mov    QWORD PTR [rip+0x1d10],rdx        # 0x2940
     c30:	48 8b c2             	mov    rax,rdx
     c33:	48 c1 ea 20          	shr    rdx,0x20
     c37:	0f 30                	wrmsr
     c39:	0f 32                	rdmsr
     c3b:	48 c1 e2 20          	shl    rdx,0x20
     c3f:	48 0b c2             	or     rax,rdx
     c42:	48 89 05 07 1d 00 00 	mov    QWORD PTR [rip+0x1d07],rax        # 0x2950
     c49:	48 83 c4 28          	add    rsp,0x28
     c4d:	c3                   	ret
     c4e:	cc                   	int3
     c4f:	cc                   	int3
     c50:	48 8b c1             	mov    rax,rcx
     c53:	48 3b ca             	cmp    rcx,rdx
     c56:	0f 84 a6 01 00 00    	je     0xe02
     c5c:	48 0b c2             	or     rax,rdx
     c5f:	a8 07                	test   al,0x7
     c61:	0f 85 ac 00 00 00    	jne    0xd13
     c67:	49 83 f8 08          	cmp    r8,0x8
     c6b:	0f 82 a2 00 00 00    	jb     0xd13
     c71:	48 3b d1             	cmp    rdx,rcx
     c74:	76 46                	jbe    0xcbc
     c76:	4d 8b d8             	mov    r11,r8
     c79:	4c 8b c9             	mov    r9,rcx
     c7c:	49 c1 eb 03          	shr    r11,0x3
     c80:	4d 6b d3 f8          	imul   r10,r11,0xfffffffffffffff8
     c84:	4d 03 d0             	add    r10,r8
     c87:	48 8b 02             	mov    rax,QWORD PTR [rdx]
     c8a:	48 83 c2 08          	add    rdx,0x8
     c8e:	49 89 01             	mov    QWORD PTR [r9],rax
     c91:	49 83 c1 08          	add    r9,0x8
     c95:	49 83 eb 01          	sub    r11,0x1
     c99:	75 ec                	jne    0xc87
     c9b:	4d 85 d2             	test   r10,r10
     c9e:	0f 84 5b 01 00 00    	je     0xdff
     ca4:	49 2b d1             	sub    rdx,r9
     ca7:	42 8a 04 0a          	mov    al,BYTE PTR [rdx+r9*1]
     cab:	41 88 01             	mov    BYTE PTR [r9],al
     cae:	49 ff c1             	inc    r9
     cb1:	49 83 ea 01          	sub    r10,0x1
     cb5:	75 f0                	jne    0xca7
     cb7:	e9 43 01 00 00       	jmp    0xdff
     cbc:	0f 83 3d 01 00 00    	jae    0xdff
     cc2:	4e 8d 14 02          	lea    r10,[rdx+r8*1]
     cc6:	49 8b d0             	mov    rdx,r8
     cc9:	4e 8d 0c 01          	lea    r9,[rcx+r8*1]
     ccd:	83 e2 07             	and    edx,0x7
     cd0:	74 15                	je     0xce7
     cd2:	4c 2b c2             	sub    r8,rdx
     cd5:	49 ff ca             	dec    r10
     cd8:	49 ff c9             	dec    r9
     cdb:	41 8a 02             	mov    al,BYTE PTR [r10]
     cde:	41 88 01             	mov    BYTE PTR [r9],al
     ce1:	48 83 ea 01          	sub    rdx,0x1
     ce5:	75 ee                	jne    0xcd5
     ce7:	4d 85 c0             	test   r8,r8
     cea:	0f 84 0f 01 00 00    	je     0xdff
     cf0:	49 ff c8             	dec    r8
     cf3:	49 c1 e8 03          	shr    r8,0x3
     cf7:	49 ff c0             	inc    r8
     cfa:	4d 8d 52 f8          	lea    r10,[r10-0x8]
     cfe:	49 8b 02             	mov    rax,QWORD PTR [r10]
     d01:	4d 8d 49 f8          	lea    r9,[r9-0x8]
     d05:	49 89 01             	mov    QWORD PTR [r9],rax
     d08:	49 83 e8 01          	sub    r8,0x1
     d0c:	75 ec                	jne    0xcfa
     d0e:	e9 ec 00 00 00       	jmp    0xdff
     d13:	a8 03                	test   al,0x3
     d15:	0f 85 a4 00 00 00    	jne    0xdbf
     d1b:	49 83 f8 04          	cmp    r8,0x4
     d1f:	0f 82 9a 00 00 00    	jb     0xdbf
     d25:	48 3b d1             	cmp    rdx,rcx
     d28:	76 45                	jbe    0xd6f
     d2a:	4d 8b d8             	mov    r11,r8
     d2d:	4c 8b c9             	mov    r9,rcx
     d30:	49 c1 eb 02          	shr    r11,0x2
     d34:	4d 6b d3 fc          	imul   r10,r11,0xfffffffffffffffc
     d38:	4d 03 d0             	add    r10,r8
     d3b:	8b 02                	mov    eax,DWORD PTR [rdx]
     d3d:	48 83 c2 04          	add    rdx,0x4
     d41:	41 89 01             	mov    DWORD PTR [r9],eax
     d44:	49 83 c1 04          	add    r9,0x4
     d48:	49 83 eb 01          	sub    r11,0x1
     d4c:	75 ed                	jne    0xd3b
     d4e:	4d 85 d2             	test   r10,r10
     d51:	0f 84 a8 00 00 00    	je     0xdff
     d57:	49 2b d1             	sub    rdx,r9
     d5a:	42 8a 04 0a          	mov    al,BYTE PTR [rdx+r9*1]
     d5e:	41 88 01             	mov    BYTE PTR [r9],al
     d61:	49 ff c1             	inc    r9
     d64:	49 83 ea 01          	sub    r10,0x1
     d68:	75 f0                	jne    0xd5a
     d6a:	e9 90 00 00 00       	jmp    0xdff
     d6f:	0f 83 8a 00 00 00    	jae    0xdff
     d75:	4e 8d 14 02          	lea    r10,[rdx+r8*1]
     d79:	49 8b d0             	mov    rdx,r8
     d7c:	4e 8d 0c 01          	lea    r9,[rcx+r8*1]
     d80:	83 e2 03             	and    edx,0x3
     d83:	74 15                	je     0xd9a
     d85:	4c 2b c2             	sub    r8,rdx
     d88:	49 ff ca             	dec    r10
     d8b:	49 ff c9             	dec    r9
     d8e:	41 8a 02             	mov    al,BYTE PTR [r10]
     d91:	41 88 01             	mov    BYTE PTR [r9],al
     d94:	48 83 ea 01          	sub    rdx,0x1
     d98:	75 ee                	jne    0xd88
     d9a:	4d 85 c0             	test   r8,r8
     d9d:	74 60                	je     0xdff
     d9f:	49 ff c8             	dec    r8
     da2:	49 c1 e8 02          	shr    r8,0x2
     da6:	49 ff c0             	inc    r8
     da9:	4d 8d 52 fc          	lea    r10,[r10-0x4]
     dad:	41 8b 02             	mov    eax,DWORD PTR [r10]
     db0:	4d 8d 49 fc          	lea    r9,[r9-0x4]
     db4:	41 89 01             	mov    DWORD PTR [r9],eax
     db7:	49 83 e8 01          	sub    r8,0x1
     dbb:	75 ec                	jne    0xda9
     dbd:	eb 40                	jmp    0xdff
     dbf:	48 3b d1             	cmp    rdx,rcx
     dc2:	76 18                	jbe    0xddc
     dc4:	4c 8b c9             	mov    r9,rcx
     dc7:	48 2b d1             	sub    rdx,rcx
     dca:	42 8a 04 0a          	mov    al,BYTE PTR [rdx+r9*1]
     dce:	41 88 01             	mov    BYTE PTR [r9],al
     dd1:	49 ff c1             	inc    r9
     dd4:	49 83 e8 01          	sub    r8,0x1
     dd8:	75 f0                	jne    0xdca
     dda:	eb 23                	jmp    0xdff
     ddc:	73 21                	jae    0xdff
     dde:	4d 8d 48 ff          	lea    r9,[r8-0x1]
     de2:	4c 03 c9             	add    r9,rcx
     de5:	4d 8b c1             	mov    r8,r9
     de8:	4c 2b c1             	sub    r8,rcx
     deb:	49 ff c0             	inc    r8
     dee:	42 8a 44 02 ff       	mov    al,BYTE PTR [rdx+r8*1-0x1]
     df3:	41 88 01             	mov    BYTE PTR [r9],al
     df6:	49 ff c9             	dec    r9
     df9:	49 83 e8 01          	sub    r8,0x1
     dfd:	75 ef                	jne    0xdee
     dff:	48 8b c1             	mov    rax,rcx
     e02:	c3                   	ret
     e03:	cc                   	int3
     e04:	45 33 d2             	xor    r10d,r10d
     e07:	f6 c1 07             	test   cl,0x7
     e0a:	75 26                	jne    0xe32
     e0c:	48 83 fa 08          	cmp    rdx,0x8
     e10:	72 20                	jb     0xe32
     e12:	4c 8b ca             	mov    r9,rdx
     e15:	4c 8b c1             	mov    r8,rcx
     e18:	49 c1 e9 03          	shr    r9,0x3
     e1c:	49 6b c1 f8          	imul   rax,r9,0xfffffffffffffff8
     e20:	48 03 d0             	add    rdx,rax
     e23:	4d 89 10             	mov    QWORD PTR [r8],r10
     e26:	49 83 c0 08          	add    r8,0x8
     e2a:	49 83 e9 01          	sub    r9,0x1
     e2e:	75 f3                	jne    0xe23
     e30:	eb 2e                	jmp    0xe60
     e32:	f6 c1 03             	test   cl,0x3
     e35:	75 26                	jne    0xe5d
     e37:	48 83 fa 04          	cmp    rdx,0x4
     e3b:	72 20                	jb     0xe5d
     e3d:	4c 8b ca             	mov    r9,rdx
     e40:	4c 8b c1             	mov    r8,rcx
     e43:	49 c1 e9 02          	shr    r9,0x2
     e47:	49 6b c1 fc          	imul   rax,r9,0xfffffffffffffffc
     e4b:	48 03 d0             	add    rdx,rax
     e4e:	45 89 10             	mov    DWORD PTR [r8],r10d
     e51:	49 83 c0 04          	add    r8,0x4
     e55:	49 83 e9 01          	sub    r9,0x1
     e59:	75 f3                	jne    0xe4e
     e5b:	eb 03                	jmp    0xe60
     e5d:	4c 8b c1             	mov    r8,rcx
     e60:	48 85 d2             	test   rdx,rdx
     e63:	74 0c                	je     0xe71
     e65:	45 88 10             	mov    BYTE PTR [r8],r10b
     e68:	49 ff c0             	inc    r8
     e6b:	48 83 ea 01          	sub    rdx,0x1
     e6f:	75 f4                	jne    0xe65
     e71:	48 8b c1             	mov    rax,rcx
     e74:	c3                   	ret
     e75:	cc                   	int3
     e76:	cc                   	int3
     e77:	cc                   	int3
     e78:	33 d2                	xor    edx,edx
     e7a:	48 85 c9             	test   rcx,rcx
     e7d:	74 1f                	je     0xe9e
     e7f:	8b c2                	mov    eax,edx
     e81:	66 39 11             	cmp    WORD PTR [rcx],dx
     e84:	74 1a                	je     0xea0
     e86:	48 3d 40 42 0f 00    	cmp    rax,0xf4240
     e8c:	73 0a                	jae    0xe98
     e8e:	48 ff c0             	inc    rax
     e91:	66 39 14 41          	cmp    WORD PTR [rcx+rax*2],dx
     e95:	75 ef                	jne    0xe86
     e97:	c3                   	ret
     e98:	b8 41 42 0f 00       	mov    eax,0xf4241
     e9d:	c3                   	ret
     e9e:	33 c0                	xor    eax,eax
     ea0:	c3                   	ret
     ea1:	cc                   	int3
     ea2:	cc                   	int3
     ea3:	cc                   	int3
     ea4:	48 83 ec 28          	sub    rsp,0x28
     ea8:	48 8b 05 79 1a 00 00 	mov    rax,QWORD PTR [rip+0x1a79]        # 0x2928
     eaf:	4c 8d 44 24 40       	lea    r8,[rsp+0x40]
     eb4:	b9 04 00 00 00       	mov    ecx,0x4
     eb9:	ff 50 40             	call   QWORD PTR [rax+0x40]
     ebc:	48 8b 4c 24 40       	mov    rcx,QWORD PTR [rsp+0x40]
     ec1:	33 d2                	xor    edx,edx
     ec3:	48 85 c0             	test   rax,rax
     ec6:	48 0f 48 ca          	cmovs  rcx,rdx
     eca:	48 8b c1             	mov    rax,rcx
     ecd:	48 83 c4 28          	add    rsp,0x28
     ed1:	c3                   	ret
     ed2:	cc                   	int3
     ed3:	cc                   	int3
     ed4:	48 89 5c 24 08       	mov    QWORD PTR [rsp+0x8],rbx
     ed9:	48 89 6c 24 10       	mov    QWORD PTR [rsp+0x10],rbp
     ede:	48 89 74 24 18       	mov    QWORD PTR [rsp+0x18],rsi
     ee3:	57                   	push   rdi
     ee4:	48 83 ec 30          	sub    rsp,0x30
     ee8:	48 8b ea             	mov    rbp,rdx
     eeb:	49 8b f8             	mov    rdi,r8
     eee:	ba 82 02 00 00       	mov    edx,0x282
     ef3:	48 8b d9             	mov    rbx,rcx
     ef6:	e8 a9 ff ff ff       	call   0xea4
     efb:	ba 41 01 00 00       	mov    edx,0x141
     f00:	48 89 7c 24 20       	mov    QWORD PTR [rsp+0x20],rdi
     f05:	4c 8b cb             	mov    r9,rbx
     f08:	48 8b c8             	mov    rcx,rax
     f0b:	48 8b f0             	mov    rsi,rax
     f0e:	44 8d 42 ff          	lea    r8d,[rdx-0x1]
     f12:	e8 a9 00 00 00       	call   0xfc0
     f17:	33 ff                	xor    edi,edi
     f19:	48 8b d8             	mov    rbx,rax
     f1c:	48 85 ed             	test   rbp,rbp
     f1f:	74 15                	je     0xf36
     f21:	48 85 c0             	test   rax,rax
     f24:	74 10                	je     0xf36
     f26:	48 8b d6             	mov    rdx,rsi
     f29:	48 8b cd             	mov    rcx,rbp
     f2c:	ff 55 08             	call   QWORD PTR [rbp+0x8]
     f2f:	48 85 c0             	test   rax,rax
     f32:	48 0f 48 df          	cmovs  rbx,rdi
     f36:	48 8b 05 eb 19 00 00 	mov    rax,QWORD PTR [rip+0x19eb]        # 0x2928
     f3d:	48 8b ce             	mov    rcx,rsi
     f40:	ff 50 48             	call   QWORD PTR [rax+0x48]
     f43:	48 8b 6c 24 48       	mov    rbp,QWORD PTR [rsp+0x48]
     f48:	48 8b c3             	mov    rax,rbx
     f4b:	48 8b 5c 24 40       	mov    rbx,QWORD PTR [rsp+0x40]
     f50:	48 8b 74 24 50       	mov    rsi,QWORD PTR [rsp+0x50]
     f55:	48 83 c4 30          	add    rsp,0x30
     f59:	5f                   	pop    rdi
     f5a:	c3                   	ret
     f5b:	cc                   	int3
     f5c:	48 8b c4             	mov    rax,rsp
     f5f:	48 89 48 08          	mov    QWORD PTR [rax+0x8],rcx
     f63:	48 89 50 10          	mov    QWORD PTR [rax+0x10],rdx
     f67:	4c 89 40 18          	mov    QWORD PTR [rax+0x18],r8
     f6b:	4c 89 48 20          	mov    QWORD PTR [rax+0x20],r9
     f6f:	48 83 ec 28          	sub    rsp,0x28
     f73:	48 8b 15 a6 19 00 00 	mov    rdx,QWORD PTR [rip+0x19a6]        # 0x2920
     f7a:	4c 8d 40 10          	lea    r8,[rax+0x10]
     f7e:	48 8b 52 40          	mov    rdx,QWORD PTR [rdx+0x40]
     f82:	e8 4d ff ff ff       	call   0xed4
     f87:	48 83 c4 28          	add    rsp,0x28
     f8b:	c3                   	ret
     f8c:	45 33 d2             	xor    r10d,r10d
     f8f:	4d 85 c0             	test   r8,r8
     f92:	7e 27                	jle    0xfbb
     f94:	48 3b ca             	cmp    rcx,rdx
     f97:	73 22                	jae    0xfbb
     f99:	48 83 7c 24 28 01    	cmp    QWORD PTR [rsp+0x28],0x1
     f9f:	44 88 09             	mov    BYTE PTR [rcx],r9b
     fa2:	74 0a                	je     0xfae
     fa4:	49 8b c1             	mov    rax,r9
     fa7:	48 c1 e8 08          	shr    rax,0x8
     fab:	88 41 01             	mov    BYTE PTR [rcx+0x1],al
     fae:	48 03 4c 24 28       	add    rcx,QWORD PTR [rsp+0x28]
     fb3:	49 ff c2             	inc    r10
     fb6:	4d 3b d0             	cmp    r10,r8
     fb9:	7c d9                	jl     0xf94
     fbb:	48 8b c1             	mov    rax,rcx
     fbe:	c3                   	ret
     fbf:	cc                   	int3
     fc0:	48 89 5c 24 08       	mov    QWORD PTR [rsp+0x8],rbx
     fc5:	4c 89 4c 24 20       	mov    QWORD PTR [rsp+0x20],r9
     fca:	55                   	push   rbp
     fcb:	56                   	push   rsi
     fcc:	57                   	push   rdi
     fcd:	41 54                	push   r12
     fcf:	41 55                	push   r13
     fd1:	41 56                	push   r14
     fd3:	41 57                	push   r15
     fd5:	48 8d 6c 24 e0       	lea    rbp,[rsp-0x20]
     fda:	48 81 ec 20 01 00 00 	sub    rsp,0x120
     fe1:	45 33 db             	xor    r11d,r11d
     fe4:	4d 8b e9             	mov    r13,r9
     fe7:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
     feb:	4d 8b f0             	mov    r14,r8
     fee:	4c 8b d2             	mov    r10,rdx
     ff1:	4c 8b e1             	mov    r12,rcx
     ff4:	48 85 d2             	test   rdx,rdx
     ff7:	74 15                	je     0x100e
     ff9:	41 81 e0 00 20 00 00 	and    r8d,0x2000
    1000:	75 15                	jne    0x1017
    1002:	48 85 c9             	test   rcx,rcx
    1005:	75 10                	jne    0x1017
    1007:	33 c0                	xor    eax,eax
    1009:	e9 f9 0c 00 00       	jmp    0x1d07
    100e:	41 81 e0 00 20 00 00 	and    r8d,0x2000
    1015:	74 05                	je     0x101c
    1017:	4d 85 ed             	test   r13,r13
    101a:	74 eb                	je     0x1007
    101c:	be 01 00 00 00       	mov    esi,0x1
    1021:	41 b9 40 42 0f 00    	mov    r9d,0xf4240
    1027:	8d 5e 01             	lea    ebx,[rsi+0x1]
    102a:	41 f6 c6 40          	test   r14b,0x40
    102e:	74 09                	je     0x1039
    1030:	4d 3b d1             	cmp    r10,r9
    1033:	77 d2                	ja     0x1007
    1035:	8b fb                	mov    edi,ebx
    1037:	eb 07                	jmp    0x1040
    1039:	4d 3b d1             	cmp    r10,r9
    103c:	77 c9                	ja     0x1007
    103e:	8b fe                	mov    edi,esi
    1040:	89 7d 98             	mov    DWORD PTR [rbp-0x68],edi
    1043:	49 0f ba e6 08       	bt     r14,0x8
    1048:	73 17                	jae    0x1061
    104a:	49 8b cd             	mov    rcx,r13
    104d:	e8 26 fe ff ff       	call   0xe78
    1052:	49 3b c1             	cmp    rax,r9
    1055:	77 b0                	ja     0x1007
    1057:	4c 8b fb             	mov    r15,rbx
    105a:	ba ff ff 00 00       	mov    edx,0xffff
    105f:	eb 28                	jmp    0x1089
    1061:	33 c0                	xor    eax,eax
    1063:	4d 85 ed             	test   r13,r13
    1066:	74 14                	je     0x107c
    1068:	41 38 45 00          	cmp    BYTE PTR [r13+0x0],al
    106c:	74 0e                	je     0x107c
    106e:	49 3b c1             	cmp    rax,r9
    1071:	73 94                	jae    0x1007
    1073:	48 03 c6             	add    rax,rsi
    1076:	46 38 1c 28          	cmp    BYTE PTR [rax+r13*1],r11b
    107a:	75 f2                	jne    0x106e
    107c:	49 3b c1             	cmp    rax,r9
    107f:	77 86                	ja     0x1007
    1081:	4c 8b fe             	mov    r15,rsi
    1084:	ba ff 00 00 00       	mov    edx,0xff
    1089:	48 89 55 c8          	mov    QWORD PTR [rbp-0x38],rdx
    108d:	4c 89 7d e0          	mov    QWORD PTR [rbp-0x20],r15
    1091:	4d 85 c0             	test   r8,r8
    1094:	74 0e                	je     0x10a4
    1096:	49 8b c2             	mov    rax,r10
    1099:	48 f7 d8             	neg    rax
    109c:	48 1b c9             	sbb    rcx,rcx
    109f:	4c 23 e1             	and    r12,rcx
    10a2:	eb 09                	jmp    0x10ad
    10a4:	4d 85 d2             	test   r10,r10
    10a7:	0f 84 5a ff ff ff    	je     0x1007
    10ad:	33 db                	xor    ebx,ebx
    10af:	45 33 c9             	xor    r9d,r9d
    10b2:	48 21 5d e8          	and    QWORD PTR [rbp-0x18],rbx
    10b6:	48 89 5d 88          	mov    QWORD PTR [rbp-0x78],rbx
    10ba:	4c 89 4d 90          	mov    QWORD PTR [rbp-0x70],r9
    10be:	4d 85 e4             	test   r12,r12
    10c1:	74 15                	je     0x10d8
    10c3:	4d 8d 4a ff          	lea    r9,[r10-0x1]
    10c7:	8b c7                	mov    eax,edi
    10c9:	4c 0f af c8          	imul   r9,rax
    10cd:	4c 89 65 e8          	mov    QWORD PTR [rbp-0x18],r12
    10d1:	4d 03 cc             	add    r9,r12
    10d4:	4c 89 4d 90          	mov    QWORD PTR [rbp-0x70],r9
    10d8:	4c 3b fe             	cmp    r15,rsi
    10db:	75 04                	jne    0x10e1
    10dd:	33 c0                	xor    eax,eax
    10df:	eb 08                	jmp    0x10e9
    10e1:	41 0f be 45 01       	movsx  eax,BYTE PTR [r13+0x1]
    10e6:	c1 e0 08             	shl    eax,0x8
    10e9:	41 0f b6 4d 00       	movzx  ecx,BYTE PTR [r13+0x0]
    10ee:	48 98                	cdqe
    10f0:	48 0b c8             	or     rcx,rax
    10f3:	48 23 ca             	and    rcx,rdx
    10f6:	e9 bf 0b 00 00       	jmp    0x1cba
    10fb:	49 8b d5             	mov    rdx,r13
    10fe:	4d 8b c5             	mov    r8,r13
    1101:	4d 85 e4             	test   r12,r12
    1104:	74 09                	je     0x110f
    1106:	4d 3b e1             	cmp    r12,r9
    1109:	0f 83 b5 0b 00 00    	jae    0x1cc4
    110f:	48 83 65 c0 00       	and    QWORD PTR [rbp-0x40],0x0
    1114:	45 33 d2             	xor    r10d,r10d
    1117:	4c 21 55 d0          	and    QWORD PTR [rbp-0x30],r10
    111b:	45 32 c9             	xor    r9b,r9b
    111e:	41 81 e6 40 21 00 00 	and    r14d,0x2140
    1125:	48 89 75 a8          	mov    QWORD PTR [rbp-0x58],rsi
    1129:	40 32 ff             	xor    dil,dil
    112c:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    1130:	44 89 4d 80          	mov    DWORD PTR [rbp-0x80],r9d
    1134:	44 88 4d 68          	mov    BYTE PTR [rbp+0x68],r9b
    1138:	40 88 bd 88 00 00 00 	mov    BYTE PTR [rbp+0x88],dil
    113f:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
    1143:	48 83 f9 0a          	cmp    rcx,0xa
    1147:	0f 84 8a 07 00 00    	je     0x18d7
    114d:	48 83 f9 0d          	cmp    rcx,0xd
    1151:	0f 84 43 07 00 00    	je     0x189a
    1157:	48 83 f9 25          	cmp    rcx,0x25
    115b:	74 12                	je     0x116f
    115d:	48 8d 5d b8          	lea    rbx,[rbp-0x48]
    1161:	49 0f ba ee 0a       	bts    r14,0xa
    1166:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    116a:	e9 a3 07 00 00       	jmp    0x1912
    116f:	4c 8b 8d 80 00 00 00 	mov    r9,QWORD PTR [rbp+0x80]
    1176:	41 b8 00 08 00 00    	mov    r8d,0x800
    117c:	48 8b 5d c8          	mov    rbx,QWORD PTR [rbp-0x38]
    1180:	49 8b d5             	mov    rdx,r13
    1183:	4d 03 ef             	add    r13,r15
    1186:	4c 89 6d 78          	mov    QWORD PTR [rbp+0x78],r13
    118a:	49 83 ff 01          	cmp    r15,0x1
    118e:	75 04                	jne    0x1194
    1190:	33 c0                	xor    eax,eax
    1192:	eb 08                	jmp    0x119c
    1194:	41 0f be 45 01       	movsx  eax,BYTE PTR [r13+0x1]
    1199:	c1 e0 08             	shl    eax,0x8
    119c:	41 0f b6 4d 00       	movzx  ecx,BYTE PTR [r13+0x0]
    11a1:	48 98                	cdqe
    11a3:	48 0b c8             	or     rcx,rax
    11a6:	48 23 cb             	and    rcx,rbx
    11a9:	48 89 4d b8          	mov    QWORD PTR [rbp-0x48],rcx
    11ad:	48 83 f9 2d          	cmp    rcx,0x2d
    11b1:	0f 87 b6 00 00 00    	ja     0x126d
    11b7:	0f 84 a7 00 00 00    	je     0x1264
    11bd:	48 8b c1             	mov    rax,rcx
    11c0:	48 85 c9             	test   rcx,rcx
    11c3:	0f 84 63 01 00 00    	je     0x132c
    11c9:	48 83 e8 20          	sub    rax,0x20
    11cd:	0f 84 88 00 00 00    	je     0x125b
    11d3:	48 83 e8 0a          	sub    rax,0xa
    11d7:	74 22                	je     0x11fb
    11d9:	48 83 e8 01          	sub    rax,0x1
    11dd:	74 13                	je     0x11f2
    11df:	48 83 f8 01          	cmp    rax,0x1
    11e3:	0f 85 50 01 00 00    	jne    0x1339
    11e9:	49 83 ce 08          	or     r14,0x8
    11ed:	e9 31 01 00 00       	jmp    0x1323
    11f2:	49 83 ce 02          	or     r14,0x2
    11f6:	e9 28 01 00 00       	jmp    0x1323
    11fb:	4d 85 f0             	test   r8,r14
    11fe:	75 32                	jne    0x1232
    1200:	49 0f ba ee 09       	bts    r14,0x9
    1205:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    1209:	4d 85 db             	test   r11,r11
    120c:	75 10                	jne    0x121e
    120e:	49 8b 01             	mov    rax,QWORD PTR [r9]
    1211:	49 83 c1 08          	add    r9,0x8
    1215:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    121c:	eb 0b                	jmp    0x1229
    121e:	49 8b 03             	mov    rax,QWORD PTR [r11]
    1221:	49 83 c3 08          	add    r11,0x8
    1225:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    1229:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
    122d:	e9 4e ff ff ff       	jmp    0x1180
    1232:	4d 85 db             	test   r11,r11
    1235:	75 10                	jne    0x1247
    1237:	49 8b 31             	mov    rsi,QWORD PTR [r9]
    123a:	49 83 c1 08          	add    r9,0x8
    123e:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    1245:	eb 0b                	jmp    0x1252
    1247:	49 8b 33             	mov    rsi,QWORD PTR [r11]
    124a:	49 83 c3 08          	add    r11,0x8
    124e:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    1252:	48 89 75 a8          	mov    QWORD PTR [rbp-0x58],rsi
    1256:	e9 25 ff ff ff       	jmp    0x1180
    125b:	49 83 ce 04          	or     r14,0x4
    125f:	e9 bf 00 00 00       	jmp    0x1323
    1264:	49 83 ce 01          	or     r14,0x1
    1268:	e9 b6 00 00 00       	jmp    0x1323
    126d:	48 83 f9 2e          	cmp    rcx,0x2e
    1271:	0f 84 a9 00 00 00    	je     0x1320
    1277:	48 83 f9 30          	cmp    rcx,0x30
    127b:	74 25                	je     0x12a2
    127d:	0f 86 b6 00 00 00    	jbe    0x1339
    1283:	48 83 f9 39          	cmp    rcx,0x39
    1287:	76 26                	jbe    0x12af
    1289:	48 8d 41 b4          	lea    rax,[rcx-0x4c]
    128d:	48 a9 df ff ff ff    	test   rax,0xffffffffffffffdf
    1293:	0f 85 a0 00 00 00    	jne    0x1339
    1299:	49 83 ce 10          	or     r14,0x10
    129d:	e9 81 00 00 00       	jmp    0x1323
    12a2:	4d 85 f0             	test   r8,r14
    12a5:	75 08                	jne    0x12af
    12a7:	49 83 ce 20          	or     r14,0x20
    12ab:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    12af:	45 33 d2             	xor    r10d,r10d
    12b2:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
    12b6:	48 83 f9 30          	cmp    rcx,0x30
    12ba:	72 3e                	jb     0x12fa
    12bc:	48 83 f9 39          	cmp    rcx,0x39
    12c0:	77 34                	ja     0x12f6
    12c2:	4f 8d 14 92          	lea    r10,[r10+r10*4]
    12c6:	4d 03 ef             	add    r13,r15
    12c9:	4d 8d 52 e8          	lea    r10,[r10-0x18]
    12cd:	4e 8d 14 51          	lea    r10,[rcx+r10*2]
    12d1:	49 83 ff 01          	cmp    r15,0x1
    12d5:	75 04                	jne    0x12db
    12d7:	33 c0                	xor    eax,eax
    12d9:	eb 08                	jmp    0x12e3
    12db:	41 0f be 45 01       	movsx  eax,BYTE PTR [r13+0x1]
    12e0:	c1 e0 08             	shl    eax,0x8
    12e3:	41 0f b6 4d 00       	movzx  ecx,BYTE PTR [r13+0x0]
    12e8:	48 98                	cdqe
    12ea:	48 0b c8             	or     rcx,rax
    12ed:	48 23 cb             	and    rcx,rbx
    12f0:	48 83 f9 30          	cmp    rcx,0x30
    12f4:	73 c6                	jae    0x12bc
    12f6:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
    12fa:	4d 2b ef             	sub    r13,r15
    12fd:	4d 85 f0             	test   r8,r14
    1300:	75 12                	jne    0x1314
    1302:	49 0f ba ee 09       	bts    r14,0x9
    1307:	4c 89 55 c0          	mov    QWORD PTR [rbp-0x40],r10
    130b:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    130f:	e9 6c fe ff ff       	jmp    0x1180
    1314:	49 8b f2             	mov    rsi,r10
    1317:	4c 89 55 a8          	mov    QWORD PTR [rbp-0x58],r10
    131b:	e9 60 fe ff ff       	jmp    0x1180
    1320:	4d 0b f0             	or     r14,r8
    1323:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    1327:	e9 54 fe ff ff       	jmp    0x1180
    132c:	33 f6                	xor    esi,esi
    132e:	48 89 55 78          	mov    QWORD PTR [rbp+0x78],rdx
    1332:	48 89 75 a8          	mov    QWORD PTR [rbp-0x58],rsi
    1336:	4c 8b ea             	mov    r13,rdx
    1339:	49 8b d5             	mov    rdx,r13
    133c:	4d 8b c5             	mov    r8,r13
    133f:	48 83 f9 67          	cmp    rcx,0x67
    1343:	0f 87 cb 01 00 00    	ja     0x1514
    1349:	0f 84 00 01 00 00    	je     0x144f
    134f:	48 83 e9 0a          	sub    rcx,0xa
    1353:	0f 84 ad 00 00 00    	je     0x1406
    1359:	48 83 e9 03          	sub    rcx,0x3
    135d:	74 62                	je     0x13c1
    135f:	48 83 e9 46          	sub    rcx,0x46
    1363:	0f 84 6c 02 00 00    	je     0x15d5
    1369:	48 83 e9 05          	sub    rcx,0x5
    136d:	0f 84 55 03 00 00    	je     0x16c8
    1373:	48 83 e9 09          	sub    rcx,0x9
    1377:	0f 84 61 02 00 00    	je     0x15de
    137d:	48 83 e9 02          	sub    rcx,0x2
    1381:	74 0f                	je     0x1392
    1383:	48 83 f9 01          	cmp    rcx,0x1
    1387:	0f 84 52 03 00 00    	je     0x16df
    138d:	e9 cb fd ff ff       	jmp    0x115d
    1392:	4d 85 db             	test   r11,r11
    1395:	75 11                	jne    0x13a8
    1397:	41 0f b7 01          	movzx  eax,WORD PTR [r9]
    139b:	49 83 c1 08          	add    r9,0x8
    139f:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    13a6:	eb 0c                	jmp    0x13b4
    13a8:	41 0f b7 03          	movzx  eax,WORD PTR [r11]
    13ac:	49 83 c3 08          	add    r11,0x8
    13b0:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    13b4:	48 89 45 d8          	mov    QWORD PTR [rbp-0x28],rax
    13b8:	48 8d 5d d8          	lea    rbx,[rbp-0x28]
    13bc:	e9 a0 fd ff ff       	jmp    0x1161
    13c1:	4d 03 ef             	add    r13,r15
    13c4:	4c 89 6d 78          	mov    QWORD PTR [rbp+0x78],r13
    13c8:	49 83 ff 01          	cmp    r15,0x1
    13cc:	75 04                	jne    0x13d2
    13ce:	33 c0                	xor    eax,eax
    13d0:	eb 08                	jmp    0x13da
    13d2:	41 0f be 45 01       	movsx  eax,BYTE PTR [r13+0x1]
    13d7:	c1 e0 08             	shl    eax,0x8
    13da:	48 63 c8             	movsxd rcx,eax
    13dd:	41 0f b6 45 00       	movzx  eax,BYTE PTR [r13+0x0]
    13e2:	48 0b c8             	or     rcx,rax
    13e5:	48 23 cb             	and    rcx,rbx
    13e8:	44 8b 5d 80          	mov    r11d,DWORD PTR [rbp-0x80]
    13ec:	48 89 4d b8          	mov    QWORD PTR [rbp-0x48],rcx
    13f0:	48 83 f9 0a          	cmp    rcx,0xa
    13f4:	0f 85 cd 04 00 00    	jne    0x18c7
    13fa:	48 8d 1d a3 13 00 00 	lea    rbx,[rip+0x13a3]        # 0x27a4
    1401:	e9 10 05 00 00       	jmp    0x1916
    1406:	4d 03 ef             	add    r13,r15
    1409:	48 8d 1d 94 13 00 00 	lea    rbx,[rip+0x1394]        # 0x27a4
    1410:	4c 89 6d 78          	mov    QWORD PTR [rbp+0x78],r13
    1414:	49 83 ff 01          	cmp    r15,0x1
    1418:	75 04                	jne    0x141e
    141a:	33 c0                	xor    eax,eax
    141c:	eb 08                	jmp    0x1426
    141e:	41 0f be 45 01       	movsx  eax,BYTE PTR [r13+0x1]
    1423:	c1 e0 08             	shl    eax,0x8
    1426:	48 63 c8             	movsxd rcx,eax
    1429:	41 0f b6 45 00       	movzx  eax,BYTE PTR [r13+0x0]
    142e:	48 0b c8             	or     rcx,rax
    1431:	48 23 4d c8          	and    rcx,QWORD PTR [rbp-0x38]
    1435:	48 89 4d b8          	mov    QWORD PTR [rbp-0x48],rcx
    1439:	48 83 f9 0d          	cmp    rcx,0xd
    143d:	0f 84 cf 04 00 00    	je     0x1912
    1443:	4c 8b ea             	mov    r13,rdx
    1446:	48 89 55 78          	mov    QWORD PTR [rbp+0x78],rdx
    144a:	e9 c3 04 00 00       	jmp    0x1912
    144f:	4d 85 db             	test   r11,r11
    1452:	75 10                	jne    0x1464
    1454:	4d 8b 39             	mov    r15,QWORD PTR [r9]
    1457:	49 83 c1 08          	add    r9,0x8
    145b:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    1462:	eb 0b                	jmp    0x146f
    1464:	4d 8b 3b             	mov    r15,QWORD PTR [r11]
    1467:	49 83 c3 08          	add    r11,0x8
    146b:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    146f:	4d 85 ff             	test   r15,r15
    1472:	75 0c                	jne    0x1480
    1474:	48 8d 1d ad 12 00 00 	lea    rbx,[rip+0x12ad]        # 0x2728
    147b:	e9 92 04 00 00       	jmp    0x1912
    1480:	41 0f b6 47 0f       	movzx  eax,BYTE PTR [r15+0xf]
    1485:	41 0f b6 4f 0e       	movzx  ecx,BYTE PTR [r15+0xe]
    148a:	41 0f b6 57 0d       	movzx  edx,BYTE PTR [r15+0xd]
    148f:	45 0f b6 47 0c       	movzx  r8d,BYTE PTR [r15+0xc]
    1494:	45 0f b6 4f 0b       	movzx  r9d,BYTE PTR [r15+0xb]
    1499:	45 0f b6 57 0a       	movzx  r10d,BYTE PTR [r15+0xa]
    149e:	45 0f b6 5f 09       	movzx  r11d,BYTE PTR [r15+0x9]
    14a3:	41 0f b6 5f 08       	movzx  ebx,BYTE PTR [r15+0x8]
    14a8:	41 0f b7 7f 06       	movzx  edi,WORD PTR [r15+0x6]
    14ad:	41 0f b7 77 04       	movzx  esi,WORD PTR [r15+0x4]
    14b2:	89 44 24 70          	mov    DWORD PTR [rsp+0x70],eax
    14b6:	41 8b 07             	mov    eax,DWORD PTR [r15]
    14b9:	89 4c 24 68          	mov    DWORD PTR [rsp+0x68],ecx
    14bd:	48 8d 4d f0          	lea    rcx,[rbp-0x10]
    14c1:	89 54 24 60          	mov    DWORD PTR [rsp+0x60],edx
    14c5:	44 89 44 24 58       	mov    DWORD PTR [rsp+0x58],r8d
    14ca:	45 33 c0             	xor    r8d,r8d
    14cd:	44 89 4c 24 50       	mov    DWORD PTR [rsp+0x50],r9d
    14d2:	4c 8d 0d 5f 12 00 00 	lea    r9,[rip+0x125f]        # 0x2738
    14d9:	44 89 54 24 48       	mov    DWORD PTR [rsp+0x48],r10d
    14de:	44 89 5c 24 40       	mov    DWORD PTR [rsp+0x40],r11d
    14e3:	89 5c 24 38          	mov    DWORD PTR [rsp+0x38],ebx
    14e7:	41 8d 50 26          	lea    edx,[r8+0x26]
    14eb:	89 7c 24 30          	mov    DWORD PTR [rsp+0x30],edi
    14ef:	89 74 24 28          	mov    DWORD PTR [rsp+0x28],esi
    14f3:	89 44 24 20          	mov    DWORD PTR [rsp+0x20],eax
    14f7:	e8 28 08 00 00       	call   0x1d24
    14fc:	4c 8b 55 a0          	mov    r10,QWORD PTR [rbp-0x60]
    1500:	48 8d 5d f0          	lea    rbx,[rbp-0x10]
    1504:	40 8a bd 88 00 00 00 	mov    dil,BYTE PTR [rbp+0x88]
    150b:	48 8b 75 a8          	mov    rsi,QWORD PTR [rbp-0x58]
    150f:	e9 fe 03 00 00       	jmp    0x1912
    1514:	48 83 e9 70          	sub    rcx,0x70
    1518:	0f 84 a2 01 00 00    	je     0x16c0
    151e:	48 83 e9 02          	sub    rcx,0x2
    1522:	0f 84 01 01 00 00    	je     0x1629
    1528:	48 83 e9 01          	sub    rcx,0x1
    152c:	0f 84 a3 00 00 00    	je     0x15d5
    1532:	48 83 e9 01          	sub    rcx,0x1
    1536:	74 19                	je     0x1551
    1538:	48 83 e9 01          	sub    rcx,0x1
    153c:	0f 84 8f 01 00 00    	je     0x16d1
    1542:	48 83 f9 03          	cmp    rcx,0x3
    1546:	0f 84 80 01 00 00    	je     0x16cc
    154c:	e9 0c fc ff ff       	jmp    0x115d
    1551:	4d 85 db             	test   r11,r11
    1554:	75 11                	jne    0x1567
    1556:	49 83 c1 08          	add    r9,0x8
    155a:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    1561:	4d 8b 49 f8          	mov    r9,QWORD PTR [r9-0x8]
    1565:	eb 0b                	jmp    0x1572
    1567:	4d 8b 0b             	mov    r9,QWORD PTR [r11]
    156a:	49 83 c3 08          	add    r11,0x8
    156e:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    1572:	4d 85 c9             	test   r9,r9
    1575:	75 0c                	jne    0x1583
    1577:	48 8d 1d f2 11 00 00 	lea    rbx,[rip+0x11f2]        # 0x2770
    157e:	e9 8f 03 00 00       	jmp    0x1912
    1583:	41 0f b6 49 04       	movzx  ecx,BYTE PTR [r9+0x4]
    1588:	41 0f b7 11          	movzx  edx,WORD PTR [r9]
    158c:	45 0f b6 41 03       	movzx  r8d,BYTE PTR [r9+0x3]
    1591:	41 0f b6 41 05       	movzx  eax,BYTE PTR [r9+0x5]
    1596:	45 0f b6 49 02       	movzx  r9d,BYTE PTR [r9+0x2]
    159b:	89 44 24 40          	mov    DWORD PTR [rsp+0x40],eax
    159f:	89 4c 24 38          	mov    DWORD PTR [rsp+0x38],ecx
    15a3:	48 8d 4d f0          	lea    rcx,[rbp-0x10]
    15a7:	89 54 24 30          	mov    DWORD PTR [rsp+0x30],edx
    15ab:	44 89 44 24 28       	mov    DWORD PTR [rsp+0x28],r8d
    15b0:	45 33 c0             	xor    r8d,r8d
    15b3:	44 89 4c 24 20       	mov    DWORD PTR [rsp+0x20],r9d
    15b8:	4c 8d 0d c1 11 00 00 	lea    r9,[rip+0x11c1]        # 0x2780
    15bf:	41 8d 50 26          	lea    edx,[r8+0x26]
    15c3:	e8 5c 07 00 00       	call   0x1d24
    15c8:	48 8d 5d f0          	lea    rbx,[rbp-0x10]
    15cc:	4c 8b 55 a0          	mov    r10,QWORD PTR [rbp-0x60]
    15d0:	e9 3d 03 00 00       	jmp    0x1912
    15d5:	49 0f ba ee 0a       	bts    r14,0xa
    15da:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    15de:	4d 85 db             	test   r11,r11
    15e1:	75 10                	jne    0x15f3
    15e3:	49 8b 19             	mov    rbx,QWORD PTR [r9]
    15e6:	49 83 c1 08          	add    r9,0x8
    15ea:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    15f1:	eb 0b                	jmp    0x15fe
    15f3:	49 8b 1b             	mov    rbx,QWORD PTR [r11]
    15f6:	49 83 c3 08          	add    r11,0x8
    15fa:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    15fe:	48 85 db             	test   rbx,rbx
    1601:	75 10                	jne    0x1613
    1603:	49 0f ba f6 0a       	btr    r14,0xa
    1608:	48 8d 1d 09 11 00 00 	lea    rbx,[rip+0x1109]        # 0x2718
    160f:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    1613:	49 8b c6             	mov    rax,r14
    1616:	25 00 08 00 00       	and    eax,0x800
    161b:	48 f7 d8             	neg    rax
    161e:	48 1b c0             	sbb    rax,rax
    1621:	48 23 f0             	and    rsi,rax
    1624:	e9 e9 02 00 00       	jmp    0x1912
    1629:	4d 85 db             	test   r11,r11
    162c:	75 10                	jne    0x163e
    162e:	49 8b 09             	mov    rcx,QWORD PTR [r9]
    1631:	49 83 c1 08          	add    r9,0x8
    1635:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    163c:	eb 0b                	jmp    0x1649
    163e:	49 8b 0b             	mov    rcx,QWORD PTR [r11]
    1641:	49 83 c3 08          	add    r11,0x8
    1645:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    1649:	48 8d 5d f0          	lea    rbx,[rbp-0x10]
    164d:	48 85 c9             	test   rcx,rcx
    1650:	79 2b                	jns    0x167d
    1652:	48 b8 ff ff ff ff ff 	movabs rax,0x7fffffffffffffff
    1659:	ff ff 7f 
    165c:	48 8b d1             	mov    rdx,rcx
    165f:	48 23 d0             	and    rdx,rax
    1662:	48 8d 42 ff          	lea    rax,[rdx-0x1]
    1666:	48 83 f8 20          	cmp    rax,0x20
    166a:	77 33                	ja     0x169f
    166c:	48 8d 05 8d e9 ff ff 	lea    rax,[rip+0xffffffffffffe98d]        # 0x0
    1673:	48 8b 9c d0 d8 27 00 	mov    rbx,QWORD PTR [rax+rdx*8+0x27d8]
    167a:	00 
    167b:	eb 15                	jmp    0x1692
    167d:	48 83 f9 05          	cmp    rcx,0x5
    1681:	77 1c                	ja     0x169f
    1683:	48 8d 05 76 e9 ff ff 	lea    rax,[rip+0xffffffffffffe976]        # 0x0
    168a:	48 8b 9c c8 b0 27 00 	mov    rbx,QWORD PTR [rax+rcx*8+0x27b0]
    1691:	00 
    1692:	48 8d 45 f0          	lea    rax,[rbp-0x10]
    1696:	48 3b d8             	cmp    rbx,rax
    1699:	0f 85 73 02 00 00    	jne    0x1912
    169f:	45 33 c0             	xor    r8d,r8d
    16a2:	48 89 4c 24 20       	mov    QWORD PTR [rsp+0x20],rcx
    16a7:	4c 8d 0d ee 10 00 00 	lea    r9,[rip+0x10ee]        # 0x279c
    16ae:	48 8d 4d f0          	lea    rcx,[rbp-0x10]
    16b2:	41 8d 50 26          	lea    edx,[r8+0x26]
    16b6:	e8 69 06 00 00       	call   0x1d24
    16bb:	e9 0c ff ff ff       	jmp    0x15cc
    16c0:	49 83 e6 d9          	and    r14,0xffffffffffffffd9
    16c4:	49 83 ce 10          	or     r14,0x10
    16c8:	49 83 ce 20          	or     r14,0x20
    16cc:	49 0f ba ee 07       	bts    r14,0x7
    16d1:	45 84 f6             	test   r14b,r14b
    16d4:	78 09                	js     0x16df
    16d6:	49 83 e6 fd          	and    r14,0xfffffffffffffffd
    16da:	49 0f ba ee 0e       	bts    r14,0xe
    16df:	49 8b d6             	mov    rdx,r14
    16e2:	83 e2 10             	and    edx,0x10
    16e5:	75 1e                	jne    0x1705
    16e7:	4d 85 db             	test   r11,r11
    16ea:	75 10                	jne    0x16fc
    16ec:	49 63 09             	movsxd rcx,DWORD PTR [r9]
    16ef:	49 83 c1 08          	add    r9,0x8
    16f3:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    16fa:	eb 29                	jmp    0x1725
    16fc:	49 63 0b             	movsxd rcx,DWORD PTR [r11]
    16ff:	49 83 c3 08          	add    r11,0x8
    1703:	eb 1c                	jmp    0x1721
    1705:	4d 85 db             	test   r11,r11
    1708:	75 10                	jne    0x171a
    170a:	49 8b 09             	mov    rcx,QWORD PTR [r9]
    170d:	49 83 c1 08          	add    r9,0x8
    1711:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    1718:	eb 0b                	jmp    0x1725
    171a:	49 8b 0b             	mov    rcx,QWORD PTR [r11]
    171d:	49 83 c3 08          	add    r11,0x8
    1721:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    1725:	41 8a c6             	mov    al,r14b
    1728:	c0 e0 03             	shl    al,0x3
    172b:	24 20                	and    al,0x20
    172d:	44 0f b6 d8          	movzx  r11d,al
    1731:	41 f6 c6 02          	test   r14b,0x2
    1735:	b8 2b 00 00 00       	mov    eax,0x2b
    173a:	44 0f 45 d8          	cmovne r11d,eax
    173e:	49 8b c6             	mov    rax,r14
    1741:	83 e0 08             	and    eax,0x8
    1744:	44 89 5d 80          	mov    DWORD PTR [rbp-0x80],r11d
    1748:	40 0f 95 c7          	setne  dil
    174c:	40 88 7d 68          	mov    BYTE PTR [rbp+0x68],dil
    1750:	45 84 f6             	test   r14b,r14b
    1753:	78 41                	js     0x1796
    1755:	41 b9 0a 00 00 00    	mov    r9d,0xa
    175b:	48 85 c0             	test   rax,rax
    175e:	74 08                	je     0x1768
    1760:	49 83 e6 df          	and    r14,0xffffffffffffffdf
    1764:	41 8d 71 f7          	lea    esi,[r9-0x9]
    1768:	48 85 c9             	test   rcx,rcx
    176b:	79 17                	jns    0x1784
    176d:	49 0f ba e6 0e       	bt     r14,0xe
    1772:	72 10                	jb     0x1784
    1774:	49 83 ce 02          	or     r14,0x2
    1778:	41 b3 2d             	mov    r11b,0x2d
    177b:	44 89 5d 80          	mov    DWORD PTR [rbp-0x80],r11d
    177f:	48 f7 d9             	neg    rcx
    1782:	eb 2b                	jmp    0x17af
    1784:	49 8b c6             	mov    rax,r14
    1787:	25 10 40 00 00       	and    eax,0x4010
    178c:	48 3d 00 40 00 00    	cmp    rax,0x4000
    1792:	75 1b                	jne    0x17af
    1794:	eb 17                	jmp    0x17ad
    1796:	40 32 ff             	xor    dil,dil
    1799:	41 b9 10 00 00 00    	mov    r9d,0x10
    179f:	40 88 7d 68          	mov    BYTE PTR [rbp+0x68],dil
    17a3:	48 85 d2             	test   rdx,rdx
    17a6:	75 07                	jne    0x17af
    17a8:	48 85 c9             	test   rcx,rcx
    17ab:	79 02                	jns    0x17af
    17ad:	8b c9                	mov    ecx,ecx
    17af:	4c 8b c1             	mov    r8,rcx
    17b2:	c6 45 f0 00          	mov    BYTE PTR [rbp-0x10],0x0
    17b6:	4c 8d 55 f0          	lea    r10,[rbp-0x10]
    17ba:	45 8b c9             	mov    r9d,r9d
    17bd:	4c 8d 1d 3c e8 ff ff 	lea    r11,[rip+0xffffffffffffe83c]        # 0x0
    17c4:	33 d2                	xor    edx,edx
    17c6:	49 8b c0             	mov    rax,r8
    17c9:	49 f7 f1             	div    r9
    17cc:	49 ff c2             	inc    r10
    17cf:	4c 8b c0             	mov    r8,rax
    17d2:	8b c2                	mov    eax,edx
    17d4:	42 8a 84 18 f0 28 00 	mov    al,BYTE PTR [rax+r11*1+0x28f0]
    17db:	00 
    17dc:	41 88 02             	mov    BYTE PTR [r10],al
    17df:	4d 85 c0             	test   r8,r8
    17e2:	75 e0                	jne    0x17c4
    17e4:	44 8b 5d 80          	mov    r11d,DWORD PTR [rbp-0x80]
    17e8:	48 8d 45 f0          	lea    rax,[rbp-0x10]
    17ec:	4c 2b d0             	sub    r10,rax
    17ef:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
    17f3:	48 85 c9             	test   rcx,rcx
    17f6:	75 10                	jne    0x1808
    17f8:	48 8b c6             	mov    rax,rsi
    17fb:	48 f7 d8             	neg    rax
    17fe:	48 1b c9             	sbb    rcx,rcx
    1801:	4c 23 d1             	and    r10,rcx
    1804:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
    1808:	49 b8 ab aa aa aa aa 	movabs r8,0xaaaaaaaaaaaaaaab
    180f:	aa aa aa 
    1812:	48 8d 5d f0          	lea    rbx,[rbp-0x10]
    1816:	49 03 da             	add    rbx,r10
    1819:	49 8b c0             	mov    rax,r8
    181c:	49 f7 e2             	mul    r10
    181f:	49 8b ca             	mov    rcx,r10
    1822:	48 d1 ea             	shr    rdx,1
    1825:	48 8d 04 52          	lea    rax,[rdx+rdx*2]
    1829:	ba 03 00 00 00       	mov    edx,0x3
    182e:	48 2b c8             	sub    rcx,rax
    1831:	48 2b d1             	sub    rdx,rcx
    1834:	48 85 c9             	test   rcx,rcx
    1837:	48 0f 44 d1          	cmove  rdx,rcx
    183b:	48 89 55 d0          	mov    QWORD PTR [rbp-0x30],rdx
    183f:	40 84 ff             	test   dil,dil
    1842:	74 1d                	je     0x1861
    1844:	4d 85 d2             	test   r10,r10
    1847:	74 18                	je     0x1861
    1849:	49 8d 4a ff          	lea    rcx,[r10-0x1]
    184d:	49 8b c0             	mov    rax,r8
    1850:	48 f7 e1             	mul    rcx
    1853:	48 d1 ea             	shr    rdx,1
    1856:	4c 03 d2             	add    r10,rdx
    1859:	48 8b 55 d0          	mov    rdx,QWORD PTR [rbp-0x30]
    185d:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
    1861:	45 84 db             	test   r11b,r11b
    1864:	74 0a                	je     0x1870
    1866:	49 ff c2             	inc    r10
    1869:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
    186d:	48 ff c6             	inc    rsi
    1870:	49 0f ba ee 0c       	bts    r14,0xc
    1875:	40 b7 01             	mov    dil,0x1
    1878:	49 8b c6             	mov    rax,r14
    187b:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    187f:	25 21 0a 00 00       	and    eax,0xa21
    1884:	48 3d 20 02 00 00    	cmp    rax,0x220
    188a:	0f 85 86 00 00 00    	jne    0x1916
    1890:	48 8b 75 c0          	mov    rsi,QWORD PTR [rbp-0x40]
    1894:	48 89 55 d0          	mov    QWORD PTR [rbp-0x30],rdx
    1898:	eb 7c                	jmp    0x1916
    189a:	4d 03 ef             	add    r13,r15
    189d:	4c 89 6d 78          	mov    QWORD PTR [rbp+0x78],r13
    18a1:	49 83 ff 01          	cmp    r15,0x1
    18a5:	75 04                	jne    0x18ab
    18a7:	33 c0                	xor    eax,eax
    18a9:	eb 08                	jmp    0x18b3
    18ab:	41 0f be 45 01       	movsx  eax,BYTE PTR [r13+0x1]
    18b0:	c1 e0 08             	shl    eax,0x8
    18b3:	48 63 c8             	movsxd rcx,eax
    18b6:	41 0f b6 45 00       	movzx  eax,BYTE PTR [r13+0x0]
    18bb:	48 0b c8             	or     rcx,rax
    18be:	48 23 4d c8          	and    rcx,QWORD PTR [rbp-0x38]
    18c2:	e9 21 fb ff ff       	jmp    0x13e8
    18c7:	48 8d 1d da 0e 00 00 	lea    rbx,[rip+0xeda]        # 0x27a8
    18ce:	4c 89 45 78          	mov    QWORD PTR [rbp+0x78],r8
    18d2:	4d 8b e8             	mov    r13,r8
    18d5:	eb 3f                	jmp    0x1916
    18d7:	4d 03 ef             	add    r13,r15
    18da:	48 8d 1d c3 0e 00 00 	lea    rbx,[rip+0xec3]        # 0x27a4
    18e1:	49 83 ff 01          	cmp    r15,0x1
    18e5:	75 04                	jne    0x18eb
    18e7:	33 c0                	xor    eax,eax
    18e9:	eb 08                	jmp    0x18f3
    18eb:	41 0f be 45 01       	movsx  eax,BYTE PTR [r13+0x1]
    18f0:	c1 e0 08             	shl    eax,0x8
    18f3:	48 63 c8             	movsxd rcx,eax
    18f6:	41 0f b6 45 00       	movzx  eax,BYTE PTR [r13+0x0]
    18fb:	48 0b c8             	or     rcx,rax
    18fe:	48 23 4d c8          	and    rcx,QWORD PTR [rbp-0x38]
    1902:	48 83 f9 0d          	cmp    rcx,0xd
    1906:	48 89 4d b8          	mov    QWORD PTR [rbp-0x48],rcx
    190a:	4c 0f 45 ea          	cmovne r13,rdx
    190e:	4c 89 6d 78          	mov    QWORD PTR [rbp+0x78],r13
    1912:	44 8b 5d 80          	mov    r11d,DWORD PTR [rbp-0x80]
    1916:	49 8b ce             	mov    rcx,r14
    1919:	81 e1 00 04 00 00    	and    ecx,0x400
    191f:	8b c1                	mov    eax,ecx
    1921:	48 f7 d8             	neg    rax
    1924:	48 1b d2             	sbb    rdx,rdx
    1927:	48 f7 da             	neg    rdx
    192a:	48 ff c2             	inc    rdx
    192d:	48 f7 d9             	neg    rcx
    1930:	4d 1b c9             	sbb    r9,r9
    1933:	41 81 e1 00 ff 00 00 	and    r9d,0xff00
    193a:	49 81 c1 ff 00 00 00 	add    r9,0xff
    1941:	4c 89 8d 88 00 00 00 	mov    QWORD PTR [rbp+0x88],r9
    1948:	49 0f ba e6 0c       	bt     r14,0xc
    194d:	73 08                	jae    0x1957
    194f:	48 f7 da             	neg    rdx
    1952:	4c 8b fa             	mov    r15,rdx
    1955:	eb 3b                	jmp    0x1992
    1957:	45 33 d2             	xor    r10d,r10d
    195a:	4c 8b c3             	mov    r8,rbx
    195d:	4c 3b d6             	cmp    r10,rsi
    1960:	72 0a                	jb     0x196c
    1962:	4c 8b fa             	mov    r15,rdx
    1965:	49 0f ba e6 0b       	bt     r14,0xb
    196a:	72 22                	jb     0x198e
    196c:	41 0f be 40 01       	movsx  eax,BYTE PTR [r8+0x1]
    1971:	4c 8b fa             	mov    r15,rdx
    1974:	c1 e0 08             	shl    eax,0x8
    1977:	48 63 c8             	movsxd rcx,eax
    197a:	41 0f b6 00          	movzx  eax,BYTE PTR [r8]
    197e:	48 0b c8             	or     rcx,rax
    1981:	49 85 c9             	test   r9,rcx
    1984:	74 08                	je     0x198e
    1986:	49 ff c2             	inc    r10
    1989:	4c 03 c2             	add    r8,rdx
    198c:	eb cf                	jmp    0x195d
    198e:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
    1992:	49 3b f2             	cmp    rsi,r10
    1995:	49 0f 42 f2          	cmovb  rsi,r10
    1999:	48 89 75 a8          	mov    QWORD PTR [rbp-0x58],rsi
    199d:	49 8b f6             	mov    rsi,r14
    19a0:	4c 8b 4d a8          	mov    r9,QWORD PTR [rbp-0x58]
    19a4:	81 e6 01 02 00 00    	and    esi,0x201
    19aa:	48 89 75 18          	mov    QWORD PTR [rbp+0x18],rsi
    19ae:	48 81 fe 00 02 00 00 	cmp    rsi,0x200
    19b5:	75 45                	jne    0x19fc
    19b7:	4c 8b 45 c0          	mov    r8,QWORD PTR [rbp-0x40]
    19bb:	8b 4d 98             	mov    ecx,DWORD PTR [rbp-0x68]
    19be:	4d 2b c1             	sub    r8,r9
    19c1:	49 8b c0             	mov    rax,r8
    19c4:	48 0f af c1          	imul   rax,rcx
    19c8:	48 01 45 88          	add    QWORD PTR [rbp-0x78],rax
    19cc:	49 0f ba e6 0d       	bt     r14,0xd
    19d1:	72 29                	jb     0x19fc
    19d3:	48 8b 55 90          	mov    rdx,QWORD PTR [rbp-0x70]
    19d7:	4d 85 e4             	test   r12,r12
    19da:	74 24                	je     0x1a00
    19dc:	48 89 4c 24 20       	mov    QWORD PTR [rsp+0x20],rcx
    19e1:	41 b9 20 00 00 00    	mov    r9d,0x20
    19e7:	49 8b cc             	mov    rcx,r12
    19ea:	e8 9d f5 ff ff       	call   0xf8c
    19ef:	4c 8b 55 a0          	mov    r10,QWORD PTR [rbp-0x60]
    19f3:	4c 8b e0             	mov    r12,rax
    19f6:	4c 8b 4d a8          	mov    r9,QWORD PTR [rbp-0x58]
    19fa:	eb 04                	jmp    0x1a00
    19fc:	48 8b 55 90          	mov    rdx,QWORD PTR [rbp-0x70]
    1a00:	48 8b 4d 88          	mov    rcx,QWORD PTR [rbp-0x78]
    1a04:	40 84 ff             	test   dil,dil
    1a07:	0f 84 ea 01 00 00    	je     0x1bf7
    1a0d:	45 84 db             	test   r11b,r11b
    1a10:	74 4f                	je     0x1a61
    1a12:	8b 55 98             	mov    edx,DWORD PTR [rbp-0x68]
    1a15:	48 03 ca             	add    rcx,rdx
    1a18:	48 89 4d 88          	mov    QWORD PTR [rbp-0x78],rcx
    1a1c:	49 0f ba e6 0d       	bt     r14,0xd
    1a21:	72 3e                	jb     0x1a61
    1a23:	4d 85 e4             	test   r12,r12
    1a26:	74 39                	je     0x1a61
    1a28:	48 8b 45 90          	mov    rax,QWORD PTR [rbp-0x70]
    1a2c:	33 c9                	xor    ecx,ecx
    1a2e:	45 0f b6 c3          	movzx  r8d,r11b
    1a32:	4c 3b e0             	cmp    r12,rax
    1a35:	73 26                	jae    0x1a5d
    1a37:	45 88 04 24          	mov    BYTE PTR [r12],r8b
    1a3b:	48 83 fa 01          	cmp    rdx,0x1
    1a3f:	74 10                	je     0x1a51
    1a41:	49 8b c0             	mov    rax,r8
    1a44:	48 c1 e8 08          	shr    rax,0x8
    1a48:	41 88 44 24 01       	mov    BYTE PTR [r12+0x1],al
    1a4d:	48 8b 45 90          	mov    rax,QWORD PTR [rbp-0x70]
    1a51:	4c 03 e2             	add    r12,rdx
    1a54:	48 ff c1             	inc    rcx
    1a57:	48 83 f9 01          	cmp    rcx,0x1
    1a5b:	7c d5                	jl     0x1a32
    1a5d:	48 8b 4d 88          	mov    rcx,QWORD PTR [rbp-0x78]
    1a61:	44 8b 5d 98          	mov    r11d,DWORD PTR [rbp-0x68]
    1a65:	4d 8b c1             	mov    r8,r9
    1a68:	4d 2b c2             	sub    r8,r10
    1a6b:	49 8b fe             	mov    rdi,r14
    1a6e:	49 8b c0             	mov    rax,r8
    1a71:	49 0f af c3          	imul   rax,r11
    1a75:	48 03 c8             	add    rcx,rax
    1a78:	48 89 4d 88          	mov    QWORD PTR [rbp-0x78],rcx
    1a7c:	81 e7 00 20 00 00    	and    edi,0x2000
    1a82:	75 1d                	jne    0x1aa1
    1a84:	4d 85 e4             	test   r12,r12
    1a87:	74 18                	je     0x1aa1
    1a89:	48 8b 55 90          	mov    rdx,QWORD PTR [rbp-0x70]
    1a8d:	44 8d 4f 30          	lea    r9d,[rdi+0x30]
    1a91:	49 8b cc             	mov    rcx,r12
    1a94:	4c 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],r11
    1a99:	e8 ee f4 ff ff       	call   0xf8c
    1a9e:	4c 8b e0             	mov    r12,rax
    1aa1:	44 8b 4d 80          	mov    r9d,DWORD PTR [rbp-0x80]
    1aa5:	4c 8b 55 a0          	mov    r10,QWORD PTR [rbp-0x60]
    1aa9:	45 33 c0             	xor    r8d,r8d
    1aac:	45 84 c9             	test   r9b,r9b
    1aaf:	41 0f 95 c0          	setne  r8b
    1ab3:	4d 3b c2             	cmp    r8,r10
    1ab6:	0f 83 d3 00 00 00    	jae    0x1b8f
    1abc:	4c 8b 8d 88 00 00 00 	mov    r9,QWORD PTR [rbp+0x88]
    1ac3:	48 8b 55 90          	mov    rdx,QWORD PTR [rbp-0x70]
    1ac7:	48 8b 75 d0          	mov    rsi,QWORD PTR [rbp-0x30]
    1acb:	4c 8b 6d 88          	mov    r13,QWORD PTR [rbp-0x78]
    1acf:	44 8a 75 68          	mov    r14b,BYTE PTR [rbp+0x68]
    1ad3:	0f be 43 01          	movsx  eax,BYTE PTR [rbx+0x1]
    1ad7:	4d 03 eb             	add    r13,r11
    1ada:	c1 e0 08             	shl    eax,0x8
    1add:	48 63 c8             	movsxd rcx,eax
    1ae0:	0f b6 03             	movzx  eax,BYTE PTR [rbx]
    1ae3:	48 0b c8             	or     rcx,rax
    1ae6:	49 23 c9             	and    rcx,r9
    1ae9:	48 85 ff             	test   rdi,rdi
    1aec:	75 3a                	jne    0x1b28
    1aee:	4d 85 e4             	test   r12,r12
    1af1:	74 35                	je     0x1b28
    1af3:	48 8b 45 90          	mov    rax,QWORD PTR [rbp-0x70]
    1af7:	33 d2                	xor    edx,edx
    1af9:	4c 3b e0             	cmp    r12,rax
    1afc:	73 26                	jae    0x1b24
    1afe:	41 88 0c 24          	mov    BYTE PTR [r12],cl
    1b02:	49 83 fb 01          	cmp    r11,0x1
    1b06:	74 10                	je     0x1b18
    1b08:	48 8b c1             	mov    rax,rcx
    1b0b:	48 c1 e8 08          	shr    rax,0x8
    1b0f:	41 88 44 24 01       	mov    BYTE PTR [r12+0x1],al
    1b14:	48 8b 45 90          	mov    rax,QWORD PTR [rbp-0x70]
    1b18:	4d 03 e3             	add    r12,r11
    1b1b:	48 ff c2             	inc    rdx
    1b1e:	48 83 fa 01          	cmp    rdx,0x1
    1b22:	7c d5                	jl     0x1af9
    1b24:	48 8b 55 90          	mov    rdx,QWORD PTR [rbp-0x70]
    1b28:	49 03 df             	add    rbx,r15
    1b2b:	49 ff c0             	inc    r8
    1b2e:	45 84 f6             	test   r14b,r14b
    1b31:	74 43                	je     0x1b76
    1b33:	48 ff c6             	inc    rsi
    1b36:	48 83 fe 03          	cmp    rsi,0x3
    1b3a:	75 3a                	jne    0x1b76
    1b3c:	33 f6                	xor    esi,esi
    1b3e:	49 ff c0             	inc    r8
    1b41:	4d 3b c2             	cmp    r8,r10
    1b44:	73 39                	jae    0x1b7f
    1b46:	4d 03 eb             	add    r13,r11
    1b49:	48 85 ff             	test   rdi,rdi
    1b4c:	75 28                	jne    0x1b76
    1b4e:	4d 85 e4             	test   r12,r12
    1b51:	74 23                	je     0x1b76
    1b53:	33 c0                	xor    eax,eax
    1b55:	4c 3b e2             	cmp    r12,rdx
    1b58:	73 1c                	jae    0x1b76
    1b5a:	41 c6 04 24 2c       	mov    BYTE PTR [r12],0x2c
    1b5f:	49 83 fb 01          	cmp    r11,0x1
    1b63:	74 05                	je     0x1b6a
    1b65:	41 88 74 24 01       	mov    BYTE PTR [r12+0x1],sil
    1b6a:	4d 03 e3             	add    r12,r11
    1b6d:	48 ff c0             	inc    rax
    1b70:	48 83 f8 01          	cmp    rax,0x1
    1b74:	7c df                	jl     0x1b55
    1b76:	4d 3b c2             	cmp    r8,r10
    1b79:	0f 82 54 ff ff ff    	jb     0x1ad3
    1b7f:	4c 8b 75 70          	mov    r14,QWORD PTR [rbp+0x70]
    1b83:	48 8b 75 18          	mov    rsi,QWORD PTR [rbp+0x18]
    1b87:	4c 89 6d 88          	mov    QWORD PTR [rbp-0x78],r13
    1b8b:	4c 8b 6d 78          	mov    r13,QWORD PTR [rbp+0x78]
    1b8f:	48 8b 5d 88          	mov    rbx,QWORD PTR [rbp-0x78]
    1b93:	48 81 fe 01 02 00 00 	cmp    rsi,0x201
    1b9a:	75 3b                	jne    0x1bd7
    1b9c:	48 8b 4d c0          	mov    rcx,QWORD PTR [rbp-0x40]
    1ba0:	48 2b 4d a8          	sub    rcx,QWORD PTR [rbp-0x58]
    1ba4:	48 8b c1             	mov    rax,rcx
    1ba7:	49 0f af c3          	imul   rax,r11
    1bab:	48 03 d8             	add    rbx,rax
    1bae:	48 89 5d 88          	mov    QWORD PTR [rbp-0x78],rbx
    1bb2:	48 85 ff             	test   rdi,rdi
    1bb5:	75 20                	jne    0x1bd7
    1bb7:	4d 85 e4             	test   r12,r12
    1bba:	74 1b                	je     0x1bd7
    1bbc:	48 8b 55 90          	mov    rdx,QWORD PTR [rbp-0x70]
    1bc0:	44 8d 4f 20          	lea    r9d,[rdi+0x20]
    1bc4:	4c 8b c1             	mov    r8,rcx
    1bc7:	4c 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],r11
    1bcc:	49 8b cc             	mov    rcx,r12
    1bcf:	e8 b8 f3 ff ff       	call   0xf8c
    1bd4:	4c 8b e0             	mov    r12,rax
    1bd7:	4c 8b 7d e0          	mov    r15,QWORD PTR [rbp-0x20]
    1bdb:	be 01 00 00 00       	mov    esi,0x1
    1be0:	4d 03 ef             	add    r13,r15
    1be3:	4c 89 6d 78          	mov    QWORD PTR [rbp+0x78],r13
    1be7:	4c 3b fe             	cmp    r15,rsi
    1bea:	0f 85 ab 00 00 00    	jne    0x1c9b
    1bf0:	33 c0                	xor    eax,eax
    1bf2:	e9 ac 00 00 00       	jmp    0x1ca3
    1bf7:	44 8b 5d 98          	mov    r11d,DWORD PTR [rbp-0x68]
    1bfb:	4d 8b c1             	mov    r8,r9
    1bfe:	4d 2b c2             	sub    r8,r10
    1c01:	49 8b fe             	mov    rdi,r14
    1c04:	49 8b c0             	mov    rax,r8
    1c07:	49 0f af c3          	imul   rax,r11
    1c0b:	48 03 c8             	add    rcx,rax
    1c0e:	48 89 4d 88          	mov    QWORD PTR [rbp-0x78],rcx
    1c12:	81 e7 00 20 00 00    	and    edi,0x2000
    1c18:	75 1d                	jne    0x1c37
    1c1a:	4d 85 e4             	test   r12,r12
    1c1d:	74 18                	je     0x1c37
    1c1f:	44 8d 4f 20          	lea    r9d,[rdi+0x20]
    1c23:	4c 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],r11
    1c28:	49 8b cc             	mov    rcx,r12
    1c2b:	e8 5c f3 ff ff       	call   0xf8c
    1c30:	48 8b 4d 88          	mov    rcx,QWORD PTR [rbp-0x78]
    1c34:	4c 8b e0             	mov    r12,rax
    1c37:	44 8b 4d 80          	mov    r9d,DWORD PTR [rbp-0x80]
    1c3b:	45 84 c9             	test   r9b,r9b
    1c3e:	0f 84 61 fe ff ff    	je     0x1aa5
    1c44:	49 03 cb             	add    rcx,r11
    1c47:	48 89 4d 88          	mov    QWORD PTR [rbp-0x78],rcx
    1c4b:	48 85 ff             	test   rdi,rdi
    1c4e:	0f 85 51 fe ff ff    	jne    0x1aa5
    1c54:	4d 85 e4             	test   r12,r12
    1c57:	0f 84 48 fe ff ff    	je     0x1aa5
    1c5d:	48 8b 45 90          	mov    rax,QWORD PTR [rbp-0x70]
    1c61:	33 c9                	xor    ecx,ecx
    1c63:	41 0f b6 d1          	movzx  edx,r9b
    1c67:	4c 3b e0             	cmp    r12,rax
    1c6a:	0f 83 35 fe ff ff    	jae    0x1aa5
    1c70:	41 88 14 24          	mov    BYTE PTR [r12],dl
    1c74:	49 83 fb 01          	cmp    r11,0x1
    1c78:	74 10                	je     0x1c8a
    1c7a:	48 8b c2             	mov    rax,rdx
    1c7d:	48 c1 e8 08          	shr    rax,0x8
    1c81:	41 88 44 24 01       	mov    BYTE PTR [r12+0x1],al
    1c86:	48 8b 45 90          	mov    rax,QWORD PTR [rbp-0x70]
    1c8a:	4d 03 e3             	add    r12,r11
    1c8d:	48 ff c1             	inc    rcx
    1c90:	48 83 f9 01          	cmp    rcx,0x1
    1c94:	7c d1                	jl     0x1c67
    1c96:	e9 0a fe ff ff       	jmp    0x1aa5
    1c9b:	41 0f be 45 01       	movsx  eax,BYTE PTR [r13+0x1]
    1ca0:	c1 e0 08             	shl    eax,0x8
    1ca3:	4c 8b 5d b0          	mov    r11,QWORD PTR [rbp-0x50]
    1ca7:	4c 8b 4d 90          	mov    r9,QWORD PTR [rbp-0x70]
    1cab:	48 63 c8             	movsxd rcx,eax
    1cae:	41 0f b6 45 00       	movzx  eax,BYTE PTR [r13+0x0]
    1cb3:	48 0b c8             	or     rcx,rax
    1cb6:	48 23 4d c8          	and    rcx,QWORD PTR [rbp-0x38]
    1cba:	48 89 4d b8          	mov    QWORD PTR [rbp-0x48],rcx
    1cbe:	0f 85 37 f4 ff ff    	jne    0x10fb
    1cc4:	8b 4d 98             	mov    ecx,DWORD PTR [rbp-0x68]
    1cc7:	33 d2                	xor    edx,edx
    1cc9:	49 0f ba e6 0d       	bt     r14,0xd
    1cce:	73 08                	jae    0x1cd8
    1cd0:	48 8b c3             	mov    rax,rbx
    1cd3:	48 f7 f1             	div    rcx
    1cd6:	eb 2f                	jmp    0x1d07
    1cd8:	49 8b c4             	mov    rax,r12
    1cdb:	4e 8d 04 09          	lea    r8,[rcx+r9*1]
    1cdf:	49 3b c0             	cmp    rax,r8
    1ce2:	73 17                	jae    0x1cfb
    1ce4:	c6 00 00             	mov    BYTE PTR [rax],0x0
    1ce7:	48 3b ce             	cmp    rcx,rsi
    1cea:	74 04                	je     0x1cf0
    1cec:	c6 40 01 00          	mov    BYTE PTR [rax+0x1],0x0
    1cf0:	48 03 c1             	add    rax,rcx
    1cf3:	48 03 d6             	add    rdx,rsi
    1cf6:	48 3b d6             	cmp    rdx,rsi
    1cf9:	7c e4                	jl     0x1cdf
    1cfb:	4c 2b 65 e8          	sub    r12,QWORD PTR [rbp-0x18]
    1cff:	49 8b c4             	mov    rax,r12
    1d02:	48 99                	cqo
    1d04:	48 f7 f9             	idiv   rcx
    1d07:	48 8b 9c 24 60 01 00 	mov    rbx,QWORD PTR [rsp+0x160]
    1d0e:	00 
    1d0f:	48 81 c4 20 01 00 00 	add    rsp,0x120
    1d16:	41 5f                	pop    r15
    1d18:	41 5e                	pop    r14
    1d1a:	41 5d                	pop    r13
    1d1c:	41 5c                	pop    r12
    1d1e:	5f                   	pop    rdi
    1d1f:	5e                   	pop    rsi
    1d20:	5d                   	pop    rbp
    1d21:	c3                   	ret
    1d22:	cc                   	int3
    1d23:	cc                   	int3
    1d24:	4c 8b dc             	mov    r11,rsp
    1d27:	4d 89 4b 20          	mov    QWORD PTR [r11+0x20],r9
    1d2b:	48 83 ec 38          	sub    rsp,0x38
    1d2f:	49 83 63 f0 00       	and    QWORD PTR [r11-0x10],0x0
    1d34:	49 8d 43 28          	lea    rax,[r11+0x28]
    1d38:	49 89 43 e8          	mov    QWORD PTR [r11-0x18],rax
    1d3c:	e8 7f f2 ff ff       	call   0xfc0
    1d41:	48 83 c4 38          	add    rsp,0x38
    1d45:	c3                   	ret

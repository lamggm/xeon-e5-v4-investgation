
/home/lamggm/.cache/xeon-v4-research/v3x4-0.10b-i406f1-rc9.efi:     file format pei-x86-64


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
     2b0:	48 89 05 31 28 00 00 	mov    QWORD PTR [rip+0x2831],rax        # 0x2ae8
     2b7:	48 8b 42 58          	mov    rax,QWORD PTR [rdx+0x58]
     2bb:	48 89 05 36 28 00 00 	mov    QWORD PTR [rip+0x2836],rax        # 0x2af8
     2c2:	48 89 0d 27 28 00 00 	mov    QWORD PTR [rip+0x2827],rcx        # 0x2af0
     2c9:	48 89 15 10 28 00 00 	mov    QWORD PTR [rip+0x2810],rdx        # 0x2ae0
     2d0:	e8 07 00 00 00       	call   0x2dc
     2d5:	48 83 c4 28          	add    rsp,0x28
     2d9:	c3                   	ret
     2da:	cc                   	int3
     2db:	cc                   	int3
     2dc:	40 53                	rex push rbx
     2de:	48 83 ec 40          	sub    rsp,0x40
     2e2:	48 8b 42 40          	mov    rax,QWORD PTR [rdx+0x40]
     2e6:	48 8b da             	mov    rbx,rdx
     2e9:	48 8d 15 f0 1a 00 00 	lea    rdx,[rip+0x1af0]        # 0x1de0
     2f0:	48 8b c8             	mov    rcx,rax
     2f3:	ff 50 08             	call   QWORD PTR [rax+0x8]
     2f6:	48 85 c0             	test   rax,rax
     2f9:	0f 88 f6 00 00 00    	js     0x3f5
     2ff:	41 b9 04 00 00 00    	mov    r9d,0x4
     305:	4c 8d 05 64 1b 00 00 	lea    r8,[rip+0x1b64]        # 0x1e70
     30c:	48 8d 15 85 1b 00 00 	lea    rdx,[rip+0x1b85]        # 0x1e98
     313:	48 8d 0d ae 1b 00 00 	lea    rcx,[rip+0x1bae]        # 0x1ec8
     31a:	e8 cd 0c 00 00       	call   0xfec
     31f:	48 8b cb             	mov    rcx,rbx
     322:	e8 f5 00 00 00       	call   0x41c
     327:	48 85 c0             	test   rax,rax
     32a:	0f 88 c5 00 00 00    	js     0x3f5
     330:	48 8b 0d d1 27 00 00 	mov    rcx,QWORD PTR [rip+0x27d1]        # 0x2b08
     337:	48 81 c1 60 06 00 00 	add    rcx,0x660
     33e:	e8 a1 01 00 00       	call   0x4e4
     343:	48 85 c0             	test   rax,rax
     346:	0f 88 a9 00 00 00    	js     0x3f5
     34c:	e8 47 02 00 00       	call   0x598
     351:	48 85 c0             	test   rax,rax
     354:	0f 88 9b 00 00 00    	js     0x3f5
     35a:	48 8b 15 bf 27 00 00 	mov    rdx,QWORD PTR [rip+0x27bf]        # 0x2b20
     361:	eb 79                	jmp    0x3dc
     363:	48 69 c2 98 01 00 00 	imul   rax,rdx,0x198
     36a:	4c 8b 84 08 80 01 00 	mov    r8,QWORD PTR [rax+rcx*1+0x180]
     371:	00 
     372:	4c 39 81 68 06 00 00 	cmp    QWORD PTR [rcx+0x668],r8
     379:	75 09                	jne    0x384
     37b:	33 c9                	xor    ecx,ecx
     37d:	e8 46 06 00 00       	call   0x9c8
     382:	eb 47                	jmp    0x3cb
     384:	48 8b 05 8d 27 00 00 	mov    rax,QWORD PTR [rip+0x278d]        # 0x2b18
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
     3b5:	48 8b 15 64 27 00 00 	mov    rdx,QWORD PTR [rip+0x2764]        # 0x2b20
     3bc:	48 8d 0d 4d 1b 00 00 	lea    rcx,[rip+0x1b4d]        # 0x1f10
     3c3:	4c 8b c0             	mov    r8,rax
     3c6:	e8 21 0c 00 00       	call   0xfec
     3cb:	48 8b 15 4e 27 00 00 	mov    rdx,QWORD PTR [rip+0x274e]        # 0x2b20
     3d2:	48 ff c2             	inc    rdx
     3d5:	48 89 15 44 27 00 00 	mov    QWORD PTR [rip+0x2744],rdx        # 0x2b20
     3dc:	48 8b 0d 25 27 00 00 	mov    rcx,QWORD PTR [rip+0x2725]        # 0x2b08
     3e3:	48 8b 81 60 06 00 00 	mov    rax,QWORD PTR [rcx+0x660]
     3ea:	48 3b 10             	cmp    rdx,QWORD PTR [rax]
     3ed:	0f 82 70 ff ff ff    	jb     0x363
     3f3:	eb 07                	jmp    0x3fc
     3f5:	48 8b 0d 0c 27 00 00 	mov    rcx,QWORD PTR [rip+0x270c]        # 0x2b08
     3fc:	80 b9 70 06 00 00 01 	cmp    BYTE PTR [rcx+0x670],0x1
     403:	75 0c                	jne    0x411
     405:	48 8d 0d 84 1b 00 00 	lea    rcx,[rip+0x1b84]        # 0x1f90
     40c:	e8 db 0b 00 00       	call   0xfec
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
     429:	ba 78 06 00 00       	mov    edx,0x678
     42e:	c7 45 f0 05 a6 dd 3f 	mov    DWORD PTR [rbp-0x10],0x3fdda605
     435:	48 8b d9             	mov    rbx,rcx
     438:	c7 45 f4 6e a7 46 4f 	mov    DWORD PTR [rbp-0xc],0x4f46a76e
     43f:	c7 45 f8 ad 29 12 f4 	mov    DWORD PTR [rbp-0x8],0xf41229ad
     446:	c7 45 fc 53 1b 3d 08 	mov    DWORD PTR [rbp-0x4],0x83d1b53
     44d:	e8 e2 0a 00 00       	call   0xf34
     452:	48 89 05 af 26 00 00 	mov    QWORD PTR [rip+0x26af],rax        # 0x2b08
     459:	48 85 c0             	test   rax,rax
     45c:	75 0c                	jne    0x46a
     45e:	48 b8 09 00 00 00 00 	movabs rax,0x8000000000000009
     465:	00 00 80 
     468:	eb 6f                	jmp    0x4d9
     46a:	ba 78 06 00 00       	mov    edx,0x678
     46f:	48 8b c8             	mov    rcx,rax
     472:	e8 1d 0a 00 00       	call   0xe94
     477:	4c 8b 5b 60          	mov    r11,QWORD PTR [rbx+0x60]
     47b:	4c 8d 05 96 26 00 00 	lea    r8,[rip+0x2696]        # 0x2b18
     482:	33 d2                	xor    edx,edx
     484:	48 8d 4d f0          	lea    rcx,[rbp-0x10]
     488:	41 ff 93 40 01 00 00 	call   QWORD PTR [r11+0x140]
     48f:	48 8b d8             	mov    rbx,rax
     492:	48 85 c0             	test   rax,rax
     495:	79 14                	jns    0x4ab
     497:	48 8d 0d 72 1b 00 00 	lea    rcx,[rip+0x1b72]        # 0x2010
     49e:	48 8b d3             	mov    rdx,rbx
     4a1:	e8 46 0b 00 00       	call   0xfec
     4a6:	48 8b c3             	mov    rax,rbx
     4a9:	eb 2e                	jmp    0x4d9
     4ab:	48 8b 05 66 26 00 00 	mov    rax,QWORD PTR [rip+0x2666]        # 0x2b18
     4b2:	48 8b 15 4f 26 00 00 	mov    rdx,QWORD PTR [rip+0x264f]        # 0x2b08
     4b9:	48 8b c8             	mov    rcx,rax
     4bc:	48 81 c2 68 06 00 00 	add    rdx,0x668
     4c3:	ff 50 30             	call   QWORD PTR [rax+0x30]
     4c6:	48 8b d8             	mov    rbx,rax
     4c9:	48 85 c0             	test   rax,rax
     4cc:	79 09                	jns    0x4d7
     4ce:	48 8d 0d ab 1b 00 00 	lea    rcx,[rip+0x1bab]        # 0x2080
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
     503:	e8 2c 0a 00 00       	call   0xf34
     508:	33 ff                	xor    edi,edi
     50a:	48 8b d8             	mov    rbx,rax
     50d:	48 85 c0             	test   rax,rax
     510:	75 0c                	jne    0x51e
     512:	48 b8 09 00 00 00 00 	movabs rax,0x8000000000000009
     519:	00 00 80 
     51c:	eb 64                	jmp    0x582
     51e:	48 8b d6             	mov    rdx,rsi
     521:	48 8b cb             	mov    rcx,rbx
     524:	e8 6b 09 00 00       	call   0xe94
     529:	48 8b 05 e8 25 00 00 	mov    rax,QWORD PTR [rip+0x25e8]        # 0x2b18
     530:	48 8d 73 08          	lea    rsi,[rbx+0x8]
     534:	4c 8d 43 10          	lea    r8,[rbx+0x10]
     538:	48 8b d6             	mov    rdx,rsi
     53b:	48 8b c8             	mov    rcx,rax
     53e:	ff 10                	call   QWORD PTR [rax]
     540:	48 85 c0             	test   rax,rax
     543:	78 3d                	js     0x582
     545:	48 39 3e             	cmp    QWORD PTR [rsi],rdi
     548:	76 30                	jbe    0x57a
     54a:	48 8b 05 c7 25 00 00 	mov    rax,QWORD PTR [rip+0x25c7]        # 0x2b18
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
     5bb:	48 8d 0d 26 1b 00 00 	lea    rcx,[rip+0x1b26]        # 0x20e8
     5c2:	e8 25 0a 00 00       	call   0xfec
     5c7:	4c 8b 0d 3a 25 00 00 	mov    r9,QWORD PTR [rip+0x253a]        # 0x2b08
     5ce:	45 33 ff             	xor    r15d,r15d
     5d1:	4c 89 7d e7          	mov    QWORD PTR [rbp-0x19],r15
     5d5:	41 8b f7             	mov    esi,r15d
     5d8:	4c 89 7d ef          	mov    QWORD PTR [rbp-0x11],r15
     5dc:	41 8b ff             	mov    edi,r15d
     5df:	41 8b df             	mov    ebx,r15d
     5e2:	49 8b 81 60 06 00 00 	mov    rax,QWORD PTR [r9+0x660]
     5e9:	45 8d 67 01          	lea    r12d,[r15+0x1]
     5ed:	4c 39 78 08          	cmp    QWORD PTR [rax+0x8],r15
     5f1:	0f 86 da 00 00 00    	jbe    0x6d1
     5f7:	48 8b 05 1a 25 00 00 	mov    rax,QWORD PTR [rip+0x251a]        # 0x2b18
     5fe:	4c 8d 45 f7          	lea    r8,[rbp-0x9]
     602:	48 8b d3             	mov    rdx,rbx
     605:	48 8b c8             	mov    rcx,rax
     608:	ff 50 08             	call   QWORD PTR [rax+0x8]
     60b:	49 03 f4             	add    rsi,r12
     60e:	44 39 65 0b          	cmp    DWORD PTR [rbp+0xb],r12d
     612:	75 07                	jne    0x61b
     614:	49 3b fc             	cmp    rdi,r12
     617:	49 0f 45 fc          	cmovne rdi,r12
     61b:	4c 8b 0d e6 24 00 00 	mov    r9,QWORD PTR [rip+0x24e6]        # 0x2b08
     622:	49 8b 81 60 06 00 00 	mov    rax,QWORD PTR [r9+0x660]
     629:	48 8b 48 08          	mov    rcx,QWORD PTR [rax+0x8]
     62d:	49 2b cc             	sub    rcx,r12
     630:	48 3b d9             	cmp    rbx,rcx
     633:	74 67                	je     0x69c
     635:	8b 45 03             	mov    eax,DWORD PTR [rbp+0x3]
     638:	4c 8b 15 e1 24 00 00 	mov    r10,QWORD PTR [rip+0x24e1]        # 0x2b20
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
     67f:	4c 89 15 9a 24 00 00 	mov    QWORD PTR [rip+0x249a],r10        # 0x2b20
     686:	49 8b 81 60 06 00 00 	mov    rax,QWORD PTR [r9+0x660]
     68d:	49 03 dc             	add    rbx,r12
     690:	48 3b 58 08          	cmp    rbx,QWORD PTR [rax+0x8]
     694:	0f 82 5d ff ff ff    	jb     0x5f7
     69a:	eb 35                	jmp    0x6d1
     69c:	4c 69 05 79 24 00 00 	imul   r8,QWORD PTR [rip+0x2479],0x198        # 0x2b20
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
     6d1:	49 8b 81 60 06 00 00 	mov    rax,QWORD PTR [r9+0x660]
     6d8:	4d 8b c7             	mov    r8,r15
     6db:	4c 89 3d 3e 24 00 00 	mov    QWORD PTR [rip+0x243e],r15        # 0x2b20
     6e2:	4c 39 38             	cmp    QWORD PTR [rax],r15
     6e5:	0f 86 8f 02 00 00    	jbe    0x97a
     6eb:	4c 8d 1d 0e f9 ff ff 	lea    r11,[rip+0xfffffffffffff90e]        # 0x0
     6f2:	43 8b 84 83 00 26 00 	mov    eax,DWORD PTR [r11+r8*4+0x2600]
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
     760:	e8 7b 05 00 00       	call   0xce0
     765:	48 83 c6 04          	add    rsi,0x4
     769:	48 83 c7 04          	add    rdi,0x4
     76d:	4d 2b f4             	sub    r14,r12
     770:	75 de                	jne    0x750
     772:	49 03 dc             	add    rbx,r12
     775:	48 83 fb 03          	cmp    rbx,0x3
     779:	72 ab                	jb     0x726
     77b:	48 8b 1d 9e 23 00 00 	mov    rbx,QWORD PTR [rip+0x239e]        # 0x2b20
     782:	4c 8d 4d 0f          	lea    r9,[rbp+0xf]
     786:	4c 8b 1d 7b 23 00 00 	mov    r11,QWORD PTR [rip+0x237b]        # 0x2b08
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
     812:	48 8d 0d 0f 19 00 00 	lea    rcx,[rip+0x190f]        # 0x2128
     819:	4f 8b 8c 1a 88 01 00 	mov    r9,QWORD PTR [r10+r11*1+0x188]
     820:	00 
     821:	48 8b d3             	mov    rdx,rbx
     824:	48 89 44 24 20       	mov    QWORD PTR [rsp+0x20],rax
     829:	e8 be 07 00 00       	call   0xfec
     82e:	4c 8b 05 eb 22 00 00 	mov    r8,QWORD PTR [rip+0x22eb]        # 0x2b20
     835:	4c 8d 1d c4 f7 ff ff 	lea    r11,[rip+0xfffffffffffff7c4]        # 0x0
     83c:	4c 8b 0d c5 22 00 00 	mov    r9,QWORD PTR [rip+0x22c5]        # 0x2b08
     843:	b9 ce 00 00 00       	mov    ecx,0xce
     848:	4d 69 d0 98 01 00 00 	imul   r10,r8,0x198
     84f:	43 8b 84 83 00 26 00 	mov    eax,DWORD PTR [r11+r8*4+0x2600]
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
     895:	48 89 05 64 22 00 00 	mov    QWORD PTR [rip+0x2264],rax        # 0x2b00
     89c:	33 c0                	xor    eax,eax
     89e:	0f 30                	wrmsr
     8a0:	0f 32                	rdmsr
     8a2:	48 c1 e2 20          	shl    rdx,0x20
     8a6:	48 0b c2             	or     rax,rdx
     8a9:	48 8b c8             	mov    rcx,rax
     8ac:	48 89 05 5d 22 00 00 	mov    QWORD PTR [rip+0x225d],rax        # 0x2b10
     8b3:	48 c1 e9 20          	shr    rcx,0x20
     8b7:	80 f9 07             	cmp    cl,0x7
     8ba:	75 09                	jne    0x8c5
     8bc:	45 88 a1 70 06 00 00 	mov    BYTE PTR [r9+0x670],r12b
     8c3:	eb 08                	jmp    0x8cd
     8c5:	84 c9                	test   cl,cl
     8c7:	0f 85 e0 00 00 00    	jne    0x9ad
     8cd:	0f b6 c0             	movzx  eax,al
     8d0:	b9 20 06 00 00       	mov    ecx,0x620
     8d5:	4b 89 44 0a 10       	mov    QWORD PTR [r10+r9*1+0x10],rax
     8da:	4b 89 44 0a 20       	mov    QWORD PTR [r10+r9*1+0x20],rax
     8df:	43 8b 84 83 00 26 00 	mov    eax,DWORD PTR [r11+r8*4+0x2600]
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
     912:	48 89 05 e7 21 00 00 	mov    QWORD PTR [rip+0x21e7],rax        # 0x2b00
     919:	33 c0                	xor    eax,eax
     91b:	0f 30                	wrmsr
     91d:	0f 32                	rdmsr
     91f:	48 c1 e2 20          	shl    rdx,0x20
     923:	48 0b c2             	or     rax,rdx
     926:	48 8b c8             	mov    rcx,rax
     929:	48 89 05 e0 21 00 00 	mov    QWORD PTR [rip+0x21e0],rax        # 0x2b10
     930:	48 c1 e9 20          	shr    rcx,0x20
     934:	80 f9 07             	cmp    cl,0x7
     937:	75 09                	jne    0x942
     939:	45 88 a1 70 06 00 00 	mov    BYTE PTR [r9+0x670],r12b
     940:	eb 04                	jmp    0x946
     942:	84 c9                	test   cl,cl
     944:	75 5e                	jne    0x9a4
     946:	0f b6 c0             	movzx  eax,al
     949:	4b 89 44 0a 38       	mov    QWORD PTR [r10+r9*1+0x38],rax
     94e:	4b 89 44 0a 48       	mov    QWORD PTR [r10+r9*1+0x48],rax
     953:	43 8b 84 83 00 26 00 	mov    eax,DWORD PTR [r11+r8*4+0x2600]
     95a:	00 
     95b:	4d 03 c4             	add    r8,r12
     95e:	43 89 44 0a 50       	mov    DWORD PTR [r10+r9*1+0x50],eax
     963:	49 8b 81 60 06 00 00 	mov    rax,QWORD PTR [r9+0x660]
     96a:	4c 89 05 af 21 00 00 	mov    QWORD PTR [rip+0x21af],r8        # 0x2b20
     971:	4c 3b 00             	cmp    r8,QWORD PTR [rax]
     974:	0f 82 78 fd ff ff    	jb     0x6f2
     97a:	4c 89 3d 9f 21 00 00 	mov    QWORD PTR [rip+0x219f],r15        # 0x2b20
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
     9a4:	48 8d 0d 35 18 00 00 	lea    rcx,[rip+0x1835]        # 0x21e0
     9ab:	eb 07                	jmp    0x9b4
     9ad:	48 8d 0d ac 17 00 00 	lea    rcx,[rip+0x17ac]        # 0x2160
     9b4:	e8 33 06 00 00       	call   0xfec
     9b9:	48 b8 15 00 00 00 00 	movabs rax,0x8000000000000015
     9c0:	00 00 80 
     9c3:	eb be                	jmp    0x983
     9c5:	cc                   	int3
     9c6:	cc                   	int3
     9c7:	cc                   	int3
     9c8:	48 83 ec 38          	sub    rsp,0x38
     9cc:	48 8b 15 4d 21 00 00 	mov    rdx,QWORD PTR [rip+0x214d]        # 0x2b20
     9d3:	48 8d 0d 66 18 00 00 	lea    rcx,[rip+0x1866]        # 0x2240
     9da:	e8 0d 06 00 00       	call   0xfec
     9df:	b9 94 01 00 00       	mov    ecx,0x194
     9e4:	0f 32                	rdmsr
     9e6:	48 c1 e2 20          	shl    rdx,0x20
     9ea:	48 0b c2             	or     rax,rdx
     9ed:	48 89 05 1c 21 00 00 	mov    QWORD PTR [rip+0x211c],rax        # 0x2b10
     9f4:	48 0f ba e0 14       	bt     rax,0x14
     9f9:	73 10                	jae    0xa0b
     9fb:	48 8d 0d 8e 18 00 00 	lea    rcx,[rip+0x188e]        # 0x2290
     a02:	48 83 c4 38          	add    rsp,0x38
     a06:	e9 e1 05 00 00       	jmp    0xfec
     a0b:	48 69 0d 0a 21 00 00 	imul   rcx,QWORD PTR [rip+0x210a],0x198        # 0x2b20
     a12:	98 01 00 00 
     a16:	48 8b 05 eb 20 00 00 	mov    rax,QWORD PTR [rip+0x20eb]        # 0x2b08
     a1d:	41 b8 f1 06 04 00    	mov    r8d,0x406f1
     a23:	8b 54 01 7c          	mov    edx,DWORD PTR [rcx+rax*1+0x7c]
     a27:	41 3b d0             	cmp    edx,r8d
     a2a:	74 10                	je     0xa3c
     a2c:	48 8d 0d bd 18 00 00 	lea    rcx,[rip+0x18bd]        # 0x22f0
     a33:	48 83 c4 38          	add    rsp,0x38
     a37:	e9 b0 05 00 00       	jmp    0xfec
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
     a68:	48 89 05 a1 20 00 00 	mov    QWORD PTR [rip+0x20a1],rax        # 0x2b10
     a6f:	48 c1 e8 20          	shr    rax,0x20
     a73:	84 c0                	test   al,al
     a75:	74 09                	je     0xa80
     a77:	48 8d 0d f2 18 00 00 	lea    rcx,[rip+0x18f2]        # 0x2370
     a7e:	eb 82                	jmp    0xa02
     a80:	e8 0b 00 00 00       	call   0xa90
     a85:	48 83 c4 38          	add    rsp,0x38
     a89:	e9 ee 00 00 00       	jmp    0xb7c
     a8e:	cc                   	int3
     a8f:	cc                   	int3
     a90:	48 83 ec 28          	sub    rsp,0x28
     a94:	48 69 05 81 20 00 00 	imul   rax,QWORD PTR [rip+0x2081],0x198        # 0x2b20
     a9b:	98 01 00 00 
     a9f:	48 8b 15 62 20 00 00 	mov    rdx,QWORD PTR [rip+0x2062]        # 0x2b08
     aa6:	48 8d 0d 43 19 00 00 	lea    rcx,[rip+0x1943]        # 0x23f0
     aad:	4c 8b 44 10 20       	mov    r8,QWORD PTR [rax+rdx*1+0x20]
     ab2:	48 8b 94 10 88 01 00 	mov    rdx,QWORD PTR [rax+rdx*1+0x188]
     ab9:	00 
     aba:	e8 2d 05 00 00       	call   0xfec
     abf:	4c 8b 15 42 20 00 00 	mov    r10,QWORD PTR [rip+0x2042]        # 0x2b08
     ac6:	45 33 c0             	xor    r8d,r8d
     ac9:	4c 69 0d 4c 20 00 00 	imul   r9,QWORD PTR [rip+0x204c],0x198        # 0x2b20
     ad0:	98 01 00 00 
     ad4:	41 8b c8             	mov    ecx,r8d
     ad7:	4b 8b 44 11 20       	mov    rax,QWORD PTR [r9+r10*1+0x20]
     adc:	48 d3 e0             	shl    rax,cl
     adf:	48 83 c1 08          	add    rcx,0x8
     ae3:	4c 0b c0             	or     r8,rax
     ae6:	48 83 f9 40          	cmp    rcx,0x40
     aea:	72 eb                	jb     0xad7
     aec:	49 8b d0             	mov    rdx,r8
     aef:	49 8b c0             	mov    rax,r8
     af2:	48 c1 ea 20          	shr    rdx,0x20
     af6:	b9 ad 01 00 00       	mov    ecx,0x1ad
     afb:	0f 30                	wrmsr
     afd:	49 8b d0             	mov    rdx,r8
     b00:	b9 ae 01 00 00       	mov    ecx,0x1ae
     b05:	48 c1 ea 20          	shr    rdx,0x20
     b09:	0f 30                	wrmsr
     b0b:	48 b8 00 00 00 00 00 	movabs rax,0x8000000000000000
     b12:	00 00 80 
     b15:	b9 af 01 00 00       	mov    ecx,0x1af
     b1a:	4c 0b c0             	or     r8,rax
     b1d:	49 8b d0             	mov    rdx,r8
     b20:	49 8b c0             	mov    rax,r8
     b23:	48 c1 ea 20          	shr    rdx,0x20
     b27:	0f 30                	wrmsr
     b29:	b9 20 06 00 00       	mov    ecx,0x620
     b2e:	0f 32                	rdmsr
     b30:	48 c1 e2 20          	shl    rdx,0x20
     b34:	48 8d 0d 25 19 00 00 	lea    rcx,[rip+0x1925]        # 0x2460
     b3b:	48 0b c2             	or     rax,rdx
     b3e:	4b 8b 54 11 48       	mov    rdx,QWORD PTR [r9+r10*1+0x48]
     b43:	48 89 05 c6 1f 00 00 	mov    QWORD PTR [rip+0x1fc6],rax        # 0x2b10
     b4a:	48 25 00 ff ff ff    	and    rax,0xffffffffffffff00
     b50:	48 0b c2             	or     rax,rdx
     b53:	48 89 05 a6 1f 00 00 	mov    QWORD PTR [rip+0x1fa6],rax        # 0x2b00
     b5a:	e8 8d 04 00 00       	call   0xfec
     b5f:	48 8b 15 9a 1f 00 00 	mov    rdx,QWORD PTR [rip+0x1f9a]        # 0x2b00
     b66:	b9 20 06 00 00       	mov    ecx,0x620
     b6b:	48 8b c2             	mov    rax,rdx
     b6e:	48 c1 ea 20          	shr    rdx,0x20
     b72:	0f 30                	wrmsr
     b74:	48 83 c4 28          	add    rsp,0x28
     b78:	c3                   	ret
     b79:	cc                   	int3
     b7a:	cc                   	int3
     b7b:	cc                   	int3
     b7c:	40 57                	rex push rdi
     b7e:	48 83 ec 20          	sub    rsp,0x20
     b82:	48 8d 0d 47 19 00 00 	lea    rcx,[rip+0x1947]        # 0x24d0
     b89:	e8 5e 04 00 00       	call   0xfec
     b8e:	4c 69 05 87 1f 00 00 	imul   r8,QWORD PTR [rip+0x1f87],0x198        # 0x2b20
     b95:	98 01 00 00 
     b99:	4c 8b 0d 68 1f 00 00 	mov    r9,QWORD PTR [rip+0x1f68]        # 0x2b08
     ba0:	bf 50 01 00 00       	mov    edi,0x150
     ba5:	43 83 3c 08 00       	cmp    DWORD PTR [r8+r9*1],0x0
     baa:	74 3b                	je     0xbe7
     bac:	43 8b 04 08          	mov    eax,DWORD PTR [r8+r9*1]
     bb0:	8b cf                	mov    ecx,edi
     bb2:	4b 8b 54 08 10       	mov    rdx,QWORD PTR [r8+r9*1+0x10]
     bb7:	48 0b d0             	or     rdx,rax
     bba:	48 b8 00 00 00 00 11 	movabs rax,0x8000001100000000
     bc1:	00 00 80 
     bc4:	48 0b d0             	or     rdx,rax
     bc7:	48 89 15 32 1f 00 00 	mov    QWORD PTR [rip+0x1f32],rdx        # 0x2b00
     bce:	48 8b c2             	mov    rax,rdx
     bd1:	48 c1 ea 20          	shr    rdx,0x20
     bd5:	0f 30                	wrmsr
     bd7:	0f 32                	rdmsr
     bd9:	48 c1 e2 20          	shl    rdx,0x20
     bdd:	48 0b c2             	or     rax,rdx
     be0:	48 89 05 29 1f 00 00 	mov    QWORD PTR [rip+0x1f29],rax        # 0x2b10
     be7:	43 8b 44 08 28       	mov    eax,DWORD PTR [r8+r9*1+0x28]
     bec:	85 c0                	test   eax,eax
     bee:	74 37                	je     0xc27
     bf0:	4b 8b 54 08 38       	mov    rdx,QWORD PTR [r8+r9*1+0x38]
     bf5:	8b cf                	mov    ecx,edi
     bf7:	48 0b d0             	or     rdx,rax
     bfa:	48 b8 00 00 00 00 11 	movabs rax,0x8000021100000000
     c01:	02 00 80 
     c04:	48 0b d0             	or     rdx,rax
     c07:	48 89 15 f2 1e 00 00 	mov    QWORD PTR [rip+0x1ef2],rdx        # 0x2b00
     c0e:	48 8b c2             	mov    rax,rdx
     c11:	48 c1 ea 20          	shr    rdx,0x20
     c15:	0f 30                	wrmsr
     c17:	0f 32                	rdmsr
     c19:	48 c1 e2 20          	shl    rdx,0x20
     c1d:	48 0b c2             	or     rax,rdx
     c20:	48 89 05 e9 1e 00 00 	mov    QWORD PTR [rip+0x1ee9],rax        # 0x2b10
     c27:	43 8b 44 08 50       	mov    eax,DWORD PTR [r8+r9*1+0x50]
     c2c:	85 c0                	test   eax,eax
     c2e:	74 31                	je     0xc61
     c30:	8b d0                	mov    edx,eax
     c32:	8b cf                	mov    ecx,edi
     c34:	48 b8 00 00 00 00 11 	movabs rax,0x8000031100000000
     c3b:	03 00 80 
     c3e:	48 0b d0             	or     rdx,rax
     c41:	48 89 15 b8 1e 00 00 	mov    QWORD PTR [rip+0x1eb8],rdx        # 0x2b00
     c48:	48 8b c2             	mov    rax,rdx
     c4b:	48 c1 ea 20          	shr    rdx,0x20
     c4f:	0f 30                	wrmsr
     c51:	0f 32                	rdmsr
     c53:	48 c1 e2 20          	shl    rdx,0x20
     c57:	48 0b c2             	or     rax,rdx
     c5a:	48 89 05 af 1e 00 00 	mov    QWORD PTR [rip+0x1eaf],rax        # 0x2b10
     c61:	48 8d 0d e8 18 00 00 	lea    rcx,[rip+0x18e8]        # 0x2550
     c68:	e8 7f 03 00 00       	call   0xfec
     c6d:	48 b8 01 00 00 00 15 	movabs rax,0x8000001500000001
     c74:	00 00 80 
     c77:	ba 15 00 00 80       	mov    edx,0x80000015
     c7c:	48 89 05 7d 1e 00 00 	mov    QWORD PTR [rip+0x1e7d],rax        # 0x2b00
     c83:	8b cf                	mov    ecx,edi
     c85:	b8 01 00 00 00       	mov    eax,0x1
     c8a:	0f 30                	wrmsr
     c8c:	0f 32                	rdmsr
     c8e:	48 c1 e2 20          	shl    rdx,0x20
     c92:	48 8d 0d 07 19 00 00 	lea    rcx,[rip+0x1907]        # 0x25a0
     c99:	48 0b c2             	or     rax,rdx
     c9c:	48 89 05 6d 1e 00 00 	mov    QWORD PTR [rip+0x1e6d],rax        # 0x2b10
     ca3:	e8 44 03 00 00       	call   0xfec
     ca8:	48 b8 02 00 00 00 15 	movabs rax,0x8000001500000002
     caf:	00 00 80 
     cb2:	ba 15 00 00 80       	mov    edx,0x80000015
     cb7:	48 89 05 42 1e 00 00 	mov    QWORD PTR [rip+0x1e42],rax        # 0x2b00
     cbe:	8b cf                	mov    ecx,edi
     cc0:	b8 02 00 00 00       	mov    eax,0x2
     cc5:	0f 30                	wrmsr
     cc7:	0f 32                	rdmsr
     cc9:	48 c1 e2 20          	shl    rdx,0x20
     ccd:	48 0b c2             	or     rax,rdx
     cd0:	48 89 05 39 1e 00 00 	mov    QWORD PTR [rip+0x1e39],rax        # 0x2b10
     cd7:	48 83 c4 20          	add    rsp,0x20
     cdb:	5f                   	pop    rdi
     cdc:	c3                   	ret
     cdd:	cc                   	int3
     cde:	cc                   	int3
     cdf:	cc                   	int3
     ce0:	48 8b c1             	mov    rax,rcx
     ce3:	48 3b ca             	cmp    rcx,rdx
     ce6:	0f 84 a6 01 00 00    	je     0xe92
     cec:	48 0b c2             	or     rax,rdx
     cef:	a8 07                	test   al,0x7
     cf1:	0f 85 ac 00 00 00    	jne    0xda3
     cf7:	49 83 f8 08          	cmp    r8,0x8
     cfb:	0f 82 a2 00 00 00    	jb     0xda3
     d01:	48 3b d1             	cmp    rdx,rcx
     d04:	76 46                	jbe    0xd4c
     d06:	4d 8b d8             	mov    r11,r8
     d09:	4c 8b c9             	mov    r9,rcx
     d0c:	49 c1 eb 03          	shr    r11,0x3
     d10:	4d 6b d3 f8          	imul   r10,r11,0xfffffffffffffff8
     d14:	4d 03 d0             	add    r10,r8
     d17:	48 8b 02             	mov    rax,QWORD PTR [rdx]
     d1a:	48 83 c2 08          	add    rdx,0x8
     d1e:	49 89 01             	mov    QWORD PTR [r9],rax
     d21:	49 83 c1 08          	add    r9,0x8
     d25:	49 83 eb 01          	sub    r11,0x1
     d29:	75 ec                	jne    0xd17
     d2b:	4d 85 d2             	test   r10,r10
     d2e:	0f 84 5b 01 00 00    	je     0xe8f
     d34:	49 2b d1             	sub    rdx,r9
     d37:	42 8a 04 0a          	mov    al,BYTE PTR [rdx+r9*1]
     d3b:	41 88 01             	mov    BYTE PTR [r9],al
     d3e:	49 ff c1             	inc    r9
     d41:	49 83 ea 01          	sub    r10,0x1
     d45:	75 f0                	jne    0xd37
     d47:	e9 43 01 00 00       	jmp    0xe8f
     d4c:	0f 83 3d 01 00 00    	jae    0xe8f
     d52:	4e 8d 14 02          	lea    r10,[rdx+r8*1]
     d56:	49 8b d0             	mov    rdx,r8
     d59:	4e 8d 0c 01          	lea    r9,[rcx+r8*1]
     d5d:	83 e2 07             	and    edx,0x7
     d60:	74 15                	je     0xd77
     d62:	4c 2b c2             	sub    r8,rdx
     d65:	49 ff ca             	dec    r10
     d68:	49 ff c9             	dec    r9
     d6b:	41 8a 02             	mov    al,BYTE PTR [r10]
     d6e:	41 88 01             	mov    BYTE PTR [r9],al
     d71:	48 83 ea 01          	sub    rdx,0x1
     d75:	75 ee                	jne    0xd65
     d77:	4d 85 c0             	test   r8,r8
     d7a:	0f 84 0f 01 00 00    	je     0xe8f
     d80:	49 ff c8             	dec    r8
     d83:	49 c1 e8 03          	shr    r8,0x3
     d87:	49 ff c0             	inc    r8
     d8a:	4d 8d 52 f8          	lea    r10,[r10-0x8]
     d8e:	49 8b 02             	mov    rax,QWORD PTR [r10]
     d91:	4d 8d 49 f8          	lea    r9,[r9-0x8]
     d95:	49 89 01             	mov    QWORD PTR [r9],rax
     d98:	49 83 e8 01          	sub    r8,0x1
     d9c:	75 ec                	jne    0xd8a
     d9e:	e9 ec 00 00 00       	jmp    0xe8f
     da3:	a8 03                	test   al,0x3
     da5:	0f 85 a4 00 00 00    	jne    0xe4f
     dab:	49 83 f8 04          	cmp    r8,0x4
     daf:	0f 82 9a 00 00 00    	jb     0xe4f
     db5:	48 3b d1             	cmp    rdx,rcx
     db8:	76 45                	jbe    0xdff
     dba:	4d 8b d8             	mov    r11,r8
     dbd:	4c 8b c9             	mov    r9,rcx
     dc0:	49 c1 eb 02          	shr    r11,0x2
     dc4:	4d 6b d3 fc          	imul   r10,r11,0xfffffffffffffffc
     dc8:	4d 03 d0             	add    r10,r8
     dcb:	8b 02                	mov    eax,DWORD PTR [rdx]
     dcd:	48 83 c2 04          	add    rdx,0x4
     dd1:	41 89 01             	mov    DWORD PTR [r9],eax
     dd4:	49 83 c1 04          	add    r9,0x4
     dd8:	49 83 eb 01          	sub    r11,0x1
     ddc:	75 ed                	jne    0xdcb
     dde:	4d 85 d2             	test   r10,r10
     de1:	0f 84 a8 00 00 00    	je     0xe8f
     de7:	49 2b d1             	sub    rdx,r9
     dea:	42 8a 04 0a          	mov    al,BYTE PTR [rdx+r9*1]
     dee:	41 88 01             	mov    BYTE PTR [r9],al
     df1:	49 ff c1             	inc    r9
     df4:	49 83 ea 01          	sub    r10,0x1
     df8:	75 f0                	jne    0xdea
     dfa:	e9 90 00 00 00       	jmp    0xe8f
     dff:	0f 83 8a 00 00 00    	jae    0xe8f
     e05:	4e 8d 14 02          	lea    r10,[rdx+r8*1]
     e09:	49 8b d0             	mov    rdx,r8
     e0c:	4e 8d 0c 01          	lea    r9,[rcx+r8*1]
     e10:	83 e2 03             	and    edx,0x3
     e13:	74 15                	je     0xe2a
     e15:	4c 2b c2             	sub    r8,rdx
     e18:	49 ff ca             	dec    r10
     e1b:	49 ff c9             	dec    r9
     e1e:	41 8a 02             	mov    al,BYTE PTR [r10]
     e21:	41 88 01             	mov    BYTE PTR [r9],al
     e24:	48 83 ea 01          	sub    rdx,0x1
     e28:	75 ee                	jne    0xe18
     e2a:	4d 85 c0             	test   r8,r8
     e2d:	74 60                	je     0xe8f
     e2f:	49 ff c8             	dec    r8
     e32:	49 c1 e8 02          	shr    r8,0x2
     e36:	49 ff c0             	inc    r8
     e39:	4d 8d 52 fc          	lea    r10,[r10-0x4]
     e3d:	41 8b 02             	mov    eax,DWORD PTR [r10]
     e40:	4d 8d 49 fc          	lea    r9,[r9-0x4]
     e44:	41 89 01             	mov    DWORD PTR [r9],eax
     e47:	49 83 e8 01          	sub    r8,0x1
     e4b:	75 ec                	jne    0xe39
     e4d:	eb 40                	jmp    0xe8f
     e4f:	48 3b d1             	cmp    rdx,rcx
     e52:	76 18                	jbe    0xe6c
     e54:	4c 8b c9             	mov    r9,rcx
     e57:	48 2b d1             	sub    rdx,rcx
     e5a:	42 8a 04 0a          	mov    al,BYTE PTR [rdx+r9*1]
     e5e:	41 88 01             	mov    BYTE PTR [r9],al
     e61:	49 ff c1             	inc    r9
     e64:	49 83 e8 01          	sub    r8,0x1
     e68:	75 f0                	jne    0xe5a
     e6a:	eb 23                	jmp    0xe8f
     e6c:	73 21                	jae    0xe8f
     e6e:	4d 8d 48 ff          	lea    r9,[r8-0x1]
     e72:	4c 03 c9             	add    r9,rcx
     e75:	4d 8b c1             	mov    r8,r9
     e78:	4c 2b c1             	sub    r8,rcx
     e7b:	49 ff c0             	inc    r8
     e7e:	42 8a 44 02 ff       	mov    al,BYTE PTR [rdx+r8*1-0x1]
     e83:	41 88 01             	mov    BYTE PTR [r9],al
     e86:	49 ff c9             	dec    r9
     e89:	49 83 e8 01          	sub    r8,0x1
     e8d:	75 ef                	jne    0xe7e
     e8f:	48 8b c1             	mov    rax,rcx
     e92:	c3                   	ret
     e93:	cc                   	int3
     e94:	45 33 d2             	xor    r10d,r10d
     e97:	f6 c1 07             	test   cl,0x7
     e9a:	75 26                	jne    0xec2
     e9c:	48 83 fa 08          	cmp    rdx,0x8
     ea0:	72 20                	jb     0xec2
     ea2:	4c 8b ca             	mov    r9,rdx
     ea5:	4c 8b c1             	mov    r8,rcx
     ea8:	49 c1 e9 03          	shr    r9,0x3
     eac:	49 6b c1 f8          	imul   rax,r9,0xfffffffffffffff8
     eb0:	48 03 d0             	add    rdx,rax
     eb3:	4d 89 10             	mov    QWORD PTR [r8],r10
     eb6:	49 83 c0 08          	add    r8,0x8
     eba:	49 83 e9 01          	sub    r9,0x1
     ebe:	75 f3                	jne    0xeb3
     ec0:	eb 2e                	jmp    0xef0
     ec2:	f6 c1 03             	test   cl,0x3
     ec5:	75 26                	jne    0xeed
     ec7:	48 83 fa 04          	cmp    rdx,0x4
     ecb:	72 20                	jb     0xeed
     ecd:	4c 8b ca             	mov    r9,rdx
     ed0:	4c 8b c1             	mov    r8,rcx
     ed3:	49 c1 e9 02          	shr    r9,0x2
     ed7:	49 6b c1 fc          	imul   rax,r9,0xfffffffffffffffc
     edb:	48 03 d0             	add    rdx,rax
     ede:	45 89 10             	mov    DWORD PTR [r8],r10d
     ee1:	49 83 c0 04          	add    r8,0x4
     ee5:	49 83 e9 01          	sub    r9,0x1
     ee9:	75 f3                	jne    0xede
     eeb:	eb 03                	jmp    0xef0
     eed:	4c 8b c1             	mov    r8,rcx
     ef0:	48 85 d2             	test   rdx,rdx
     ef3:	74 0c                	je     0xf01
     ef5:	45 88 10             	mov    BYTE PTR [r8],r10b
     ef8:	49 ff c0             	inc    r8
     efb:	48 83 ea 01          	sub    rdx,0x1
     eff:	75 f4                	jne    0xef5
     f01:	48 8b c1             	mov    rax,rcx
     f04:	c3                   	ret
     f05:	cc                   	int3
     f06:	cc                   	int3
     f07:	cc                   	int3
     f08:	33 d2                	xor    edx,edx
     f0a:	48 85 c9             	test   rcx,rcx
     f0d:	74 1f                	je     0xf2e
     f0f:	8b c2                	mov    eax,edx
     f11:	66 39 11             	cmp    WORD PTR [rcx],dx
     f14:	74 1a                	je     0xf30
     f16:	48 3d 40 42 0f 00    	cmp    rax,0xf4240
     f1c:	73 0a                	jae    0xf28
     f1e:	48 ff c0             	inc    rax
     f21:	66 39 14 41          	cmp    WORD PTR [rcx+rax*2],dx
     f25:	75 ef                	jne    0xf16
     f27:	c3                   	ret
     f28:	b8 41 42 0f 00       	mov    eax,0xf4241
     f2d:	c3                   	ret
     f2e:	33 c0                	xor    eax,eax
     f30:	c3                   	ret
     f31:	cc                   	int3
     f32:	cc                   	int3
     f33:	cc                   	int3
     f34:	48 83 ec 28          	sub    rsp,0x28
     f38:	48 8b 05 a9 1b 00 00 	mov    rax,QWORD PTR [rip+0x1ba9]        # 0x2ae8
     f3f:	4c 8d 44 24 40       	lea    r8,[rsp+0x40]
     f44:	b9 04 00 00 00       	mov    ecx,0x4
     f49:	ff 50 40             	call   QWORD PTR [rax+0x40]
     f4c:	48 8b 4c 24 40       	mov    rcx,QWORD PTR [rsp+0x40]
     f51:	33 d2                	xor    edx,edx
     f53:	48 85 c0             	test   rax,rax
     f56:	48 0f 48 ca          	cmovs  rcx,rdx
     f5a:	48 8b c1             	mov    rax,rcx
     f5d:	48 83 c4 28          	add    rsp,0x28
     f61:	c3                   	ret
     f62:	cc                   	int3
     f63:	cc                   	int3
     f64:	48 89 5c 24 08       	mov    QWORD PTR [rsp+0x8],rbx
     f69:	48 89 6c 24 10       	mov    QWORD PTR [rsp+0x10],rbp
     f6e:	48 89 74 24 18       	mov    QWORD PTR [rsp+0x18],rsi
     f73:	57                   	push   rdi
     f74:	48 83 ec 30          	sub    rsp,0x30
     f78:	48 8b ea             	mov    rbp,rdx
     f7b:	49 8b f8             	mov    rdi,r8
     f7e:	ba 82 02 00 00       	mov    edx,0x282
     f83:	48 8b d9             	mov    rbx,rcx
     f86:	e8 a9 ff ff ff       	call   0xf34
     f8b:	ba 41 01 00 00       	mov    edx,0x141
     f90:	48 89 7c 24 20       	mov    QWORD PTR [rsp+0x20],rdi
     f95:	4c 8b cb             	mov    r9,rbx
     f98:	48 8b c8             	mov    rcx,rax
     f9b:	48 8b f0             	mov    rsi,rax
     f9e:	44 8d 42 ff          	lea    r8d,[rdx-0x1]
     fa2:	e8 a9 00 00 00       	call   0x1050
     fa7:	33 ff                	xor    edi,edi
     fa9:	48 8b d8             	mov    rbx,rax
     fac:	48 85 ed             	test   rbp,rbp
     faf:	74 15                	je     0xfc6
     fb1:	48 85 c0             	test   rax,rax
     fb4:	74 10                	je     0xfc6
     fb6:	48 8b d6             	mov    rdx,rsi
     fb9:	48 8b cd             	mov    rcx,rbp
     fbc:	ff 55 08             	call   QWORD PTR [rbp+0x8]
     fbf:	48 85 c0             	test   rax,rax
     fc2:	48 0f 48 df          	cmovs  rbx,rdi
     fc6:	48 8b 05 1b 1b 00 00 	mov    rax,QWORD PTR [rip+0x1b1b]        # 0x2ae8
     fcd:	48 8b ce             	mov    rcx,rsi
     fd0:	ff 50 48             	call   QWORD PTR [rax+0x48]
     fd3:	48 8b 6c 24 48       	mov    rbp,QWORD PTR [rsp+0x48]
     fd8:	48 8b c3             	mov    rax,rbx
     fdb:	48 8b 5c 24 40       	mov    rbx,QWORD PTR [rsp+0x40]
     fe0:	48 8b 74 24 50       	mov    rsi,QWORD PTR [rsp+0x50]
     fe5:	48 83 c4 30          	add    rsp,0x30
     fe9:	5f                   	pop    rdi
     fea:	c3                   	ret
     feb:	cc                   	int3
     fec:	48 8b c4             	mov    rax,rsp
     fef:	48 89 48 08          	mov    QWORD PTR [rax+0x8],rcx
     ff3:	48 89 50 10          	mov    QWORD PTR [rax+0x10],rdx
     ff7:	4c 89 40 18          	mov    QWORD PTR [rax+0x18],r8
     ffb:	4c 89 48 20          	mov    QWORD PTR [rax+0x20],r9
     fff:	48 83 ec 28          	sub    rsp,0x28
    1003:	48 8b 15 d6 1a 00 00 	mov    rdx,QWORD PTR [rip+0x1ad6]        # 0x2ae0
    100a:	4c 8d 40 10          	lea    r8,[rax+0x10]
    100e:	48 8b 52 40          	mov    rdx,QWORD PTR [rdx+0x40]
    1012:	e8 4d ff ff ff       	call   0xf64
    1017:	48 83 c4 28          	add    rsp,0x28
    101b:	c3                   	ret
    101c:	45 33 d2             	xor    r10d,r10d
    101f:	4d 85 c0             	test   r8,r8
    1022:	7e 27                	jle    0x104b
    1024:	48 3b ca             	cmp    rcx,rdx
    1027:	73 22                	jae    0x104b
    1029:	48 83 7c 24 28 01    	cmp    QWORD PTR [rsp+0x28],0x1
    102f:	44 88 09             	mov    BYTE PTR [rcx],r9b
    1032:	74 0a                	je     0x103e
    1034:	49 8b c1             	mov    rax,r9
    1037:	48 c1 e8 08          	shr    rax,0x8
    103b:	88 41 01             	mov    BYTE PTR [rcx+0x1],al
    103e:	48 03 4c 24 28       	add    rcx,QWORD PTR [rsp+0x28]
    1043:	49 ff c2             	inc    r10
    1046:	4d 3b d0             	cmp    r10,r8
    1049:	7c d9                	jl     0x1024
    104b:	48 8b c1             	mov    rax,rcx
    104e:	c3                   	ret
    104f:	cc                   	int3
    1050:	48 89 5c 24 08       	mov    QWORD PTR [rsp+0x8],rbx
    1055:	4c 89 4c 24 20       	mov    QWORD PTR [rsp+0x20],r9
    105a:	55                   	push   rbp
    105b:	56                   	push   rsi
    105c:	57                   	push   rdi
    105d:	41 54                	push   r12
    105f:	41 55                	push   r13
    1061:	41 56                	push   r14
    1063:	41 57                	push   r15
    1065:	48 8d 6c 24 e0       	lea    rbp,[rsp-0x20]
    106a:	48 81 ec 20 01 00 00 	sub    rsp,0x120
    1071:	45 33 db             	xor    r11d,r11d
    1074:	4d 8b e9             	mov    r13,r9
    1077:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    107b:	4d 8b f0             	mov    r14,r8
    107e:	4c 8b d2             	mov    r10,rdx
    1081:	4c 8b e1             	mov    r12,rcx
    1084:	48 85 d2             	test   rdx,rdx
    1087:	74 15                	je     0x109e
    1089:	41 81 e0 00 20 00 00 	and    r8d,0x2000
    1090:	75 15                	jne    0x10a7
    1092:	48 85 c9             	test   rcx,rcx
    1095:	75 10                	jne    0x10a7
    1097:	33 c0                	xor    eax,eax
    1099:	e9 f9 0c 00 00       	jmp    0x1d97
    109e:	41 81 e0 00 20 00 00 	and    r8d,0x2000
    10a5:	74 05                	je     0x10ac
    10a7:	4d 85 ed             	test   r13,r13
    10aa:	74 eb                	je     0x1097
    10ac:	be 01 00 00 00       	mov    esi,0x1
    10b1:	41 b9 40 42 0f 00    	mov    r9d,0xf4240
    10b7:	8d 5e 01             	lea    ebx,[rsi+0x1]
    10ba:	41 f6 c6 40          	test   r14b,0x40
    10be:	74 09                	je     0x10c9
    10c0:	4d 3b d1             	cmp    r10,r9
    10c3:	77 d2                	ja     0x1097
    10c5:	8b fb                	mov    edi,ebx
    10c7:	eb 07                	jmp    0x10d0
    10c9:	4d 3b d1             	cmp    r10,r9
    10cc:	77 c9                	ja     0x1097
    10ce:	8b fe                	mov    edi,esi
    10d0:	89 7d 98             	mov    DWORD PTR [rbp-0x68],edi
    10d3:	49 0f ba e6 08       	bt     r14,0x8
    10d8:	73 17                	jae    0x10f1
    10da:	49 8b cd             	mov    rcx,r13
    10dd:	e8 26 fe ff ff       	call   0xf08
    10e2:	49 3b c1             	cmp    rax,r9
    10e5:	77 b0                	ja     0x1097
    10e7:	4c 8b fb             	mov    r15,rbx
    10ea:	ba ff ff 00 00       	mov    edx,0xffff
    10ef:	eb 28                	jmp    0x1119
    10f1:	33 c0                	xor    eax,eax
    10f3:	4d 85 ed             	test   r13,r13
    10f6:	74 14                	je     0x110c
    10f8:	41 38 45 00          	cmp    BYTE PTR [r13+0x0],al
    10fc:	74 0e                	je     0x110c
    10fe:	49 3b c1             	cmp    rax,r9
    1101:	73 94                	jae    0x1097
    1103:	48 03 c6             	add    rax,rsi
    1106:	46 38 1c 28          	cmp    BYTE PTR [rax+r13*1],r11b
    110a:	75 f2                	jne    0x10fe
    110c:	49 3b c1             	cmp    rax,r9
    110f:	77 86                	ja     0x1097
    1111:	4c 8b fe             	mov    r15,rsi
    1114:	ba ff 00 00 00       	mov    edx,0xff
    1119:	48 89 55 c8          	mov    QWORD PTR [rbp-0x38],rdx
    111d:	4c 89 7d e0          	mov    QWORD PTR [rbp-0x20],r15
    1121:	4d 85 c0             	test   r8,r8
    1124:	74 0e                	je     0x1134
    1126:	49 8b c2             	mov    rax,r10
    1129:	48 f7 d8             	neg    rax
    112c:	48 1b c9             	sbb    rcx,rcx
    112f:	4c 23 e1             	and    r12,rcx
    1132:	eb 09                	jmp    0x113d
    1134:	4d 85 d2             	test   r10,r10
    1137:	0f 84 5a ff ff ff    	je     0x1097
    113d:	33 db                	xor    ebx,ebx
    113f:	45 33 c9             	xor    r9d,r9d
    1142:	48 21 5d e8          	and    QWORD PTR [rbp-0x18],rbx
    1146:	48 89 5d 88          	mov    QWORD PTR [rbp-0x78],rbx
    114a:	4c 89 4d 90          	mov    QWORD PTR [rbp-0x70],r9
    114e:	4d 85 e4             	test   r12,r12
    1151:	74 15                	je     0x1168
    1153:	4d 8d 4a ff          	lea    r9,[r10-0x1]
    1157:	8b c7                	mov    eax,edi
    1159:	4c 0f af c8          	imul   r9,rax
    115d:	4c 89 65 e8          	mov    QWORD PTR [rbp-0x18],r12
    1161:	4d 03 cc             	add    r9,r12
    1164:	4c 89 4d 90          	mov    QWORD PTR [rbp-0x70],r9
    1168:	4c 3b fe             	cmp    r15,rsi
    116b:	75 04                	jne    0x1171
    116d:	33 c0                	xor    eax,eax
    116f:	eb 08                	jmp    0x1179
    1171:	41 0f be 45 01       	movsx  eax,BYTE PTR [r13+0x1]
    1176:	c1 e0 08             	shl    eax,0x8
    1179:	41 0f b6 4d 00       	movzx  ecx,BYTE PTR [r13+0x0]
    117e:	48 98                	cdqe
    1180:	48 0b c8             	or     rcx,rax
    1183:	48 23 ca             	and    rcx,rdx
    1186:	e9 bf 0b 00 00       	jmp    0x1d4a
    118b:	49 8b d5             	mov    rdx,r13
    118e:	4d 8b c5             	mov    r8,r13
    1191:	4d 85 e4             	test   r12,r12
    1194:	74 09                	je     0x119f
    1196:	4d 3b e1             	cmp    r12,r9
    1199:	0f 83 b5 0b 00 00    	jae    0x1d54
    119f:	48 83 65 c0 00       	and    QWORD PTR [rbp-0x40],0x0
    11a4:	45 33 d2             	xor    r10d,r10d
    11a7:	4c 21 55 d0          	and    QWORD PTR [rbp-0x30],r10
    11ab:	45 32 c9             	xor    r9b,r9b
    11ae:	41 81 e6 40 21 00 00 	and    r14d,0x2140
    11b5:	48 89 75 a8          	mov    QWORD PTR [rbp-0x58],rsi
    11b9:	40 32 ff             	xor    dil,dil
    11bc:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    11c0:	44 89 4d 80          	mov    DWORD PTR [rbp-0x80],r9d
    11c4:	44 88 4d 68          	mov    BYTE PTR [rbp+0x68],r9b
    11c8:	40 88 bd 88 00 00 00 	mov    BYTE PTR [rbp+0x88],dil
    11cf:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
    11d3:	48 83 f9 0a          	cmp    rcx,0xa
    11d7:	0f 84 8a 07 00 00    	je     0x1967
    11dd:	48 83 f9 0d          	cmp    rcx,0xd
    11e1:	0f 84 43 07 00 00    	je     0x192a
    11e7:	48 83 f9 25          	cmp    rcx,0x25
    11eb:	74 12                	je     0x11ff
    11ed:	48 8d 5d b8          	lea    rbx,[rbp-0x48]
    11f1:	49 0f ba ee 0a       	bts    r14,0xa
    11f6:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    11fa:	e9 a3 07 00 00       	jmp    0x19a2
    11ff:	4c 8b 8d 80 00 00 00 	mov    r9,QWORD PTR [rbp+0x80]
    1206:	41 b8 00 08 00 00    	mov    r8d,0x800
    120c:	48 8b 5d c8          	mov    rbx,QWORD PTR [rbp-0x38]
    1210:	49 8b d5             	mov    rdx,r13
    1213:	4d 03 ef             	add    r13,r15
    1216:	4c 89 6d 78          	mov    QWORD PTR [rbp+0x78],r13
    121a:	49 83 ff 01          	cmp    r15,0x1
    121e:	75 04                	jne    0x1224
    1220:	33 c0                	xor    eax,eax
    1222:	eb 08                	jmp    0x122c
    1224:	41 0f be 45 01       	movsx  eax,BYTE PTR [r13+0x1]
    1229:	c1 e0 08             	shl    eax,0x8
    122c:	41 0f b6 4d 00       	movzx  ecx,BYTE PTR [r13+0x0]
    1231:	48 98                	cdqe
    1233:	48 0b c8             	or     rcx,rax
    1236:	48 23 cb             	and    rcx,rbx
    1239:	48 89 4d b8          	mov    QWORD PTR [rbp-0x48],rcx
    123d:	48 83 f9 2d          	cmp    rcx,0x2d
    1241:	0f 87 b6 00 00 00    	ja     0x12fd
    1247:	0f 84 a7 00 00 00    	je     0x12f4
    124d:	48 8b c1             	mov    rax,rcx
    1250:	48 85 c9             	test   rcx,rcx
    1253:	0f 84 63 01 00 00    	je     0x13bc
    1259:	48 83 e8 20          	sub    rax,0x20
    125d:	0f 84 88 00 00 00    	je     0x12eb
    1263:	48 83 e8 0a          	sub    rax,0xa
    1267:	74 22                	je     0x128b
    1269:	48 83 e8 01          	sub    rax,0x1
    126d:	74 13                	je     0x1282
    126f:	48 83 f8 01          	cmp    rax,0x1
    1273:	0f 85 50 01 00 00    	jne    0x13c9
    1279:	49 83 ce 08          	or     r14,0x8
    127d:	e9 31 01 00 00       	jmp    0x13b3
    1282:	49 83 ce 02          	or     r14,0x2
    1286:	e9 28 01 00 00       	jmp    0x13b3
    128b:	4d 85 f0             	test   r8,r14
    128e:	75 32                	jne    0x12c2
    1290:	49 0f ba ee 09       	bts    r14,0x9
    1295:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    1299:	4d 85 db             	test   r11,r11
    129c:	75 10                	jne    0x12ae
    129e:	49 8b 01             	mov    rax,QWORD PTR [r9]
    12a1:	49 83 c1 08          	add    r9,0x8
    12a5:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    12ac:	eb 0b                	jmp    0x12b9
    12ae:	49 8b 03             	mov    rax,QWORD PTR [r11]
    12b1:	49 83 c3 08          	add    r11,0x8
    12b5:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    12b9:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
    12bd:	e9 4e ff ff ff       	jmp    0x1210
    12c2:	4d 85 db             	test   r11,r11
    12c5:	75 10                	jne    0x12d7
    12c7:	49 8b 31             	mov    rsi,QWORD PTR [r9]
    12ca:	49 83 c1 08          	add    r9,0x8
    12ce:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    12d5:	eb 0b                	jmp    0x12e2
    12d7:	49 8b 33             	mov    rsi,QWORD PTR [r11]
    12da:	49 83 c3 08          	add    r11,0x8
    12de:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    12e2:	48 89 75 a8          	mov    QWORD PTR [rbp-0x58],rsi
    12e6:	e9 25 ff ff ff       	jmp    0x1210
    12eb:	49 83 ce 04          	or     r14,0x4
    12ef:	e9 bf 00 00 00       	jmp    0x13b3
    12f4:	49 83 ce 01          	or     r14,0x1
    12f8:	e9 b6 00 00 00       	jmp    0x13b3
    12fd:	48 83 f9 2e          	cmp    rcx,0x2e
    1301:	0f 84 a9 00 00 00    	je     0x13b0
    1307:	48 83 f9 30          	cmp    rcx,0x30
    130b:	74 25                	je     0x1332
    130d:	0f 86 b6 00 00 00    	jbe    0x13c9
    1313:	48 83 f9 39          	cmp    rcx,0x39
    1317:	76 26                	jbe    0x133f
    1319:	48 8d 41 b4          	lea    rax,[rcx-0x4c]
    131d:	48 a9 df ff ff ff    	test   rax,0xffffffffffffffdf
    1323:	0f 85 a0 00 00 00    	jne    0x13c9
    1329:	49 83 ce 10          	or     r14,0x10
    132d:	e9 81 00 00 00       	jmp    0x13b3
    1332:	4d 85 f0             	test   r8,r14
    1335:	75 08                	jne    0x133f
    1337:	49 83 ce 20          	or     r14,0x20
    133b:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    133f:	45 33 d2             	xor    r10d,r10d
    1342:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
    1346:	48 83 f9 30          	cmp    rcx,0x30
    134a:	72 3e                	jb     0x138a
    134c:	48 83 f9 39          	cmp    rcx,0x39
    1350:	77 34                	ja     0x1386
    1352:	4f 8d 14 92          	lea    r10,[r10+r10*4]
    1356:	4d 03 ef             	add    r13,r15
    1359:	4d 8d 52 e8          	lea    r10,[r10-0x18]
    135d:	4e 8d 14 51          	lea    r10,[rcx+r10*2]
    1361:	49 83 ff 01          	cmp    r15,0x1
    1365:	75 04                	jne    0x136b
    1367:	33 c0                	xor    eax,eax
    1369:	eb 08                	jmp    0x1373
    136b:	41 0f be 45 01       	movsx  eax,BYTE PTR [r13+0x1]
    1370:	c1 e0 08             	shl    eax,0x8
    1373:	41 0f b6 4d 00       	movzx  ecx,BYTE PTR [r13+0x0]
    1378:	48 98                	cdqe
    137a:	48 0b c8             	or     rcx,rax
    137d:	48 23 cb             	and    rcx,rbx
    1380:	48 83 f9 30          	cmp    rcx,0x30
    1384:	73 c6                	jae    0x134c
    1386:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
    138a:	4d 2b ef             	sub    r13,r15
    138d:	4d 85 f0             	test   r8,r14
    1390:	75 12                	jne    0x13a4
    1392:	49 0f ba ee 09       	bts    r14,0x9
    1397:	4c 89 55 c0          	mov    QWORD PTR [rbp-0x40],r10
    139b:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    139f:	e9 6c fe ff ff       	jmp    0x1210
    13a4:	49 8b f2             	mov    rsi,r10
    13a7:	4c 89 55 a8          	mov    QWORD PTR [rbp-0x58],r10
    13ab:	e9 60 fe ff ff       	jmp    0x1210
    13b0:	4d 0b f0             	or     r14,r8
    13b3:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    13b7:	e9 54 fe ff ff       	jmp    0x1210
    13bc:	33 f6                	xor    esi,esi
    13be:	48 89 55 78          	mov    QWORD PTR [rbp+0x78],rdx
    13c2:	48 89 75 a8          	mov    QWORD PTR [rbp-0x58],rsi
    13c6:	4c 8b ea             	mov    r13,rdx
    13c9:	49 8b d5             	mov    rdx,r13
    13cc:	4d 8b c5             	mov    r8,r13
    13cf:	48 83 f9 67          	cmp    rcx,0x67
    13d3:	0f 87 cb 01 00 00    	ja     0x15a4
    13d9:	0f 84 00 01 00 00    	je     0x14df
    13df:	48 83 e9 0a          	sub    rcx,0xa
    13e3:	0f 84 ad 00 00 00    	je     0x1496
    13e9:	48 83 e9 03          	sub    rcx,0x3
    13ed:	74 62                	je     0x1451
    13ef:	48 83 e9 46          	sub    rcx,0x46
    13f3:	0f 84 6c 02 00 00    	je     0x1665
    13f9:	48 83 e9 05          	sub    rcx,0x5
    13fd:	0f 84 55 03 00 00    	je     0x1758
    1403:	48 83 e9 09          	sub    rcx,0x9
    1407:	0f 84 61 02 00 00    	je     0x166e
    140d:	48 83 e9 02          	sub    rcx,0x2
    1411:	74 0f                	je     0x1422
    1413:	48 83 f9 01          	cmp    rcx,0x1
    1417:	0f 84 52 03 00 00    	je     0x176f
    141d:	e9 cb fd ff ff       	jmp    0x11ed
    1422:	4d 85 db             	test   r11,r11
    1425:	75 11                	jne    0x1438
    1427:	41 0f b7 01          	movzx  eax,WORD PTR [r9]
    142b:	49 83 c1 08          	add    r9,0x8
    142f:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    1436:	eb 0c                	jmp    0x1444
    1438:	41 0f b7 03          	movzx  eax,WORD PTR [r11]
    143c:	49 83 c3 08          	add    r11,0x8
    1440:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    1444:	48 89 45 d8          	mov    QWORD PTR [rbp-0x28],rax
    1448:	48 8d 5d d8          	lea    rbx,[rbp-0x28]
    144c:	e9 a0 fd ff ff       	jmp    0x11f1
    1451:	4d 03 ef             	add    r13,r15
    1454:	4c 89 6d 78          	mov    QWORD PTR [rbp+0x78],r13
    1458:	49 83 ff 01          	cmp    r15,0x1
    145c:	75 04                	jne    0x1462
    145e:	33 c0                	xor    eax,eax
    1460:	eb 08                	jmp    0x146a
    1462:	41 0f be 45 01       	movsx  eax,BYTE PTR [r13+0x1]
    1467:	c1 e0 08             	shl    eax,0x8
    146a:	48 63 c8             	movsxd rcx,eax
    146d:	41 0f b6 45 00       	movzx  eax,BYTE PTR [r13+0x0]
    1472:	48 0b c8             	or     rcx,rax
    1475:	48 23 cb             	and    rcx,rbx
    1478:	44 8b 5d 80          	mov    r11d,DWORD PTR [rbp-0x80]
    147c:	48 89 4d b8          	mov    QWORD PTR [rbp-0x48],rcx
    1480:	48 83 f9 0a          	cmp    rcx,0xa
    1484:	0f 85 cd 04 00 00    	jne    0x1957
    148a:	48 8d 1d d3 14 00 00 	lea    rbx,[rip+0x14d3]        # 0x2964
    1491:	e9 10 05 00 00       	jmp    0x19a6
    1496:	4d 03 ef             	add    r13,r15
    1499:	48 8d 1d c4 14 00 00 	lea    rbx,[rip+0x14c4]        # 0x2964
    14a0:	4c 89 6d 78          	mov    QWORD PTR [rbp+0x78],r13
    14a4:	49 83 ff 01          	cmp    r15,0x1
    14a8:	75 04                	jne    0x14ae
    14aa:	33 c0                	xor    eax,eax
    14ac:	eb 08                	jmp    0x14b6
    14ae:	41 0f be 45 01       	movsx  eax,BYTE PTR [r13+0x1]
    14b3:	c1 e0 08             	shl    eax,0x8
    14b6:	48 63 c8             	movsxd rcx,eax
    14b9:	41 0f b6 45 00       	movzx  eax,BYTE PTR [r13+0x0]
    14be:	48 0b c8             	or     rcx,rax
    14c1:	48 23 4d c8          	and    rcx,QWORD PTR [rbp-0x38]
    14c5:	48 89 4d b8          	mov    QWORD PTR [rbp-0x48],rcx
    14c9:	48 83 f9 0d          	cmp    rcx,0xd
    14cd:	0f 84 cf 04 00 00    	je     0x19a2
    14d3:	4c 8b ea             	mov    r13,rdx
    14d6:	48 89 55 78          	mov    QWORD PTR [rbp+0x78],rdx
    14da:	e9 c3 04 00 00       	jmp    0x19a2
    14df:	4d 85 db             	test   r11,r11
    14e2:	75 10                	jne    0x14f4
    14e4:	4d 8b 39             	mov    r15,QWORD PTR [r9]
    14e7:	49 83 c1 08          	add    r9,0x8
    14eb:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    14f2:	eb 0b                	jmp    0x14ff
    14f4:	4d 8b 3b             	mov    r15,QWORD PTR [r11]
    14f7:	49 83 c3 08          	add    r11,0x8
    14fb:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    14ff:	4d 85 ff             	test   r15,r15
    1502:	75 0c                	jne    0x1510
    1504:	48 8d 1d dd 13 00 00 	lea    rbx,[rip+0x13dd]        # 0x28e8
    150b:	e9 92 04 00 00       	jmp    0x19a2
    1510:	41 0f b6 47 0f       	movzx  eax,BYTE PTR [r15+0xf]
    1515:	41 0f b6 4f 0e       	movzx  ecx,BYTE PTR [r15+0xe]
    151a:	41 0f b6 57 0d       	movzx  edx,BYTE PTR [r15+0xd]
    151f:	45 0f b6 47 0c       	movzx  r8d,BYTE PTR [r15+0xc]
    1524:	45 0f b6 4f 0b       	movzx  r9d,BYTE PTR [r15+0xb]
    1529:	45 0f b6 57 0a       	movzx  r10d,BYTE PTR [r15+0xa]
    152e:	45 0f b6 5f 09       	movzx  r11d,BYTE PTR [r15+0x9]
    1533:	41 0f b6 5f 08       	movzx  ebx,BYTE PTR [r15+0x8]
    1538:	41 0f b7 7f 06       	movzx  edi,WORD PTR [r15+0x6]
    153d:	41 0f b7 77 04       	movzx  esi,WORD PTR [r15+0x4]
    1542:	89 44 24 70          	mov    DWORD PTR [rsp+0x70],eax
    1546:	41 8b 07             	mov    eax,DWORD PTR [r15]
    1549:	89 4c 24 68          	mov    DWORD PTR [rsp+0x68],ecx
    154d:	48 8d 4d f0          	lea    rcx,[rbp-0x10]
    1551:	89 54 24 60          	mov    DWORD PTR [rsp+0x60],edx
    1555:	44 89 44 24 58       	mov    DWORD PTR [rsp+0x58],r8d
    155a:	45 33 c0             	xor    r8d,r8d
    155d:	44 89 4c 24 50       	mov    DWORD PTR [rsp+0x50],r9d
    1562:	4c 8d 0d 8f 13 00 00 	lea    r9,[rip+0x138f]        # 0x28f8
    1569:	44 89 54 24 48       	mov    DWORD PTR [rsp+0x48],r10d
    156e:	44 89 5c 24 40       	mov    DWORD PTR [rsp+0x40],r11d
    1573:	89 5c 24 38          	mov    DWORD PTR [rsp+0x38],ebx
    1577:	41 8d 50 26          	lea    edx,[r8+0x26]
    157b:	89 7c 24 30          	mov    DWORD PTR [rsp+0x30],edi
    157f:	89 74 24 28          	mov    DWORD PTR [rsp+0x28],esi
    1583:	89 44 24 20          	mov    DWORD PTR [rsp+0x20],eax
    1587:	e8 28 08 00 00       	call   0x1db4
    158c:	4c 8b 55 a0          	mov    r10,QWORD PTR [rbp-0x60]
    1590:	48 8d 5d f0          	lea    rbx,[rbp-0x10]
    1594:	40 8a bd 88 00 00 00 	mov    dil,BYTE PTR [rbp+0x88]
    159b:	48 8b 75 a8          	mov    rsi,QWORD PTR [rbp-0x58]
    159f:	e9 fe 03 00 00       	jmp    0x19a2
    15a4:	48 83 e9 70          	sub    rcx,0x70
    15a8:	0f 84 a2 01 00 00    	je     0x1750
    15ae:	48 83 e9 02          	sub    rcx,0x2
    15b2:	0f 84 01 01 00 00    	je     0x16b9
    15b8:	48 83 e9 01          	sub    rcx,0x1
    15bc:	0f 84 a3 00 00 00    	je     0x1665
    15c2:	48 83 e9 01          	sub    rcx,0x1
    15c6:	74 19                	je     0x15e1
    15c8:	48 83 e9 01          	sub    rcx,0x1
    15cc:	0f 84 8f 01 00 00    	je     0x1761
    15d2:	48 83 f9 03          	cmp    rcx,0x3
    15d6:	0f 84 80 01 00 00    	je     0x175c
    15dc:	e9 0c fc ff ff       	jmp    0x11ed
    15e1:	4d 85 db             	test   r11,r11
    15e4:	75 11                	jne    0x15f7
    15e6:	49 83 c1 08          	add    r9,0x8
    15ea:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    15f1:	4d 8b 49 f8          	mov    r9,QWORD PTR [r9-0x8]
    15f5:	eb 0b                	jmp    0x1602
    15f7:	4d 8b 0b             	mov    r9,QWORD PTR [r11]
    15fa:	49 83 c3 08          	add    r11,0x8
    15fe:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    1602:	4d 85 c9             	test   r9,r9
    1605:	75 0c                	jne    0x1613
    1607:	48 8d 1d 22 13 00 00 	lea    rbx,[rip+0x1322]        # 0x2930
    160e:	e9 8f 03 00 00       	jmp    0x19a2
    1613:	41 0f b6 49 04       	movzx  ecx,BYTE PTR [r9+0x4]
    1618:	41 0f b7 11          	movzx  edx,WORD PTR [r9]
    161c:	45 0f b6 41 03       	movzx  r8d,BYTE PTR [r9+0x3]
    1621:	41 0f b6 41 05       	movzx  eax,BYTE PTR [r9+0x5]
    1626:	45 0f b6 49 02       	movzx  r9d,BYTE PTR [r9+0x2]
    162b:	89 44 24 40          	mov    DWORD PTR [rsp+0x40],eax
    162f:	89 4c 24 38          	mov    DWORD PTR [rsp+0x38],ecx
    1633:	48 8d 4d f0          	lea    rcx,[rbp-0x10]
    1637:	89 54 24 30          	mov    DWORD PTR [rsp+0x30],edx
    163b:	44 89 44 24 28       	mov    DWORD PTR [rsp+0x28],r8d
    1640:	45 33 c0             	xor    r8d,r8d
    1643:	44 89 4c 24 20       	mov    DWORD PTR [rsp+0x20],r9d
    1648:	4c 8d 0d f1 12 00 00 	lea    r9,[rip+0x12f1]        # 0x2940
    164f:	41 8d 50 26          	lea    edx,[r8+0x26]
    1653:	e8 5c 07 00 00       	call   0x1db4
    1658:	48 8d 5d f0          	lea    rbx,[rbp-0x10]
    165c:	4c 8b 55 a0          	mov    r10,QWORD PTR [rbp-0x60]
    1660:	e9 3d 03 00 00       	jmp    0x19a2
    1665:	49 0f ba ee 0a       	bts    r14,0xa
    166a:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    166e:	4d 85 db             	test   r11,r11
    1671:	75 10                	jne    0x1683
    1673:	49 8b 19             	mov    rbx,QWORD PTR [r9]
    1676:	49 83 c1 08          	add    r9,0x8
    167a:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    1681:	eb 0b                	jmp    0x168e
    1683:	49 8b 1b             	mov    rbx,QWORD PTR [r11]
    1686:	49 83 c3 08          	add    r11,0x8
    168a:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    168e:	48 85 db             	test   rbx,rbx
    1691:	75 10                	jne    0x16a3
    1693:	49 0f ba f6 0a       	btr    r14,0xa
    1698:	48 8d 1d 39 12 00 00 	lea    rbx,[rip+0x1239]        # 0x28d8
    169f:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    16a3:	49 8b c6             	mov    rax,r14
    16a6:	25 00 08 00 00       	and    eax,0x800
    16ab:	48 f7 d8             	neg    rax
    16ae:	48 1b c0             	sbb    rax,rax
    16b1:	48 23 f0             	and    rsi,rax
    16b4:	e9 e9 02 00 00       	jmp    0x19a2
    16b9:	4d 85 db             	test   r11,r11
    16bc:	75 10                	jne    0x16ce
    16be:	49 8b 09             	mov    rcx,QWORD PTR [r9]
    16c1:	49 83 c1 08          	add    r9,0x8
    16c5:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    16cc:	eb 0b                	jmp    0x16d9
    16ce:	49 8b 0b             	mov    rcx,QWORD PTR [r11]
    16d1:	49 83 c3 08          	add    r11,0x8
    16d5:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    16d9:	48 8d 5d f0          	lea    rbx,[rbp-0x10]
    16dd:	48 85 c9             	test   rcx,rcx
    16e0:	79 2b                	jns    0x170d
    16e2:	48 b8 ff ff ff ff ff 	movabs rax,0x7fffffffffffffff
    16e9:	ff ff 7f 
    16ec:	48 8b d1             	mov    rdx,rcx
    16ef:	48 23 d0             	and    rdx,rax
    16f2:	48 8d 42 ff          	lea    rax,[rdx-0x1]
    16f6:	48 83 f8 20          	cmp    rax,0x20
    16fa:	77 33                	ja     0x172f
    16fc:	48 8d 05 fd e8 ff ff 	lea    rax,[rip+0xffffffffffffe8fd]        # 0x0
    1703:	48 8b 9c d0 98 29 00 	mov    rbx,QWORD PTR [rax+rdx*8+0x2998]
    170a:	00 
    170b:	eb 15                	jmp    0x1722
    170d:	48 83 f9 05          	cmp    rcx,0x5
    1711:	77 1c                	ja     0x172f
    1713:	48 8d 05 e6 e8 ff ff 	lea    rax,[rip+0xffffffffffffe8e6]        # 0x0
    171a:	48 8b 9c c8 70 29 00 	mov    rbx,QWORD PTR [rax+rcx*8+0x2970]
    1721:	00 
    1722:	48 8d 45 f0          	lea    rax,[rbp-0x10]
    1726:	48 3b d8             	cmp    rbx,rax
    1729:	0f 85 73 02 00 00    	jne    0x19a2
    172f:	45 33 c0             	xor    r8d,r8d
    1732:	48 89 4c 24 20       	mov    QWORD PTR [rsp+0x20],rcx
    1737:	4c 8d 0d 1e 12 00 00 	lea    r9,[rip+0x121e]        # 0x295c
    173e:	48 8d 4d f0          	lea    rcx,[rbp-0x10]
    1742:	41 8d 50 26          	lea    edx,[r8+0x26]
    1746:	e8 69 06 00 00       	call   0x1db4
    174b:	e9 0c ff ff ff       	jmp    0x165c
    1750:	49 83 e6 d9          	and    r14,0xffffffffffffffd9
    1754:	49 83 ce 10          	or     r14,0x10
    1758:	49 83 ce 20          	or     r14,0x20
    175c:	49 0f ba ee 07       	bts    r14,0x7
    1761:	45 84 f6             	test   r14b,r14b
    1764:	78 09                	js     0x176f
    1766:	49 83 e6 fd          	and    r14,0xfffffffffffffffd
    176a:	49 0f ba ee 0e       	bts    r14,0xe
    176f:	49 8b d6             	mov    rdx,r14
    1772:	83 e2 10             	and    edx,0x10
    1775:	75 1e                	jne    0x1795
    1777:	4d 85 db             	test   r11,r11
    177a:	75 10                	jne    0x178c
    177c:	49 63 09             	movsxd rcx,DWORD PTR [r9]
    177f:	49 83 c1 08          	add    r9,0x8
    1783:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    178a:	eb 29                	jmp    0x17b5
    178c:	49 63 0b             	movsxd rcx,DWORD PTR [r11]
    178f:	49 83 c3 08          	add    r11,0x8
    1793:	eb 1c                	jmp    0x17b1
    1795:	4d 85 db             	test   r11,r11
    1798:	75 10                	jne    0x17aa
    179a:	49 8b 09             	mov    rcx,QWORD PTR [r9]
    179d:	49 83 c1 08          	add    r9,0x8
    17a1:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    17a8:	eb 0b                	jmp    0x17b5
    17aa:	49 8b 0b             	mov    rcx,QWORD PTR [r11]
    17ad:	49 83 c3 08          	add    r11,0x8
    17b1:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    17b5:	41 8a c6             	mov    al,r14b
    17b8:	c0 e0 03             	shl    al,0x3
    17bb:	24 20                	and    al,0x20
    17bd:	44 0f b6 d8          	movzx  r11d,al
    17c1:	41 f6 c6 02          	test   r14b,0x2
    17c5:	b8 2b 00 00 00       	mov    eax,0x2b
    17ca:	44 0f 45 d8          	cmovne r11d,eax
    17ce:	49 8b c6             	mov    rax,r14
    17d1:	83 e0 08             	and    eax,0x8
    17d4:	44 89 5d 80          	mov    DWORD PTR [rbp-0x80],r11d
    17d8:	40 0f 95 c7          	setne  dil
    17dc:	40 88 7d 68          	mov    BYTE PTR [rbp+0x68],dil
    17e0:	45 84 f6             	test   r14b,r14b
    17e3:	78 41                	js     0x1826
    17e5:	41 b9 0a 00 00 00    	mov    r9d,0xa
    17eb:	48 85 c0             	test   rax,rax
    17ee:	74 08                	je     0x17f8
    17f0:	49 83 e6 df          	and    r14,0xffffffffffffffdf
    17f4:	41 8d 71 f7          	lea    esi,[r9-0x9]
    17f8:	48 85 c9             	test   rcx,rcx
    17fb:	79 17                	jns    0x1814
    17fd:	49 0f ba e6 0e       	bt     r14,0xe
    1802:	72 10                	jb     0x1814
    1804:	49 83 ce 02          	or     r14,0x2
    1808:	41 b3 2d             	mov    r11b,0x2d
    180b:	44 89 5d 80          	mov    DWORD PTR [rbp-0x80],r11d
    180f:	48 f7 d9             	neg    rcx
    1812:	eb 2b                	jmp    0x183f
    1814:	49 8b c6             	mov    rax,r14
    1817:	25 10 40 00 00       	and    eax,0x4010
    181c:	48 3d 00 40 00 00    	cmp    rax,0x4000
    1822:	75 1b                	jne    0x183f
    1824:	eb 17                	jmp    0x183d
    1826:	40 32 ff             	xor    dil,dil
    1829:	41 b9 10 00 00 00    	mov    r9d,0x10
    182f:	40 88 7d 68          	mov    BYTE PTR [rbp+0x68],dil
    1833:	48 85 d2             	test   rdx,rdx
    1836:	75 07                	jne    0x183f
    1838:	48 85 c9             	test   rcx,rcx
    183b:	79 02                	jns    0x183f
    183d:	8b c9                	mov    ecx,ecx
    183f:	4c 8b c1             	mov    r8,rcx
    1842:	c6 45 f0 00          	mov    BYTE PTR [rbp-0x10],0x0
    1846:	4c 8d 55 f0          	lea    r10,[rbp-0x10]
    184a:	45 8b c9             	mov    r9d,r9d
    184d:	4c 8d 1d ac e7 ff ff 	lea    r11,[rip+0xffffffffffffe7ac]        # 0x0
    1854:	33 d2                	xor    edx,edx
    1856:	49 8b c0             	mov    rax,r8
    1859:	49 f7 f1             	div    r9
    185c:	49 ff c2             	inc    r10
    185f:	4c 8b c0             	mov    r8,rax
    1862:	8b c2                	mov    eax,edx
    1864:	42 8a 84 18 b0 2a 00 	mov    al,BYTE PTR [rax+r11*1+0x2ab0]
    186b:	00 
    186c:	41 88 02             	mov    BYTE PTR [r10],al
    186f:	4d 85 c0             	test   r8,r8
    1872:	75 e0                	jne    0x1854
    1874:	44 8b 5d 80          	mov    r11d,DWORD PTR [rbp-0x80]
    1878:	48 8d 45 f0          	lea    rax,[rbp-0x10]
    187c:	4c 2b d0             	sub    r10,rax
    187f:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
    1883:	48 85 c9             	test   rcx,rcx
    1886:	75 10                	jne    0x1898
    1888:	48 8b c6             	mov    rax,rsi
    188b:	48 f7 d8             	neg    rax
    188e:	48 1b c9             	sbb    rcx,rcx
    1891:	4c 23 d1             	and    r10,rcx
    1894:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
    1898:	49 b8 ab aa aa aa aa 	movabs r8,0xaaaaaaaaaaaaaaab
    189f:	aa aa aa 
    18a2:	48 8d 5d f0          	lea    rbx,[rbp-0x10]
    18a6:	49 03 da             	add    rbx,r10
    18a9:	49 8b c0             	mov    rax,r8
    18ac:	49 f7 e2             	mul    r10
    18af:	49 8b ca             	mov    rcx,r10
    18b2:	48 d1 ea             	shr    rdx,1
    18b5:	48 8d 04 52          	lea    rax,[rdx+rdx*2]
    18b9:	ba 03 00 00 00       	mov    edx,0x3
    18be:	48 2b c8             	sub    rcx,rax
    18c1:	48 2b d1             	sub    rdx,rcx
    18c4:	48 85 c9             	test   rcx,rcx
    18c7:	48 0f 44 d1          	cmove  rdx,rcx
    18cb:	48 89 55 d0          	mov    QWORD PTR [rbp-0x30],rdx
    18cf:	40 84 ff             	test   dil,dil
    18d2:	74 1d                	je     0x18f1
    18d4:	4d 85 d2             	test   r10,r10
    18d7:	74 18                	je     0x18f1
    18d9:	49 8d 4a ff          	lea    rcx,[r10-0x1]
    18dd:	49 8b c0             	mov    rax,r8
    18e0:	48 f7 e1             	mul    rcx
    18e3:	48 d1 ea             	shr    rdx,1
    18e6:	4c 03 d2             	add    r10,rdx
    18e9:	48 8b 55 d0          	mov    rdx,QWORD PTR [rbp-0x30]
    18ed:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
    18f1:	45 84 db             	test   r11b,r11b
    18f4:	74 0a                	je     0x1900
    18f6:	49 ff c2             	inc    r10
    18f9:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
    18fd:	48 ff c6             	inc    rsi
    1900:	49 0f ba ee 0c       	bts    r14,0xc
    1905:	40 b7 01             	mov    dil,0x1
    1908:	49 8b c6             	mov    rax,r14
    190b:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    190f:	25 21 0a 00 00       	and    eax,0xa21
    1914:	48 3d 20 02 00 00    	cmp    rax,0x220
    191a:	0f 85 86 00 00 00    	jne    0x19a6
    1920:	48 8b 75 c0          	mov    rsi,QWORD PTR [rbp-0x40]
    1924:	48 89 55 d0          	mov    QWORD PTR [rbp-0x30],rdx
    1928:	eb 7c                	jmp    0x19a6
    192a:	4d 03 ef             	add    r13,r15
    192d:	4c 89 6d 78          	mov    QWORD PTR [rbp+0x78],r13
    1931:	49 83 ff 01          	cmp    r15,0x1
    1935:	75 04                	jne    0x193b
    1937:	33 c0                	xor    eax,eax
    1939:	eb 08                	jmp    0x1943
    193b:	41 0f be 45 01       	movsx  eax,BYTE PTR [r13+0x1]
    1940:	c1 e0 08             	shl    eax,0x8
    1943:	48 63 c8             	movsxd rcx,eax
    1946:	41 0f b6 45 00       	movzx  eax,BYTE PTR [r13+0x0]
    194b:	48 0b c8             	or     rcx,rax
    194e:	48 23 4d c8          	and    rcx,QWORD PTR [rbp-0x38]
    1952:	e9 21 fb ff ff       	jmp    0x1478
    1957:	48 8d 1d 0a 10 00 00 	lea    rbx,[rip+0x100a]        # 0x2968
    195e:	4c 89 45 78          	mov    QWORD PTR [rbp+0x78],r8
    1962:	4d 8b e8             	mov    r13,r8
    1965:	eb 3f                	jmp    0x19a6
    1967:	4d 03 ef             	add    r13,r15
    196a:	48 8d 1d f3 0f 00 00 	lea    rbx,[rip+0xff3]        # 0x2964
    1971:	49 83 ff 01          	cmp    r15,0x1
    1975:	75 04                	jne    0x197b
    1977:	33 c0                	xor    eax,eax
    1979:	eb 08                	jmp    0x1983
    197b:	41 0f be 45 01       	movsx  eax,BYTE PTR [r13+0x1]
    1980:	c1 e0 08             	shl    eax,0x8
    1983:	48 63 c8             	movsxd rcx,eax
    1986:	41 0f b6 45 00       	movzx  eax,BYTE PTR [r13+0x0]
    198b:	48 0b c8             	or     rcx,rax
    198e:	48 23 4d c8          	and    rcx,QWORD PTR [rbp-0x38]
    1992:	48 83 f9 0d          	cmp    rcx,0xd
    1996:	48 89 4d b8          	mov    QWORD PTR [rbp-0x48],rcx
    199a:	4c 0f 45 ea          	cmovne r13,rdx
    199e:	4c 89 6d 78          	mov    QWORD PTR [rbp+0x78],r13
    19a2:	44 8b 5d 80          	mov    r11d,DWORD PTR [rbp-0x80]
    19a6:	49 8b ce             	mov    rcx,r14
    19a9:	81 e1 00 04 00 00    	and    ecx,0x400
    19af:	8b c1                	mov    eax,ecx
    19b1:	48 f7 d8             	neg    rax
    19b4:	48 1b d2             	sbb    rdx,rdx
    19b7:	48 f7 da             	neg    rdx
    19ba:	48 ff c2             	inc    rdx
    19bd:	48 f7 d9             	neg    rcx
    19c0:	4d 1b c9             	sbb    r9,r9
    19c3:	41 81 e1 00 ff 00 00 	and    r9d,0xff00
    19ca:	49 81 c1 ff 00 00 00 	add    r9,0xff
    19d1:	4c 89 8d 88 00 00 00 	mov    QWORD PTR [rbp+0x88],r9
    19d8:	49 0f ba e6 0c       	bt     r14,0xc
    19dd:	73 08                	jae    0x19e7
    19df:	48 f7 da             	neg    rdx
    19e2:	4c 8b fa             	mov    r15,rdx
    19e5:	eb 3b                	jmp    0x1a22
    19e7:	45 33 d2             	xor    r10d,r10d
    19ea:	4c 8b c3             	mov    r8,rbx
    19ed:	4c 3b d6             	cmp    r10,rsi
    19f0:	72 0a                	jb     0x19fc
    19f2:	4c 8b fa             	mov    r15,rdx
    19f5:	49 0f ba e6 0b       	bt     r14,0xb
    19fa:	72 22                	jb     0x1a1e
    19fc:	41 0f be 40 01       	movsx  eax,BYTE PTR [r8+0x1]
    1a01:	4c 8b fa             	mov    r15,rdx
    1a04:	c1 e0 08             	shl    eax,0x8
    1a07:	48 63 c8             	movsxd rcx,eax
    1a0a:	41 0f b6 00          	movzx  eax,BYTE PTR [r8]
    1a0e:	48 0b c8             	or     rcx,rax
    1a11:	49 85 c9             	test   r9,rcx
    1a14:	74 08                	je     0x1a1e
    1a16:	49 ff c2             	inc    r10
    1a19:	4c 03 c2             	add    r8,rdx
    1a1c:	eb cf                	jmp    0x19ed
    1a1e:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
    1a22:	49 3b f2             	cmp    rsi,r10
    1a25:	49 0f 42 f2          	cmovb  rsi,r10
    1a29:	48 89 75 a8          	mov    QWORD PTR [rbp-0x58],rsi
    1a2d:	49 8b f6             	mov    rsi,r14
    1a30:	4c 8b 4d a8          	mov    r9,QWORD PTR [rbp-0x58]
    1a34:	81 e6 01 02 00 00    	and    esi,0x201
    1a3a:	48 89 75 18          	mov    QWORD PTR [rbp+0x18],rsi
    1a3e:	48 81 fe 00 02 00 00 	cmp    rsi,0x200
    1a45:	75 45                	jne    0x1a8c
    1a47:	4c 8b 45 c0          	mov    r8,QWORD PTR [rbp-0x40]
    1a4b:	8b 4d 98             	mov    ecx,DWORD PTR [rbp-0x68]
    1a4e:	4d 2b c1             	sub    r8,r9
    1a51:	49 8b c0             	mov    rax,r8
    1a54:	48 0f af c1          	imul   rax,rcx
    1a58:	48 01 45 88          	add    QWORD PTR [rbp-0x78],rax
    1a5c:	49 0f ba e6 0d       	bt     r14,0xd
    1a61:	72 29                	jb     0x1a8c
    1a63:	48 8b 55 90          	mov    rdx,QWORD PTR [rbp-0x70]
    1a67:	4d 85 e4             	test   r12,r12
    1a6a:	74 24                	je     0x1a90
    1a6c:	48 89 4c 24 20       	mov    QWORD PTR [rsp+0x20],rcx
    1a71:	41 b9 20 00 00 00    	mov    r9d,0x20
    1a77:	49 8b cc             	mov    rcx,r12
    1a7a:	e8 9d f5 ff ff       	call   0x101c
    1a7f:	4c 8b 55 a0          	mov    r10,QWORD PTR [rbp-0x60]
    1a83:	4c 8b e0             	mov    r12,rax
    1a86:	4c 8b 4d a8          	mov    r9,QWORD PTR [rbp-0x58]
    1a8a:	eb 04                	jmp    0x1a90
    1a8c:	48 8b 55 90          	mov    rdx,QWORD PTR [rbp-0x70]
    1a90:	48 8b 4d 88          	mov    rcx,QWORD PTR [rbp-0x78]
    1a94:	40 84 ff             	test   dil,dil
    1a97:	0f 84 ea 01 00 00    	je     0x1c87
    1a9d:	45 84 db             	test   r11b,r11b
    1aa0:	74 4f                	je     0x1af1
    1aa2:	8b 55 98             	mov    edx,DWORD PTR [rbp-0x68]
    1aa5:	48 03 ca             	add    rcx,rdx
    1aa8:	48 89 4d 88          	mov    QWORD PTR [rbp-0x78],rcx
    1aac:	49 0f ba e6 0d       	bt     r14,0xd
    1ab1:	72 3e                	jb     0x1af1
    1ab3:	4d 85 e4             	test   r12,r12
    1ab6:	74 39                	je     0x1af1
    1ab8:	48 8b 45 90          	mov    rax,QWORD PTR [rbp-0x70]
    1abc:	33 c9                	xor    ecx,ecx
    1abe:	45 0f b6 c3          	movzx  r8d,r11b
    1ac2:	4c 3b e0             	cmp    r12,rax
    1ac5:	73 26                	jae    0x1aed
    1ac7:	45 88 04 24          	mov    BYTE PTR [r12],r8b
    1acb:	48 83 fa 01          	cmp    rdx,0x1
    1acf:	74 10                	je     0x1ae1
    1ad1:	49 8b c0             	mov    rax,r8
    1ad4:	48 c1 e8 08          	shr    rax,0x8
    1ad8:	41 88 44 24 01       	mov    BYTE PTR [r12+0x1],al
    1add:	48 8b 45 90          	mov    rax,QWORD PTR [rbp-0x70]
    1ae1:	4c 03 e2             	add    r12,rdx
    1ae4:	48 ff c1             	inc    rcx
    1ae7:	48 83 f9 01          	cmp    rcx,0x1
    1aeb:	7c d5                	jl     0x1ac2
    1aed:	48 8b 4d 88          	mov    rcx,QWORD PTR [rbp-0x78]
    1af1:	44 8b 5d 98          	mov    r11d,DWORD PTR [rbp-0x68]
    1af5:	4d 8b c1             	mov    r8,r9
    1af8:	4d 2b c2             	sub    r8,r10
    1afb:	49 8b fe             	mov    rdi,r14
    1afe:	49 8b c0             	mov    rax,r8
    1b01:	49 0f af c3          	imul   rax,r11
    1b05:	48 03 c8             	add    rcx,rax
    1b08:	48 89 4d 88          	mov    QWORD PTR [rbp-0x78],rcx
    1b0c:	81 e7 00 20 00 00    	and    edi,0x2000
    1b12:	75 1d                	jne    0x1b31
    1b14:	4d 85 e4             	test   r12,r12
    1b17:	74 18                	je     0x1b31
    1b19:	48 8b 55 90          	mov    rdx,QWORD PTR [rbp-0x70]
    1b1d:	44 8d 4f 30          	lea    r9d,[rdi+0x30]
    1b21:	49 8b cc             	mov    rcx,r12
    1b24:	4c 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],r11
    1b29:	e8 ee f4 ff ff       	call   0x101c
    1b2e:	4c 8b e0             	mov    r12,rax
    1b31:	44 8b 4d 80          	mov    r9d,DWORD PTR [rbp-0x80]
    1b35:	4c 8b 55 a0          	mov    r10,QWORD PTR [rbp-0x60]
    1b39:	45 33 c0             	xor    r8d,r8d
    1b3c:	45 84 c9             	test   r9b,r9b
    1b3f:	41 0f 95 c0          	setne  r8b
    1b43:	4d 3b c2             	cmp    r8,r10
    1b46:	0f 83 d3 00 00 00    	jae    0x1c1f
    1b4c:	4c 8b 8d 88 00 00 00 	mov    r9,QWORD PTR [rbp+0x88]
    1b53:	48 8b 55 90          	mov    rdx,QWORD PTR [rbp-0x70]
    1b57:	48 8b 75 d0          	mov    rsi,QWORD PTR [rbp-0x30]
    1b5b:	4c 8b 6d 88          	mov    r13,QWORD PTR [rbp-0x78]
    1b5f:	44 8a 75 68          	mov    r14b,BYTE PTR [rbp+0x68]
    1b63:	0f be 43 01          	movsx  eax,BYTE PTR [rbx+0x1]
    1b67:	4d 03 eb             	add    r13,r11
    1b6a:	c1 e0 08             	shl    eax,0x8
    1b6d:	48 63 c8             	movsxd rcx,eax
    1b70:	0f b6 03             	movzx  eax,BYTE PTR [rbx]
    1b73:	48 0b c8             	or     rcx,rax
    1b76:	49 23 c9             	and    rcx,r9
    1b79:	48 85 ff             	test   rdi,rdi
    1b7c:	75 3a                	jne    0x1bb8
    1b7e:	4d 85 e4             	test   r12,r12
    1b81:	74 35                	je     0x1bb8
    1b83:	48 8b 45 90          	mov    rax,QWORD PTR [rbp-0x70]
    1b87:	33 d2                	xor    edx,edx
    1b89:	4c 3b e0             	cmp    r12,rax
    1b8c:	73 26                	jae    0x1bb4
    1b8e:	41 88 0c 24          	mov    BYTE PTR [r12],cl
    1b92:	49 83 fb 01          	cmp    r11,0x1
    1b96:	74 10                	je     0x1ba8
    1b98:	48 8b c1             	mov    rax,rcx
    1b9b:	48 c1 e8 08          	shr    rax,0x8
    1b9f:	41 88 44 24 01       	mov    BYTE PTR [r12+0x1],al
    1ba4:	48 8b 45 90          	mov    rax,QWORD PTR [rbp-0x70]
    1ba8:	4d 03 e3             	add    r12,r11
    1bab:	48 ff c2             	inc    rdx
    1bae:	48 83 fa 01          	cmp    rdx,0x1
    1bb2:	7c d5                	jl     0x1b89
    1bb4:	48 8b 55 90          	mov    rdx,QWORD PTR [rbp-0x70]
    1bb8:	49 03 df             	add    rbx,r15
    1bbb:	49 ff c0             	inc    r8
    1bbe:	45 84 f6             	test   r14b,r14b
    1bc1:	74 43                	je     0x1c06
    1bc3:	48 ff c6             	inc    rsi
    1bc6:	48 83 fe 03          	cmp    rsi,0x3
    1bca:	75 3a                	jne    0x1c06
    1bcc:	33 f6                	xor    esi,esi
    1bce:	49 ff c0             	inc    r8
    1bd1:	4d 3b c2             	cmp    r8,r10
    1bd4:	73 39                	jae    0x1c0f
    1bd6:	4d 03 eb             	add    r13,r11
    1bd9:	48 85 ff             	test   rdi,rdi
    1bdc:	75 28                	jne    0x1c06
    1bde:	4d 85 e4             	test   r12,r12
    1be1:	74 23                	je     0x1c06
    1be3:	33 c0                	xor    eax,eax
    1be5:	4c 3b e2             	cmp    r12,rdx
    1be8:	73 1c                	jae    0x1c06
    1bea:	41 c6 04 24 2c       	mov    BYTE PTR [r12],0x2c
    1bef:	49 83 fb 01          	cmp    r11,0x1
    1bf3:	74 05                	je     0x1bfa
    1bf5:	41 88 74 24 01       	mov    BYTE PTR [r12+0x1],sil
    1bfa:	4d 03 e3             	add    r12,r11
    1bfd:	48 ff c0             	inc    rax
    1c00:	48 83 f8 01          	cmp    rax,0x1
    1c04:	7c df                	jl     0x1be5
    1c06:	4d 3b c2             	cmp    r8,r10
    1c09:	0f 82 54 ff ff ff    	jb     0x1b63
    1c0f:	4c 8b 75 70          	mov    r14,QWORD PTR [rbp+0x70]
    1c13:	48 8b 75 18          	mov    rsi,QWORD PTR [rbp+0x18]
    1c17:	4c 89 6d 88          	mov    QWORD PTR [rbp-0x78],r13
    1c1b:	4c 8b 6d 78          	mov    r13,QWORD PTR [rbp+0x78]
    1c1f:	48 8b 5d 88          	mov    rbx,QWORD PTR [rbp-0x78]
    1c23:	48 81 fe 01 02 00 00 	cmp    rsi,0x201
    1c2a:	75 3b                	jne    0x1c67
    1c2c:	48 8b 4d c0          	mov    rcx,QWORD PTR [rbp-0x40]
    1c30:	48 2b 4d a8          	sub    rcx,QWORD PTR [rbp-0x58]
    1c34:	48 8b c1             	mov    rax,rcx
    1c37:	49 0f af c3          	imul   rax,r11
    1c3b:	48 03 d8             	add    rbx,rax
    1c3e:	48 89 5d 88          	mov    QWORD PTR [rbp-0x78],rbx
    1c42:	48 85 ff             	test   rdi,rdi
    1c45:	75 20                	jne    0x1c67
    1c47:	4d 85 e4             	test   r12,r12
    1c4a:	74 1b                	je     0x1c67
    1c4c:	48 8b 55 90          	mov    rdx,QWORD PTR [rbp-0x70]
    1c50:	44 8d 4f 20          	lea    r9d,[rdi+0x20]
    1c54:	4c 8b c1             	mov    r8,rcx
    1c57:	4c 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],r11
    1c5c:	49 8b cc             	mov    rcx,r12
    1c5f:	e8 b8 f3 ff ff       	call   0x101c
    1c64:	4c 8b e0             	mov    r12,rax
    1c67:	4c 8b 7d e0          	mov    r15,QWORD PTR [rbp-0x20]
    1c6b:	be 01 00 00 00       	mov    esi,0x1
    1c70:	4d 03 ef             	add    r13,r15
    1c73:	4c 89 6d 78          	mov    QWORD PTR [rbp+0x78],r13
    1c77:	4c 3b fe             	cmp    r15,rsi
    1c7a:	0f 85 ab 00 00 00    	jne    0x1d2b
    1c80:	33 c0                	xor    eax,eax
    1c82:	e9 ac 00 00 00       	jmp    0x1d33
    1c87:	44 8b 5d 98          	mov    r11d,DWORD PTR [rbp-0x68]
    1c8b:	4d 8b c1             	mov    r8,r9
    1c8e:	4d 2b c2             	sub    r8,r10
    1c91:	49 8b fe             	mov    rdi,r14
    1c94:	49 8b c0             	mov    rax,r8
    1c97:	49 0f af c3          	imul   rax,r11
    1c9b:	48 03 c8             	add    rcx,rax
    1c9e:	48 89 4d 88          	mov    QWORD PTR [rbp-0x78],rcx
    1ca2:	81 e7 00 20 00 00    	and    edi,0x2000
    1ca8:	75 1d                	jne    0x1cc7
    1caa:	4d 85 e4             	test   r12,r12
    1cad:	74 18                	je     0x1cc7
    1caf:	44 8d 4f 20          	lea    r9d,[rdi+0x20]
    1cb3:	4c 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],r11
    1cb8:	49 8b cc             	mov    rcx,r12
    1cbb:	e8 5c f3 ff ff       	call   0x101c
    1cc0:	48 8b 4d 88          	mov    rcx,QWORD PTR [rbp-0x78]
    1cc4:	4c 8b e0             	mov    r12,rax
    1cc7:	44 8b 4d 80          	mov    r9d,DWORD PTR [rbp-0x80]
    1ccb:	45 84 c9             	test   r9b,r9b
    1cce:	0f 84 61 fe ff ff    	je     0x1b35
    1cd4:	49 03 cb             	add    rcx,r11
    1cd7:	48 89 4d 88          	mov    QWORD PTR [rbp-0x78],rcx
    1cdb:	48 85 ff             	test   rdi,rdi
    1cde:	0f 85 51 fe ff ff    	jne    0x1b35
    1ce4:	4d 85 e4             	test   r12,r12
    1ce7:	0f 84 48 fe ff ff    	je     0x1b35
    1ced:	48 8b 45 90          	mov    rax,QWORD PTR [rbp-0x70]
    1cf1:	33 c9                	xor    ecx,ecx
    1cf3:	41 0f b6 d1          	movzx  edx,r9b
    1cf7:	4c 3b e0             	cmp    r12,rax
    1cfa:	0f 83 35 fe ff ff    	jae    0x1b35
    1d00:	41 88 14 24          	mov    BYTE PTR [r12],dl
    1d04:	49 83 fb 01          	cmp    r11,0x1
    1d08:	74 10                	je     0x1d1a
    1d0a:	48 8b c2             	mov    rax,rdx
    1d0d:	48 c1 e8 08          	shr    rax,0x8
    1d11:	41 88 44 24 01       	mov    BYTE PTR [r12+0x1],al
    1d16:	48 8b 45 90          	mov    rax,QWORD PTR [rbp-0x70]
    1d1a:	4d 03 e3             	add    r12,r11
    1d1d:	48 ff c1             	inc    rcx
    1d20:	48 83 f9 01          	cmp    rcx,0x1
    1d24:	7c d1                	jl     0x1cf7
    1d26:	e9 0a fe ff ff       	jmp    0x1b35
    1d2b:	41 0f be 45 01       	movsx  eax,BYTE PTR [r13+0x1]
    1d30:	c1 e0 08             	shl    eax,0x8
    1d33:	4c 8b 5d b0          	mov    r11,QWORD PTR [rbp-0x50]
    1d37:	4c 8b 4d 90          	mov    r9,QWORD PTR [rbp-0x70]
    1d3b:	48 63 c8             	movsxd rcx,eax
    1d3e:	41 0f b6 45 00       	movzx  eax,BYTE PTR [r13+0x0]
    1d43:	48 0b c8             	or     rcx,rax
    1d46:	48 23 4d c8          	and    rcx,QWORD PTR [rbp-0x38]
    1d4a:	48 89 4d b8          	mov    QWORD PTR [rbp-0x48],rcx
    1d4e:	0f 85 37 f4 ff ff    	jne    0x118b
    1d54:	8b 4d 98             	mov    ecx,DWORD PTR [rbp-0x68]
    1d57:	33 d2                	xor    edx,edx
    1d59:	49 0f ba e6 0d       	bt     r14,0xd
    1d5e:	73 08                	jae    0x1d68
    1d60:	48 8b c3             	mov    rax,rbx
    1d63:	48 f7 f1             	div    rcx
    1d66:	eb 2f                	jmp    0x1d97
    1d68:	49 8b c4             	mov    rax,r12
    1d6b:	4e 8d 04 09          	lea    r8,[rcx+r9*1]
    1d6f:	49 3b c0             	cmp    rax,r8
    1d72:	73 17                	jae    0x1d8b
    1d74:	c6 00 00             	mov    BYTE PTR [rax],0x0
    1d77:	48 3b ce             	cmp    rcx,rsi
    1d7a:	74 04                	je     0x1d80
    1d7c:	c6 40 01 00          	mov    BYTE PTR [rax+0x1],0x0
    1d80:	48 03 c1             	add    rax,rcx
    1d83:	48 03 d6             	add    rdx,rsi
    1d86:	48 3b d6             	cmp    rdx,rsi
    1d89:	7c e4                	jl     0x1d6f
    1d8b:	4c 2b 65 e8          	sub    r12,QWORD PTR [rbp-0x18]
    1d8f:	49 8b c4             	mov    rax,r12
    1d92:	48 99                	cqo
    1d94:	48 f7 f9             	idiv   rcx
    1d97:	48 8b 9c 24 60 01 00 	mov    rbx,QWORD PTR [rsp+0x160]
    1d9e:	00 
    1d9f:	48 81 c4 20 01 00 00 	add    rsp,0x120
    1da6:	41 5f                	pop    r15
    1da8:	41 5e                	pop    r14
    1daa:	41 5d                	pop    r13
    1dac:	41 5c                	pop    r12
    1dae:	5f                   	pop    rdi
    1daf:	5e                   	pop    rsi
    1db0:	5d                   	pop    rbp
    1db1:	c3                   	ret
    1db2:	cc                   	int3
    1db3:	cc                   	int3
    1db4:	4c 8b dc             	mov    r11,rsp
    1db7:	4d 89 4b 20          	mov    QWORD PTR [r11+0x20],r9
    1dbb:	48 83 ec 38          	sub    rsp,0x38
    1dbf:	49 83 63 f0 00       	and    QWORD PTR [r11-0x10],0x0
    1dc4:	49 8d 43 28          	lea    rax,[r11+0x28]
    1dc8:	49 89 43 e8          	mov    QWORD PTR [r11-0x18],rax
    1dcc:	e8 7f f2 ff ff       	call   0x1050
    1dd1:	48 83 c4 38          	add    rsp,0x38
    1dd5:	c3                   	ret


/home/lamggm/.cache/xeon-v4-research/v3x4-0.10b-i306f2-rc9_no_ucode_lock_oc.efi:     file format pei-x86-64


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
     2b0:	48 89 05 81 27 00 00 	mov    QWORD PTR [rip+0x2781],rax        # 0x2a38
     2b7:	48 8b 42 58          	mov    rax,QWORD PTR [rdx+0x58]
     2bb:	48 89 05 86 27 00 00 	mov    QWORD PTR [rip+0x2786],rax        # 0x2a48
     2c2:	48 89 0d 77 27 00 00 	mov    QWORD PTR [rip+0x2777],rcx        # 0x2a40
     2c9:	48 89 15 60 27 00 00 	mov    QWORD PTR [rip+0x2760],rdx        # 0x2a30
     2d0:	e8 07 00 00 00       	call   0x2dc
     2d5:	48 83 c4 28          	add    rsp,0x28
     2d9:	c3                   	ret
     2da:	cc                   	int3
     2db:	cc                   	int3
     2dc:	40 53                	rex push rbx
     2de:	48 83 ec 40          	sub    rsp,0x40
     2e2:	48 8b 42 40          	mov    rax,QWORD PTR [rdx+0x40]
     2e6:	48 8b da             	mov    rbx,rdx
     2e9:	48 8d 15 d0 1a 00 00 	lea    rdx,[rip+0x1ad0]        # 0x1dc0
     2f0:	48 8b c8             	mov    rcx,rax
     2f3:	ff 50 08             	call   QWORD PTR [rax+0x8]
     2f6:	48 85 c0             	test   rax,rax
     2f9:	0f 88 f6 00 00 00    	js     0x3f5
     2ff:	41 b9 02 00 00 00    	mov    r9d,0x2
     305:	4c 8d 05 44 1b 00 00 	lea    r8,[rip+0x1b44]        # 0x1e50
     30c:	48 8d 15 65 1b 00 00 	lea    rdx,[rip+0x1b65]        # 0x1e78
     313:	48 8d 0d 8e 1b 00 00 	lea    rcx,[rip+0x1b8e]        # 0x1ea8
     31a:	e8 b5 0c 00 00       	call   0xfd4
     31f:	48 8b cb             	mov    rcx,rbx
     322:	e8 f5 00 00 00       	call   0x41c
     327:	48 85 c0             	test   rax,rax
     32a:	0f 88 c5 00 00 00    	js     0x3f5
     330:	48 8b 0d 21 27 00 00 	mov    rcx,QWORD PTR [rip+0x2721]        # 0x2a58
     337:	48 81 c1 30 03 00 00 	add    rcx,0x330
     33e:	e8 a1 01 00 00       	call   0x4e4
     343:	48 85 c0             	test   rax,rax
     346:	0f 88 a9 00 00 00    	js     0x3f5
     34c:	e8 47 02 00 00       	call   0x598
     351:	48 85 c0             	test   rax,rax
     354:	0f 88 9b 00 00 00    	js     0x3f5
     35a:	48 8b 15 0f 27 00 00 	mov    rdx,QWORD PTR [rip+0x270f]        # 0x2a70
     361:	eb 79                	jmp    0x3dc
     363:	48 69 c2 98 01 00 00 	imul   rax,rdx,0x198
     36a:	4c 8b 84 08 80 01 00 	mov    r8,QWORD PTR [rax+rcx*1+0x180]
     371:	00 
     372:	4c 39 81 38 03 00 00 	cmp    QWORD PTR [rcx+0x338],r8
     379:	75 09                	jne    0x384
     37b:	33 c9                	xor    ecx,ecx
     37d:	e8 46 06 00 00       	call   0x9c8
     382:	eb 47                	jmp    0x3cb
     384:	48 8b 05 dd 26 00 00 	mov    rax,QWORD PTR [rip+0x26dd]        # 0x2a68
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
     3b5:	48 8b 15 b4 26 00 00 	mov    rdx,QWORD PTR [rip+0x26b4]        # 0x2a70
     3bc:	48 8d 0d 2d 1b 00 00 	lea    rcx,[rip+0x1b2d]        # 0x1ef0
     3c3:	4c 8b c0             	mov    r8,rax
     3c6:	e8 09 0c 00 00       	call   0xfd4
     3cb:	48 8b 15 9e 26 00 00 	mov    rdx,QWORD PTR [rip+0x269e]        # 0x2a70
     3d2:	48 ff c2             	inc    rdx
     3d5:	48 89 15 94 26 00 00 	mov    QWORD PTR [rip+0x2694],rdx        # 0x2a70
     3dc:	48 8b 0d 75 26 00 00 	mov    rcx,QWORD PTR [rip+0x2675]        # 0x2a58
     3e3:	48 8b 81 30 03 00 00 	mov    rax,QWORD PTR [rcx+0x330]
     3ea:	48 3b 10             	cmp    rdx,QWORD PTR [rax]
     3ed:	0f 82 70 ff ff ff    	jb     0x363
     3f3:	eb 07                	jmp    0x3fc
     3f5:	48 8b 0d 5c 26 00 00 	mov    rcx,QWORD PTR [rip+0x265c]        # 0x2a58
     3fc:	80 b9 40 03 00 00 01 	cmp    BYTE PTR [rcx+0x340],0x1
     403:	75 0c                	jne    0x411
     405:	48 8d 0d 64 1b 00 00 	lea    rcx,[rip+0x1b64]        # 0x1f70
     40c:	e8 c3 0b 00 00       	call   0xfd4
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
     44d:	e8 ca 0a 00 00       	call   0xf1c
     452:	48 89 05 ff 25 00 00 	mov    QWORD PTR [rip+0x25ff],rax        # 0x2a58
     459:	48 85 c0             	test   rax,rax
     45c:	75 0c                	jne    0x46a
     45e:	48 b8 09 00 00 00 00 	movabs rax,0x8000000000000009
     465:	00 00 80 
     468:	eb 6f                	jmp    0x4d9
     46a:	ba 48 03 00 00       	mov    edx,0x348
     46f:	48 8b c8             	mov    rcx,rax
     472:	e8 05 0a 00 00       	call   0xe7c
     477:	4c 8b 5b 60          	mov    r11,QWORD PTR [rbx+0x60]
     47b:	4c 8d 05 e6 25 00 00 	lea    r8,[rip+0x25e6]        # 0x2a68
     482:	33 d2                	xor    edx,edx
     484:	48 8d 4d f0          	lea    rcx,[rbp-0x10]
     488:	41 ff 93 40 01 00 00 	call   QWORD PTR [r11+0x140]
     48f:	48 8b d8             	mov    rbx,rax
     492:	48 85 c0             	test   rax,rax
     495:	79 14                	jns    0x4ab
     497:	48 8d 0d 52 1b 00 00 	lea    rcx,[rip+0x1b52]        # 0x1ff0
     49e:	48 8b d3             	mov    rdx,rbx
     4a1:	e8 2e 0b 00 00       	call   0xfd4
     4a6:	48 8b c3             	mov    rax,rbx
     4a9:	eb 2e                	jmp    0x4d9
     4ab:	48 8b 05 b6 25 00 00 	mov    rax,QWORD PTR [rip+0x25b6]        # 0x2a68
     4b2:	48 8b 15 9f 25 00 00 	mov    rdx,QWORD PTR [rip+0x259f]        # 0x2a58
     4b9:	48 8b c8             	mov    rcx,rax
     4bc:	48 81 c2 38 03 00 00 	add    rdx,0x338
     4c3:	ff 50 30             	call   QWORD PTR [rax+0x30]
     4c6:	48 8b d8             	mov    rbx,rax
     4c9:	48 85 c0             	test   rax,rax
     4cc:	79 09                	jns    0x4d7
     4ce:	48 8d 0d 8b 1b 00 00 	lea    rcx,[rip+0x1b8b]        # 0x2060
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
     503:	e8 14 0a 00 00       	call   0xf1c
     508:	33 ff                	xor    edi,edi
     50a:	48 8b d8             	mov    rbx,rax
     50d:	48 85 c0             	test   rax,rax
     510:	75 0c                	jne    0x51e
     512:	48 b8 09 00 00 00 00 	movabs rax,0x8000000000000009
     519:	00 00 80 
     51c:	eb 64                	jmp    0x582
     51e:	48 8b d6             	mov    rdx,rsi
     521:	48 8b cb             	mov    rcx,rbx
     524:	e8 53 09 00 00       	call   0xe7c
     529:	48 8b 05 38 25 00 00 	mov    rax,QWORD PTR [rip+0x2538]        # 0x2a68
     530:	48 8d 73 08          	lea    rsi,[rbx+0x8]
     534:	4c 8d 43 10          	lea    r8,[rbx+0x10]
     538:	48 8b d6             	mov    rdx,rsi
     53b:	48 8b c8             	mov    rcx,rax
     53e:	ff 10                	call   QWORD PTR [rax]
     540:	48 85 c0             	test   rax,rax
     543:	78 3d                	js     0x582
     545:	48 39 3e             	cmp    QWORD PTR [rsi],rdi
     548:	76 30                	jbe    0x57a
     54a:	48 8b 05 17 25 00 00 	mov    rax,QWORD PTR [rip+0x2517]        # 0x2a68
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
     5bb:	48 8d 0d 06 1b 00 00 	lea    rcx,[rip+0x1b06]        # 0x20c8
     5c2:	e8 0d 0a 00 00       	call   0xfd4
     5c7:	4c 8b 0d 8a 24 00 00 	mov    r9,QWORD PTR [rip+0x248a]        # 0x2a58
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
     5f7:	48 8b 05 6a 24 00 00 	mov    rax,QWORD PTR [rip+0x246a]        # 0x2a68
     5fe:	4c 8d 45 f7          	lea    r8,[rbp-0x9]
     602:	48 8b d3             	mov    rdx,rbx
     605:	48 8b c8             	mov    rcx,rax
     608:	ff 50 08             	call   QWORD PTR [rax+0x8]
     60b:	49 03 f4             	add    rsi,r12
     60e:	44 39 65 0b          	cmp    DWORD PTR [rbp+0xb],r12d
     612:	75 07                	jne    0x61b
     614:	49 3b fc             	cmp    rdi,r12
     617:	49 0f 45 fc          	cmovne rdi,r12
     61b:	4c 8b 0d 36 24 00 00 	mov    r9,QWORD PTR [rip+0x2436]        # 0x2a58
     622:	49 8b 81 30 03 00 00 	mov    rax,QWORD PTR [r9+0x330]
     629:	48 8b 48 08          	mov    rcx,QWORD PTR [rax+0x8]
     62d:	49 2b cc             	sub    rcx,r12
     630:	48 3b d9             	cmp    rbx,rcx
     633:	74 67                	je     0x69c
     635:	8b 45 03             	mov    eax,DWORD PTR [rbp+0x3]
     638:	4c 8b 15 31 24 00 00 	mov    r10,QWORD PTR [rip+0x2431]        # 0x2a70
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
     67f:	4c 89 15 ea 23 00 00 	mov    QWORD PTR [rip+0x23ea],r10        # 0x2a70
     686:	49 8b 81 30 03 00 00 	mov    rax,QWORD PTR [r9+0x330]
     68d:	49 03 dc             	add    rbx,r12
     690:	48 3b 58 08          	cmp    rbx,QWORD PTR [rax+0x8]
     694:	0f 82 5d ff ff ff    	jb     0x5f7
     69a:	eb 35                	jmp    0x6d1
     69c:	4c 69 05 c9 23 00 00 	imul   r8,QWORD PTR [rip+0x23c9],0x198        # 0x2a70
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
     6db:	4c 89 3d 8e 23 00 00 	mov    QWORD PTR [rip+0x238e],r15        # 0x2a70
     6e2:	4c 39 38             	cmp    QWORD PTR [rax],r15
     6e5:	0f 86 8f 02 00 00    	jbe    0x97a
     6eb:	4c 8d 1d 0e f9 ff ff 	lea    r11,[rip+0xfffffffffffff90e]        # 0x0
     6f2:	43 8b 84 83 58 25 00 	mov    eax,DWORD PTR [r11+r8*4+0x2558]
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
     760:	e8 63 05 00 00       	call   0xcc8
     765:	48 83 c6 04          	add    rsi,0x4
     769:	48 83 c7 04          	add    rdi,0x4
     76d:	4d 2b f4             	sub    r14,r12
     770:	75 de                	jne    0x750
     772:	49 03 dc             	add    rbx,r12
     775:	48 83 fb 03          	cmp    rbx,0x3
     779:	72 ab                	jb     0x726
     77b:	48 8b 1d ee 22 00 00 	mov    rbx,QWORD PTR [rip+0x22ee]        # 0x2a70
     782:	4c 8d 4d 0f          	lea    r9,[rbp+0xf]
     786:	4c 8b 1d cb 22 00 00 	mov    r11,QWORD PTR [rip+0x22cb]        # 0x2a58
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
     812:	48 8d 0d ef 18 00 00 	lea    rcx,[rip+0x18ef]        # 0x2108
     819:	4f 8b 8c 1a 88 01 00 	mov    r9,QWORD PTR [r10+r11*1+0x188]
     820:	00 
     821:	48 8b d3             	mov    rdx,rbx
     824:	48 89 44 24 20       	mov    QWORD PTR [rsp+0x20],rax
     829:	e8 a6 07 00 00       	call   0xfd4
     82e:	4c 8b 05 3b 22 00 00 	mov    r8,QWORD PTR [rip+0x223b]        # 0x2a70
     835:	4c 8d 1d c4 f7 ff ff 	lea    r11,[rip+0xfffffffffffff7c4]        # 0x0
     83c:	4c 8b 0d 15 22 00 00 	mov    r9,QWORD PTR [rip+0x2215]        # 0x2a58
     843:	b9 ce 00 00 00       	mov    ecx,0xce
     848:	4d 69 d0 98 01 00 00 	imul   r10,r8,0x198
     84f:	43 8b 84 83 58 25 00 	mov    eax,DWORD PTR [r11+r8*4+0x2558]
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
     895:	48 89 05 b4 21 00 00 	mov    QWORD PTR [rip+0x21b4],rax        # 0x2a50
     89c:	33 c0                	xor    eax,eax
     89e:	0f 30                	wrmsr
     8a0:	0f 32                	rdmsr
     8a2:	48 c1 e2 20          	shl    rdx,0x20
     8a6:	48 0b c2             	or     rax,rdx
     8a9:	48 8b c8             	mov    rcx,rax
     8ac:	48 89 05 ad 21 00 00 	mov    QWORD PTR [rip+0x21ad],rax        # 0x2a60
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
     8df:	43 8b 84 83 58 25 00 	mov    eax,DWORD PTR [r11+r8*4+0x2558]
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
     912:	48 89 05 37 21 00 00 	mov    QWORD PTR [rip+0x2137],rax        # 0x2a50
     919:	33 c0                	xor    eax,eax
     91b:	0f 30                	wrmsr
     91d:	0f 32                	rdmsr
     91f:	48 c1 e2 20          	shl    rdx,0x20
     923:	48 0b c2             	or     rax,rdx
     926:	48 8b c8             	mov    rcx,rax
     929:	48 89 05 30 21 00 00 	mov    QWORD PTR [rip+0x2130],rax        # 0x2a60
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
     953:	43 8b 84 83 58 25 00 	mov    eax,DWORD PTR [r11+r8*4+0x2558]
     95a:	00 
     95b:	4d 03 c4             	add    r8,r12
     95e:	43 89 44 0a 50       	mov    DWORD PTR [r10+r9*1+0x50],eax
     963:	49 8b 81 30 03 00 00 	mov    rax,QWORD PTR [r9+0x330]
     96a:	4c 89 05 ff 20 00 00 	mov    QWORD PTR [rip+0x20ff],r8        # 0x2a70
     971:	4c 3b 00             	cmp    r8,QWORD PTR [rax]
     974:	0f 82 78 fd ff ff    	jb     0x6f2
     97a:	4c 89 3d ef 20 00 00 	mov    QWORD PTR [rip+0x20ef],r15        # 0x2a70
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
     9a4:	48 8d 0d 15 18 00 00 	lea    rcx,[rip+0x1815]        # 0x21c0
     9ab:	eb 07                	jmp    0x9b4
     9ad:	48 8d 0d 8c 17 00 00 	lea    rcx,[rip+0x178c]        # 0x2140
     9b4:	e8 1b 06 00 00       	call   0xfd4
     9b9:	48 b8 15 00 00 00 00 	movabs rax,0x8000000000000015
     9c0:	00 00 80 
     9c3:	eb be                	jmp    0x983
     9c5:	cc                   	int3
     9c6:	cc                   	int3
     9c7:	cc                   	int3
     9c8:	48 83 ec 28          	sub    rsp,0x28
     9cc:	48 8b 15 9d 20 00 00 	mov    rdx,QWORD PTR [rip+0x209d]        # 0x2a70
     9d3:	48 8d 0d 46 18 00 00 	lea    rcx,[rip+0x1846]        # 0x2220
     9da:	e8 f5 05 00 00       	call   0xfd4
     9df:	b9 94 01 00 00       	mov    ecx,0x194
     9e4:	0f 32                	rdmsr
     9e6:	48 c1 e2 20          	shl    rdx,0x20
     9ea:	48 0b c2             	or     rax,rdx
     9ed:	48 89 05 6c 20 00 00 	mov    QWORD PTR [rip+0x206c],rax        # 0x2a60
     9f4:	48 0f ba e0 14       	bt     rax,0x14
     9f9:	73 10                	jae    0xa0b
     9fb:	48 8d 0d 6e 18 00 00 	lea    rcx,[rip+0x186e]        # 0x2270
     a02:	48 83 c4 28          	add    rsp,0x28
     a06:	e9 c9 05 00 00       	jmp    0xfd4
     a0b:	48 69 0d 5a 20 00 00 	imul   rcx,QWORD PTR [rip+0x205a],0x198        # 0x2a70
     a12:	98 01 00 00 
     a16:	48 8b 05 3b 20 00 00 	mov    rax,QWORD PTR [rip+0x203b]        # 0x2a58
     a1d:	41 b8 f1 06 04 00    	mov    r8d,0x406f1
     a23:	8b 54 01 7c          	mov    edx,DWORD PTR [rcx+rax*1+0x7c]
     a27:	41 3b d0             	cmp    edx,r8d
     a2a:	74 10                	je     0xa3c
     a2c:	48 8d 0d 9d 18 00 00 	lea    rcx,[rip+0x189d]        # 0x22d0
     a33:	48 83 c4 28          	add    rsp,0x28
     a37:	e9 98 05 00 00       	jmp    0xfd4
     a3c:	e8 37 00 00 00       	call   0xa78
     a41:	e8 1e 01 00 00       	call   0xb64
     a46:	b9 94 01 00 00       	mov    ecx,0x194
     a4b:	0f 32                	rdmsr
     a4d:	48 c1 e2 20          	shl    rdx,0x20
     a51:	48 0b c2             	or     rax,rdx
     a54:	48 89 05 05 20 00 00 	mov    QWORD PTR [rip+0x2005],rax        # 0x2a60
     a5b:	48 0f ba e8 14       	bts    rax,0x14
     a60:	48 8b d0             	mov    rdx,rax
     a63:	48 89 05 e6 1f 00 00 	mov    QWORD PTR [rip+0x1fe6],rax        # 0x2a50
     a6a:	48 c1 ea 20          	shr    rdx,0x20
     a6e:	0f 30                	wrmsr
     a70:	48 83 c4 28          	add    rsp,0x28
     a74:	c3                   	ret
     a75:	cc                   	int3
     a76:	cc                   	int3
     a77:	cc                   	int3
     a78:	48 83 ec 28          	sub    rsp,0x28
     a7c:	48 69 05 e9 1f 00 00 	imul   rax,QWORD PTR [rip+0x1fe9],0x198        # 0x2a70
     a83:	98 01 00 00 
     a87:	48 8b 15 ca 1f 00 00 	mov    rdx,QWORD PTR [rip+0x1fca]        # 0x2a58
     a8e:	48 8d 0d bb 18 00 00 	lea    rcx,[rip+0x18bb]        # 0x2350
     a95:	4c 8b 44 10 20       	mov    r8,QWORD PTR [rax+rdx*1+0x20]
     a9a:	48 8b 94 10 88 01 00 	mov    rdx,QWORD PTR [rax+rdx*1+0x188]
     aa1:	00 
     aa2:	e8 2d 05 00 00       	call   0xfd4
     aa7:	4c 8b 15 aa 1f 00 00 	mov    r10,QWORD PTR [rip+0x1faa]        # 0x2a58
     aae:	45 33 c0             	xor    r8d,r8d
     ab1:	4c 69 0d b4 1f 00 00 	imul   r9,QWORD PTR [rip+0x1fb4],0x198        # 0x2a70
     ab8:	98 01 00 00 
     abc:	41 8b c8             	mov    ecx,r8d
     abf:	4b 8b 44 11 20       	mov    rax,QWORD PTR [r9+r10*1+0x20]
     ac4:	48 d3 e0             	shl    rax,cl
     ac7:	48 83 c1 08          	add    rcx,0x8
     acb:	4c 0b c0             	or     r8,rax
     ace:	48 83 f9 40          	cmp    rcx,0x40
     ad2:	72 eb                	jb     0xabf
     ad4:	49 8b d0             	mov    rdx,r8
     ad7:	49 8b c0             	mov    rax,r8
     ada:	48 c1 ea 20          	shr    rdx,0x20
     ade:	b9 ad 01 00 00       	mov    ecx,0x1ad
     ae3:	0f 30                	wrmsr
     ae5:	49 8b d0             	mov    rdx,r8
     ae8:	b9 ae 01 00 00       	mov    ecx,0x1ae
     aed:	48 c1 ea 20          	shr    rdx,0x20
     af1:	0f 30                	wrmsr
     af3:	48 b8 00 00 00 00 00 	movabs rax,0x8000000000000000
     afa:	00 00 80 
     afd:	b9 af 01 00 00       	mov    ecx,0x1af
     b02:	4c 0b c0             	or     r8,rax
     b05:	49 8b d0             	mov    rdx,r8
     b08:	49 8b c0             	mov    rax,r8
     b0b:	48 c1 ea 20          	shr    rdx,0x20
     b0f:	0f 30                	wrmsr
     b11:	b9 20 06 00 00       	mov    ecx,0x620
     b16:	0f 32                	rdmsr
     b18:	48 c1 e2 20          	shl    rdx,0x20
     b1c:	48 8d 0d 9d 18 00 00 	lea    rcx,[rip+0x189d]        # 0x23c0
     b23:	48 0b c2             	or     rax,rdx
     b26:	4b 8b 54 11 48       	mov    rdx,QWORD PTR [r9+r10*1+0x48]
     b2b:	48 89 05 2e 1f 00 00 	mov    QWORD PTR [rip+0x1f2e],rax        # 0x2a60
     b32:	48 25 00 ff ff ff    	and    rax,0xffffffffffffff00
     b38:	48 0b c2             	or     rax,rdx
     b3b:	48 89 05 0e 1f 00 00 	mov    QWORD PTR [rip+0x1f0e],rax        # 0x2a50
     b42:	e8 8d 04 00 00       	call   0xfd4
     b47:	48 8b 15 02 1f 00 00 	mov    rdx,QWORD PTR [rip+0x1f02]        # 0x2a50
     b4e:	b9 20 06 00 00       	mov    ecx,0x620
     b53:	48 8b c2             	mov    rax,rdx
     b56:	48 c1 ea 20          	shr    rdx,0x20
     b5a:	0f 30                	wrmsr
     b5c:	48 83 c4 28          	add    rsp,0x28
     b60:	c3                   	ret
     b61:	cc                   	int3
     b62:	cc                   	int3
     b63:	cc                   	int3
     b64:	40 57                	rex push rdi
     b66:	48 83 ec 20          	sub    rsp,0x20
     b6a:	48 8d 0d bf 18 00 00 	lea    rcx,[rip+0x18bf]        # 0x2430
     b71:	e8 5e 04 00 00       	call   0xfd4
     b76:	4c 69 05 ef 1e 00 00 	imul   r8,QWORD PTR [rip+0x1eef],0x198        # 0x2a70
     b7d:	98 01 00 00 
     b81:	4c 8b 0d d0 1e 00 00 	mov    r9,QWORD PTR [rip+0x1ed0]        # 0x2a58
     b88:	bf 50 01 00 00       	mov    edi,0x150
     b8d:	43 83 3c 08 00       	cmp    DWORD PTR [r8+r9*1],0x0
     b92:	74 3b                	je     0xbcf
     b94:	43 8b 04 08          	mov    eax,DWORD PTR [r8+r9*1]
     b98:	8b cf                	mov    ecx,edi
     b9a:	4b 8b 54 08 10       	mov    rdx,QWORD PTR [r8+r9*1+0x10]
     b9f:	48 0b d0             	or     rdx,rax
     ba2:	48 b8 00 00 00 00 11 	movabs rax,0x8000001100000000
     ba9:	00 00 80 
     bac:	48 0b d0             	or     rdx,rax
     baf:	48 89 15 9a 1e 00 00 	mov    QWORD PTR [rip+0x1e9a],rdx        # 0x2a50
     bb6:	48 8b c2             	mov    rax,rdx
     bb9:	48 c1 ea 20          	shr    rdx,0x20
     bbd:	0f 30                	wrmsr
     bbf:	0f 32                	rdmsr
     bc1:	48 c1 e2 20          	shl    rdx,0x20
     bc5:	48 0b c2             	or     rax,rdx
     bc8:	48 89 05 91 1e 00 00 	mov    QWORD PTR [rip+0x1e91],rax        # 0x2a60
     bcf:	43 8b 44 08 28       	mov    eax,DWORD PTR [r8+r9*1+0x28]
     bd4:	85 c0                	test   eax,eax
     bd6:	74 37                	je     0xc0f
     bd8:	4b 8b 54 08 38       	mov    rdx,QWORD PTR [r8+r9*1+0x38]
     bdd:	8b cf                	mov    ecx,edi
     bdf:	48 0b d0             	or     rdx,rax
     be2:	48 b8 00 00 00 00 11 	movabs rax,0x8000021100000000
     be9:	02 00 80 
     bec:	48 0b d0             	or     rdx,rax
     bef:	48 89 15 5a 1e 00 00 	mov    QWORD PTR [rip+0x1e5a],rdx        # 0x2a50
     bf6:	48 8b c2             	mov    rax,rdx
     bf9:	48 c1 ea 20          	shr    rdx,0x20
     bfd:	0f 30                	wrmsr
     bff:	0f 32                	rdmsr
     c01:	48 c1 e2 20          	shl    rdx,0x20
     c05:	48 0b c2             	or     rax,rdx
     c08:	48 89 05 51 1e 00 00 	mov    QWORD PTR [rip+0x1e51],rax        # 0x2a60
     c0f:	43 8b 44 08 50       	mov    eax,DWORD PTR [r8+r9*1+0x50]
     c14:	85 c0                	test   eax,eax
     c16:	74 31                	je     0xc49
     c18:	8b d0                	mov    edx,eax
     c1a:	8b cf                	mov    ecx,edi
     c1c:	48 b8 00 00 00 00 11 	movabs rax,0x8000031100000000
     c23:	03 00 80 
     c26:	48 0b d0             	or     rdx,rax
     c29:	48 89 15 20 1e 00 00 	mov    QWORD PTR [rip+0x1e20],rdx        # 0x2a50
     c30:	48 8b c2             	mov    rax,rdx
     c33:	48 c1 ea 20          	shr    rdx,0x20
     c37:	0f 30                	wrmsr
     c39:	0f 32                	rdmsr
     c3b:	48 c1 e2 20          	shl    rdx,0x20
     c3f:	48 0b c2             	or     rax,rdx
     c42:	48 89 05 17 1e 00 00 	mov    QWORD PTR [rip+0x1e17],rax        # 0x2a60
     c49:	48 8d 0d 60 18 00 00 	lea    rcx,[rip+0x1860]        # 0x24b0
     c50:	e8 7f 03 00 00       	call   0xfd4
     c55:	48 b8 01 00 00 00 15 	movabs rax,0x8000001500000001
     c5c:	00 00 80 
     c5f:	ba 15 00 00 80       	mov    edx,0x80000015
     c64:	48 89 05 e5 1d 00 00 	mov    QWORD PTR [rip+0x1de5],rax        # 0x2a50
     c6b:	8b cf                	mov    ecx,edi
     c6d:	b8 01 00 00 00       	mov    eax,0x1
     c72:	0f 30                	wrmsr
     c74:	0f 32                	rdmsr
     c76:	48 c1 e2 20          	shl    rdx,0x20
     c7a:	48 8d 0d 7f 18 00 00 	lea    rcx,[rip+0x187f]        # 0x2500
     c81:	48 0b c2             	or     rax,rdx
     c84:	48 89 05 d5 1d 00 00 	mov    QWORD PTR [rip+0x1dd5],rax        # 0x2a60
     c8b:	e8 44 03 00 00       	call   0xfd4
     c90:	48 b8 02 00 00 00 15 	movabs rax,0x8000001500000002
     c97:	00 00 80 
     c9a:	ba 15 00 00 80       	mov    edx,0x80000015
     c9f:	48 89 05 aa 1d 00 00 	mov    QWORD PTR [rip+0x1daa],rax        # 0x2a50
     ca6:	8b cf                	mov    ecx,edi
     ca8:	b8 02 00 00 00       	mov    eax,0x2
     cad:	0f 30                	wrmsr
     caf:	0f 32                	rdmsr
     cb1:	48 c1 e2 20          	shl    rdx,0x20
     cb5:	48 0b c2             	or     rax,rdx
     cb8:	48 89 05 a1 1d 00 00 	mov    QWORD PTR [rip+0x1da1],rax        # 0x2a60
     cbf:	48 83 c4 20          	add    rsp,0x20
     cc3:	5f                   	pop    rdi
     cc4:	c3                   	ret
     cc5:	cc                   	int3
     cc6:	cc                   	int3
     cc7:	cc                   	int3
     cc8:	48 8b c1             	mov    rax,rcx
     ccb:	48 3b ca             	cmp    rcx,rdx
     cce:	0f 84 a6 01 00 00    	je     0xe7a
     cd4:	48 0b c2             	or     rax,rdx
     cd7:	a8 07                	test   al,0x7
     cd9:	0f 85 ac 00 00 00    	jne    0xd8b
     cdf:	49 83 f8 08          	cmp    r8,0x8
     ce3:	0f 82 a2 00 00 00    	jb     0xd8b
     ce9:	48 3b d1             	cmp    rdx,rcx
     cec:	76 46                	jbe    0xd34
     cee:	4d 8b d8             	mov    r11,r8
     cf1:	4c 8b c9             	mov    r9,rcx
     cf4:	49 c1 eb 03          	shr    r11,0x3
     cf8:	4d 6b d3 f8          	imul   r10,r11,0xfffffffffffffff8
     cfc:	4d 03 d0             	add    r10,r8
     cff:	48 8b 02             	mov    rax,QWORD PTR [rdx]
     d02:	48 83 c2 08          	add    rdx,0x8
     d06:	49 89 01             	mov    QWORD PTR [r9],rax
     d09:	49 83 c1 08          	add    r9,0x8
     d0d:	49 83 eb 01          	sub    r11,0x1
     d11:	75 ec                	jne    0xcff
     d13:	4d 85 d2             	test   r10,r10
     d16:	0f 84 5b 01 00 00    	je     0xe77
     d1c:	49 2b d1             	sub    rdx,r9
     d1f:	42 8a 04 0a          	mov    al,BYTE PTR [rdx+r9*1]
     d23:	41 88 01             	mov    BYTE PTR [r9],al
     d26:	49 ff c1             	inc    r9
     d29:	49 83 ea 01          	sub    r10,0x1
     d2d:	75 f0                	jne    0xd1f
     d2f:	e9 43 01 00 00       	jmp    0xe77
     d34:	0f 83 3d 01 00 00    	jae    0xe77
     d3a:	4e 8d 14 02          	lea    r10,[rdx+r8*1]
     d3e:	49 8b d0             	mov    rdx,r8
     d41:	4e 8d 0c 01          	lea    r9,[rcx+r8*1]
     d45:	83 e2 07             	and    edx,0x7
     d48:	74 15                	je     0xd5f
     d4a:	4c 2b c2             	sub    r8,rdx
     d4d:	49 ff ca             	dec    r10
     d50:	49 ff c9             	dec    r9
     d53:	41 8a 02             	mov    al,BYTE PTR [r10]
     d56:	41 88 01             	mov    BYTE PTR [r9],al
     d59:	48 83 ea 01          	sub    rdx,0x1
     d5d:	75 ee                	jne    0xd4d
     d5f:	4d 85 c0             	test   r8,r8
     d62:	0f 84 0f 01 00 00    	je     0xe77
     d68:	49 ff c8             	dec    r8
     d6b:	49 c1 e8 03          	shr    r8,0x3
     d6f:	49 ff c0             	inc    r8
     d72:	4d 8d 52 f8          	lea    r10,[r10-0x8]
     d76:	49 8b 02             	mov    rax,QWORD PTR [r10]
     d79:	4d 8d 49 f8          	lea    r9,[r9-0x8]
     d7d:	49 89 01             	mov    QWORD PTR [r9],rax
     d80:	49 83 e8 01          	sub    r8,0x1
     d84:	75 ec                	jne    0xd72
     d86:	e9 ec 00 00 00       	jmp    0xe77
     d8b:	a8 03                	test   al,0x3
     d8d:	0f 85 a4 00 00 00    	jne    0xe37
     d93:	49 83 f8 04          	cmp    r8,0x4
     d97:	0f 82 9a 00 00 00    	jb     0xe37
     d9d:	48 3b d1             	cmp    rdx,rcx
     da0:	76 45                	jbe    0xde7
     da2:	4d 8b d8             	mov    r11,r8
     da5:	4c 8b c9             	mov    r9,rcx
     da8:	49 c1 eb 02          	shr    r11,0x2
     dac:	4d 6b d3 fc          	imul   r10,r11,0xfffffffffffffffc
     db0:	4d 03 d0             	add    r10,r8
     db3:	8b 02                	mov    eax,DWORD PTR [rdx]
     db5:	48 83 c2 04          	add    rdx,0x4
     db9:	41 89 01             	mov    DWORD PTR [r9],eax
     dbc:	49 83 c1 04          	add    r9,0x4
     dc0:	49 83 eb 01          	sub    r11,0x1
     dc4:	75 ed                	jne    0xdb3
     dc6:	4d 85 d2             	test   r10,r10
     dc9:	0f 84 a8 00 00 00    	je     0xe77
     dcf:	49 2b d1             	sub    rdx,r9
     dd2:	42 8a 04 0a          	mov    al,BYTE PTR [rdx+r9*1]
     dd6:	41 88 01             	mov    BYTE PTR [r9],al
     dd9:	49 ff c1             	inc    r9
     ddc:	49 83 ea 01          	sub    r10,0x1
     de0:	75 f0                	jne    0xdd2
     de2:	e9 90 00 00 00       	jmp    0xe77
     de7:	0f 83 8a 00 00 00    	jae    0xe77
     ded:	4e 8d 14 02          	lea    r10,[rdx+r8*1]
     df1:	49 8b d0             	mov    rdx,r8
     df4:	4e 8d 0c 01          	lea    r9,[rcx+r8*1]
     df8:	83 e2 03             	and    edx,0x3
     dfb:	74 15                	je     0xe12
     dfd:	4c 2b c2             	sub    r8,rdx
     e00:	49 ff ca             	dec    r10
     e03:	49 ff c9             	dec    r9
     e06:	41 8a 02             	mov    al,BYTE PTR [r10]
     e09:	41 88 01             	mov    BYTE PTR [r9],al
     e0c:	48 83 ea 01          	sub    rdx,0x1
     e10:	75 ee                	jne    0xe00
     e12:	4d 85 c0             	test   r8,r8
     e15:	74 60                	je     0xe77
     e17:	49 ff c8             	dec    r8
     e1a:	49 c1 e8 02          	shr    r8,0x2
     e1e:	49 ff c0             	inc    r8
     e21:	4d 8d 52 fc          	lea    r10,[r10-0x4]
     e25:	41 8b 02             	mov    eax,DWORD PTR [r10]
     e28:	4d 8d 49 fc          	lea    r9,[r9-0x4]
     e2c:	41 89 01             	mov    DWORD PTR [r9],eax
     e2f:	49 83 e8 01          	sub    r8,0x1
     e33:	75 ec                	jne    0xe21
     e35:	eb 40                	jmp    0xe77
     e37:	48 3b d1             	cmp    rdx,rcx
     e3a:	76 18                	jbe    0xe54
     e3c:	4c 8b c9             	mov    r9,rcx
     e3f:	48 2b d1             	sub    rdx,rcx
     e42:	42 8a 04 0a          	mov    al,BYTE PTR [rdx+r9*1]
     e46:	41 88 01             	mov    BYTE PTR [r9],al
     e49:	49 ff c1             	inc    r9
     e4c:	49 83 e8 01          	sub    r8,0x1
     e50:	75 f0                	jne    0xe42
     e52:	eb 23                	jmp    0xe77
     e54:	73 21                	jae    0xe77
     e56:	4d 8d 48 ff          	lea    r9,[r8-0x1]
     e5a:	4c 03 c9             	add    r9,rcx
     e5d:	4d 8b c1             	mov    r8,r9
     e60:	4c 2b c1             	sub    r8,rcx
     e63:	49 ff c0             	inc    r8
     e66:	42 8a 44 02 ff       	mov    al,BYTE PTR [rdx+r8*1-0x1]
     e6b:	41 88 01             	mov    BYTE PTR [r9],al
     e6e:	49 ff c9             	dec    r9
     e71:	49 83 e8 01          	sub    r8,0x1
     e75:	75 ef                	jne    0xe66
     e77:	48 8b c1             	mov    rax,rcx
     e7a:	c3                   	ret
     e7b:	cc                   	int3
     e7c:	45 33 d2             	xor    r10d,r10d
     e7f:	f6 c1 07             	test   cl,0x7
     e82:	75 26                	jne    0xeaa
     e84:	48 83 fa 08          	cmp    rdx,0x8
     e88:	72 20                	jb     0xeaa
     e8a:	4c 8b ca             	mov    r9,rdx
     e8d:	4c 8b c1             	mov    r8,rcx
     e90:	49 c1 e9 03          	shr    r9,0x3
     e94:	49 6b c1 f8          	imul   rax,r9,0xfffffffffffffff8
     e98:	48 03 d0             	add    rdx,rax
     e9b:	4d 89 10             	mov    QWORD PTR [r8],r10
     e9e:	49 83 c0 08          	add    r8,0x8
     ea2:	49 83 e9 01          	sub    r9,0x1
     ea6:	75 f3                	jne    0xe9b
     ea8:	eb 2e                	jmp    0xed8
     eaa:	f6 c1 03             	test   cl,0x3
     ead:	75 26                	jne    0xed5
     eaf:	48 83 fa 04          	cmp    rdx,0x4
     eb3:	72 20                	jb     0xed5
     eb5:	4c 8b ca             	mov    r9,rdx
     eb8:	4c 8b c1             	mov    r8,rcx
     ebb:	49 c1 e9 02          	shr    r9,0x2
     ebf:	49 6b c1 fc          	imul   rax,r9,0xfffffffffffffffc
     ec3:	48 03 d0             	add    rdx,rax
     ec6:	45 89 10             	mov    DWORD PTR [r8],r10d
     ec9:	49 83 c0 04          	add    r8,0x4
     ecd:	49 83 e9 01          	sub    r9,0x1
     ed1:	75 f3                	jne    0xec6
     ed3:	eb 03                	jmp    0xed8
     ed5:	4c 8b c1             	mov    r8,rcx
     ed8:	48 85 d2             	test   rdx,rdx
     edb:	74 0c                	je     0xee9
     edd:	45 88 10             	mov    BYTE PTR [r8],r10b
     ee0:	49 ff c0             	inc    r8
     ee3:	48 83 ea 01          	sub    rdx,0x1
     ee7:	75 f4                	jne    0xedd
     ee9:	48 8b c1             	mov    rax,rcx
     eec:	c3                   	ret
     eed:	cc                   	int3
     eee:	cc                   	int3
     eef:	cc                   	int3
     ef0:	33 d2                	xor    edx,edx
     ef2:	48 85 c9             	test   rcx,rcx
     ef5:	74 1f                	je     0xf16
     ef7:	8b c2                	mov    eax,edx
     ef9:	66 39 11             	cmp    WORD PTR [rcx],dx
     efc:	74 1a                	je     0xf18
     efe:	48 3d 40 42 0f 00    	cmp    rax,0xf4240
     f04:	73 0a                	jae    0xf10
     f06:	48 ff c0             	inc    rax
     f09:	66 39 14 41          	cmp    WORD PTR [rcx+rax*2],dx
     f0d:	75 ef                	jne    0xefe
     f0f:	c3                   	ret
     f10:	b8 41 42 0f 00       	mov    eax,0xf4241
     f15:	c3                   	ret
     f16:	33 c0                	xor    eax,eax
     f18:	c3                   	ret
     f19:	cc                   	int3
     f1a:	cc                   	int3
     f1b:	cc                   	int3
     f1c:	48 83 ec 28          	sub    rsp,0x28
     f20:	48 8b 05 11 1b 00 00 	mov    rax,QWORD PTR [rip+0x1b11]        # 0x2a38
     f27:	4c 8d 44 24 40       	lea    r8,[rsp+0x40]
     f2c:	b9 04 00 00 00       	mov    ecx,0x4
     f31:	ff 50 40             	call   QWORD PTR [rax+0x40]
     f34:	48 8b 4c 24 40       	mov    rcx,QWORD PTR [rsp+0x40]
     f39:	33 d2                	xor    edx,edx
     f3b:	48 85 c0             	test   rax,rax
     f3e:	48 0f 48 ca          	cmovs  rcx,rdx
     f42:	48 8b c1             	mov    rax,rcx
     f45:	48 83 c4 28          	add    rsp,0x28
     f49:	c3                   	ret
     f4a:	cc                   	int3
     f4b:	cc                   	int3
     f4c:	48 89 5c 24 08       	mov    QWORD PTR [rsp+0x8],rbx
     f51:	48 89 6c 24 10       	mov    QWORD PTR [rsp+0x10],rbp
     f56:	48 89 74 24 18       	mov    QWORD PTR [rsp+0x18],rsi
     f5b:	57                   	push   rdi
     f5c:	48 83 ec 30          	sub    rsp,0x30
     f60:	48 8b ea             	mov    rbp,rdx
     f63:	49 8b f8             	mov    rdi,r8
     f66:	ba 82 02 00 00       	mov    edx,0x282
     f6b:	48 8b d9             	mov    rbx,rcx
     f6e:	e8 a9 ff ff ff       	call   0xf1c
     f73:	ba 41 01 00 00       	mov    edx,0x141
     f78:	48 89 7c 24 20       	mov    QWORD PTR [rsp+0x20],rdi
     f7d:	4c 8b cb             	mov    r9,rbx
     f80:	48 8b c8             	mov    rcx,rax
     f83:	48 8b f0             	mov    rsi,rax
     f86:	44 8d 42 ff          	lea    r8d,[rdx-0x1]
     f8a:	e8 a9 00 00 00       	call   0x1038
     f8f:	33 ff                	xor    edi,edi
     f91:	48 8b d8             	mov    rbx,rax
     f94:	48 85 ed             	test   rbp,rbp
     f97:	74 15                	je     0xfae
     f99:	48 85 c0             	test   rax,rax
     f9c:	74 10                	je     0xfae
     f9e:	48 8b d6             	mov    rdx,rsi
     fa1:	48 8b cd             	mov    rcx,rbp
     fa4:	ff 55 08             	call   QWORD PTR [rbp+0x8]
     fa7:	48 85 c0             	test   rax,rax
     faa:	48 0f 48 df          	cmovs  rbx,rdi
     fae:	48 8b 05 83 1a 00 00 	mov    rax,QWORD PTR [rip+0x1a83]        # 0x2a38
     fb5:	48 8b ce             	mov    rcx,rsi
     fb8:	ff 50 48             	call   QWORD PTR [rax+0x48]
     fbb:	48 8b 6c 24 48       	mov    rbp,QWORD PTR [rsp+0x48]
     fc0:	48 8b c3             	mov    rax,rbx
     fc3:	48 8b 5c 24 40       	mov    rbx,QWORD PTR [rsp+0x40]
     fc8:	48 8b 74 24 50       	mov    rsi,QWORD PTR [rsp+0x50]
     fcd:	48 83 c4 30          	add    rsp,0x30
     fd1:	5f                   	pop    rdi
     fd2:	c3                   	ret
     fd3:	cc                   	int3
     fd4:	48 8b c4             	mov    rax,rsp
     fd7:	48 89 48 08          	mov    QWORD PTR [rax+0x8],rcx
     fdb:	48 89 50 10          	mov    QWORD PTR [rax+0x10],rdx
     fdf:	4c 89 40 18          	mov    QWORD PTR [rax+0x18],r8
     fe3:	4c 89 48 20          	mov    QWORD PTR [rax+0x20],r9
     fe7:	48 83 ec 28          	sub    rsp,0x28
     feb:	48 8b 15 3e 1a 00 00 	mov    rdx,QWORD PTR [rip+0x1a3e]        # 0x2a30
     ff2:	4c 8d 40 10          	lea    r8,[rax+0x10]
     ff6:	48 8b 52 40          	mov    rdx,QWORD PTR [rdx+0x40]
     ffa:	e8 4d ff ff ff       	call   0xf4c
     fff:	48 83 c4 28          	add    rsp,0x28
    1003:	c3                   	ret
    1004:	45 33 d2             	xor    r10d,r10d
    1007:	4d 85 c0             	test   r8,r8
    100a:	7e 27                	jle    0x1033
    100c:	48 3b ca             	cmp    rcx,rdx
    100f:	73 22                	jae    0x1033
    1011:	48 83 7c 24 28 01    	cmp    QWORD PTR [rsp+0x28],0x1
    1017:	44 88 09             	mov    BYTE PTR [rcx],r9b
    101a:	74 0a                	je     0x1026
    101c:	49 8b c1             	mov    rax,r9
    101f:	48 c1 e8 08          	shr    rax,0x8
    1023:	88 41 01             	mov    BYTE PTR [rcx+0x1],al
    1026:	48 03 4c 24 28       	add    rcx,QWORD PTR [rsp+0x28]
    102b:	49 ff c2             	inc    r10
    102e:	4d 3b d0             	cmp    r10,r8
    1031:	7c d9                	jl     0x100c
    1033:	48 8b c1             	mov    rax,rcx
    1036:	c3                   	ret
    1037:	cc                   	int3
    1038:	48 89 5c 24 08       	mov    QWORD PTR [rsp+0x8],rbx
    103d:	4c 89 4c 24 20       	mov    QWORD PTR [rsp+0x20],r9
    1042:	55                   	push   rbp
    1043:	56                   	push   rsi
    1044:	57                   	push   rdi
    1045:	41 54                	push   r12
    1047:	41 55                	push   r13
    1049:	41 56                	push   r14
    104b:	41 57                	push   r15
    104d:	48 8d 6c 24 e0       	lea    rbp,[rsp-0x20]
    1052:	48 81 ec 20 01 00 00 	sub    rsp,0x120
    1059:	45 33 db             	xor    r11d,r11d
    105c:	4d 8b e9             	mov    r13,r9
    105f:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    1063:	4d 8b f0             	mov    r14,r8
    1066:	4c 8b d2             	mov    r10,rdx
    1069:	4c 8b e1             	mov    r12,rcx
    106c:	48 85 d2             	test   rdx,rdx
    106f:	74 15                	je     0x1086
    1071:	41 81 e0 00 20 00 00 	and    r8d,0x2000
    1078:	75 15                	jne    0x108f
    107a:	48 85 c9             	test   rcx,rcx
    107d:	75 10                	jne    0x108f
    107f:	33 c0                	xor    eax,eax
    1081:	e9 f9 0c 00 00       	jmp    0x1d7f
    1086:	41 81 e0 00 20 00 00 	and    r8d,0x2000
    108d:	74 05                	je     0x1094
    108f:	4d 85 ed             	test   r13,r13
    1092:	74 eb                	je     0x107f
    1094:	be 01 00 00 00       	mov    esi,0x1
    1099:	41 b9 40 42 0f 00    	mov    r9d,0xf4240
    109f:	8d 5e 01             	lea    ebx,[rsi+0x1]
    10a2:	41 f6 c6 40          	test   r14b,0x40
    10a6:	74 09                	je     0x10b1
    10a8:	4d 3b d1             	cmp    r10,r9
    10ab:	77 d2                	ja     0x107f
    10ad:	8b fb                	mov    edi,ebx
    10af:	eb 07                	jmp    0x10b8
    10b1:	4d 3b d1             	cmp    r10,r9
    10b4:	77 c9                	ja     0x107f
    10b6:	8b fe                	mov    edi,esi
    10b8:	89 7d 98             	mov    DWORD PTR [rbp-0x68],edi
    10bb:	49 0f ba e6 08       	bt     r14,0x8
    10c0:	73 17                	jae    0x10d9
    10c2:	49 8b cd             	mov    rcx,r13
    10c5:	e8 26 fe ff ff       	call   0xef0
    10ca:	49 3b c1             	cmp    rax,r9
    10cd:	77 b0                	ja     0x107f
    10cf:	4c 8b fb             	mov    r15,rbx
    10d2:	ba ff ff 00 00       	mov    edx,0xffff
    10d7:	eb 28                	jmp    0x1101
    10d9:	33 c0                	xor    eax,eax
    10db:	4d 85 ed             	test   r13,r13
    10de:	74 14                	je     0x10f4
    10e0:	41 38 45 00          	cmp    BYTE PTR [r13+0x0],al
    10e4:	74 0e                	je     0x10f4
    10e6:	49 3b c1             	cmp    rax,r9
    10e9:	73 94                	jae    0x107f
    10eb:	48 03 c6             	add    rax,rsi
    10ee:	46 38 1c 28          	cmp    BYTE PTR [rax+r13*1],r11b
    10f2:	75 f2                	jne    0x10e6
    10f4:	49 3b c1             	cmp    rax,r9
    10f7:	77 86                	ja     0x107f
    10f9:	4c 8b fe             	mov    r15,rsi
    10fc:	ba ff 00 00 00       	mov    edx,0xff
    1101:	48 89 55 c8          	mov    QWORD PTR [rbp-0x38],rdx
    1105:	4c 89 7d e0          	mov    QWORD PTR [rbp-0x20],r15
    1109:	4d 85 c0             	test   r8,r8
    110c:	74 0e                	je     0x111c
    110e:	49 8b c2             	mov    rax,r10
    1111:	48 f7 d8             	neg    rax
    1114:	48 1b c9             	sbb    rcx,rcx
    1117:	4c 23 e1             	and    r12,rcx
    111a:	eb 09                	jmp    0x1125
    111c:	4d 85 d2             	test   r10,r10
    111f:	0f 84 5a ff ff ff    	je     0x107f
    1125:	33 db                	xor    ebx,ebx
    1127:	45 33 c9             	xor    r9d,r9d
    112a:	48 21 5d e8          	and    QWORD PTR [rbp-0x18],rbx
    112e:	48 89 5d 88          	mov    QWORD PTR [rbp-0x78],rbx
    1132:	4c 89 4d 90          	mov    QWORD PTR [rbp-0x70],r9
    1136:	4d 85 e4             	test   r12,r12
    1139:	74 15                	je     0x1150
    113b:	4d 8d 4a ff          	lea    r9,[r10-0x1]
    113f:	8b c7                	mov    eax,edi
    1141:	4c 0f af c8          	imul   r9,rax
    1145:	4c 89 65 e8          	mov    QWORD PTR [rbp-0x18],r12
    1149:	4d 03 cc             	add    r9,r12
    114c:	4c 89 4d 90          	mov    QWORD PTR [rbp-0x70],r9
    1150:	4c 3b fe             	cmp    r15,rsi
    1153:	75 04                	jne    0x1159
    1155:	33 c0                	xor    eax,eax
    1157:	eb 08                	jmp    0x1161
    1159:	41 0f be 45 01       	movsx  eax,BYTE PTR [r13+0x1]
    115e:	c1 e0 08             	shl    eax,0x8
    1161:	41 0f b6 4d 00       	movzx  ecx,BYTE PTR [r13+0x0]
    1166:	48 98                	cdqe
    1168:	48 0b c8             	or     rcx,rax
    116b:	48 23 ca             	and    rcx,rdx
    116e:	e9 bf 0b 00 00       	jmp    0x1d32
    1173:	49 8b d5             	mov    rdx,r13
    1176:	4d 8b c5             	mov    r8,r13
    1179:	4d 85 e4             	test   r12,r12
    117c:	74 09                	je     0x1187
    117e:	4d 3b e1             	cmp    r12,r9
    1181:	0f 83 b5 0b 00 00    	jae    0x1d3c
    1187:	48 83 65 c0 00       	and    QWORD PTR [rbp-0x40],0x0
    118c:	45 33 d2             	xor    r10d,r10d
    118f:	4c 21 55 d0          	and    QWORD PTR [rbp-0x30],r10
    1193:	45 32 c9             	xor    r9b,r9b
    1196:	41 81 e6 40 21 00 00 	and    r14d,0x2140
    119d:	48 89 75 a8          	mov    QWORD PTR [rbp-0x58],rsi
    11a1:	40 32 ff             	xor    dil,dil
    11a4:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    11a8:	44 89 4d 80          	mov    DWORD PTR [rbp-0x80],r9d
    11ac:	44 88 4d 68          	mov    BYTE PTR [rbp+0x68],r9b
    11b0:	40 88 bd 88 00 00 00 	mov    BYTE PTR [rbp+0x88],dil
    11b7:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
    11bb:	48 83 f9 0a          	cmp    rcx,0xa
    11bf:	0f 84 8a 07 00 00    	je     0x194f
    11c5:	48 83 f9 0d          	cmp    rcx,0xd
    11c9:	0f 84 43 07 00 00    	je     0x1912
    11cf:	48 83 f9 25          	cmp    rcx,0x25
    11d3:	74 12                	je     0x11e7
    11d5:	48 8d 5d b8          	lea    rbx,[rbp-0x48]
    11d9:	49 0f ba ee 0a       	bts    r14,0xa
    11de:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    11e2:	e9 a3 07 00 00       	jmp    0x198a
    11e7:	4c 8b 8d 80 00 00 00 	mov    r9,QWORD PTR [rbp+0x80]
    11ee:	41 b8 00 08 00 00    	mov    r8d,0x800
    11f4:	48 8b 5d c8          	mov    rbx,QWORD PTR [rbp-0x38]
    11f8:	49 8b d5             	mov    rdx,r13
    11fb:	4d 03 ef             	add    r13,r15
    11fe:	4c 89 6d 78          	mov    QWORD PTR [rbp+0x78],r13
    1202:	49 83 ff 01          	cmp    r15,0x1
    1206:	75 04                	jne    0x120c
    1208:	33 c0                	xor    eax,eax
    120a:	eb 08                	jmp    0x1214
    120c:	41 0f be 45 01       	movsx  eax,BYTE PTR [r13+0x1]
    1211:	c1 e0 08             	shl    eax,0x8
    1214:	41 0f b6 4d 00       	movzx  ecx,BYTE PTR [r13+0x0]
    1219:	48 98                	cdqe
    121b:	48 0b c8             	or     rcx,rax
    121e:	48 23 cb             	and    rcx,rbx
    1221:	48 89 4d b8          	mov    QWORD PTR [rbp-0x48],rcx
    1225:	48 83 f9 2d          	cmp    rcx,0x2d
    1229:	0f 87 b6 00 00 00    	ja     0x12e5
    122f:	0f 84 a7 00 00 00    	je     0x12dc
    1235:	48 8b c1             	mov    rax,rcx
    1238:	48 85 c9             	test   rcx,rcx
    123b:	0f 84 63 01 00 00    	je     0x13a4
    1241:	48 83 e8 20          	sub    rax,0x20
    1245:	0f 84 88 00 00 00    	je     0x12d3
    124b:	48 83 e8 0a          	sub    rax,0xa
    124f:	74 22                	je     0x1273
    1251:	48 83 e8 01          	sub    rax,0x1
    1255:	74 13                	je     0x126a
    1257:	48 83 f8 01          	cmp    rax,0x1
    125b:	0f 85 50 01 00 00    	jne    0x13b1
    1261:	49 83 ce 08          	or     r14,0x8
    1265:	e9 31 01 00 00       	jmp    0x139b
    126a:	49 83 ce 02          	or     r14,0x2
    126e:	e9 28 01 00 00       	jmp    0x139b
    1273:	4d 85 f0             	test   r8,r14
    1276:	75 32                	jne    0x12aa
    1278:	49 0f ba ee 09       	bts    r14,0x9
    127d:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    1281:	4d 85 db             	test   r11,r11
    1284:	75 10                	jne    0x1296
    1286:	49 8b 01             	mov    rax,QWORD PTR [r9]
    1289:	49 83 c1 08          	add    r9,0x8
    128d:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    1294:	eb 0b                	jmp    0x12a1
    1296:	49 8b 03             	mov    rax,QWORD PTR [r11]
    1299:	49 83 c3 08          	add    r11,0x8
    129d:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    12a1:	48 89 45 c0          	mov    QWORD PTR [rbp-0x40],rax
    12a5:	e9 4e ff ff ff       	jmp    0x11f8
    12aa:	4d 85 db             	test   r11,r11
    12ad:	75 10                	jne    0x12bf
    12af:	49 8b 31             	mov    rsi,QWORD PTR [r9]
    12b2:	49 83 c1 08          	add    r9,0x8
    12b6:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    12bd:	eb 0b                	jmp    0x12ca
    12bf:	49 8b 33             	mov    rsi,QWORD PTR [r11]
    12c2:	49 83 c3 08          	add    r11,0x8
    12c6:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    12ca:	48 89 75 a8          	mov    QWORD PTR [rbp-0x58],rsi
    12ce:	e9 25 ff ff ff       	jmp    0x11f8
    12d3:	49 83 ce 04          	or     r14,0x4
    12d7:	e9 bf 00 00 00       	jmp    0x139b
    12dc:	49 83 ce 01          	or     r14,0x1
    12e0:	e9 b6 00 00 00       	jmp    0x139b
    12e5:	48 83 f9 2e          	cmp    rcx,0x2e
    12e9:	0f 84 a9 00 00 00    	je     0x1398
    12ef:	48 83 f9 30          	cmp    rcx,0x30
    12f3:	74 25                	je     0x131a
    12f5:	0f 86 b6 00 00 00    	jbe    0x13b1
    12fb:	48 83 f9 39          	cmp    rcx,0x39
    12ff:	76 26                	jbe    0x1327
    1301:	48 8d 41 b4          	lea    rax,[rcx-0x4c]
    1305:	48 a9 df ff ff ff    	test   rax,0xffffffffffffffdf
    130b:	0f 85 a0 00 00 00    	jne    0x13b1
    1311:	49 83 ce 10          	or     r14,0x10
    1315:	e9 81 00 00 00       	jmp    0x139b
    131a:	4d 85 f0             	test   r8,r14
    131d:	75 08                	jne    0x1327
    131f:	49 83 ce 20          	or     r14,0x20
    1323:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    1327:	45 33 d2             	xor    r10d,r10d
    132a:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
    132e:	48 83 f9 30          	cmp    rcx,0x30
    1332:	72 3e                	jb     0x1372
    1334:	48 83 f9 39          	cmp    rcx,0x39
    1338:	77 34                	ja     0x136e
    133a:	4f 8d 14 92          	lea    r10,[r10+r10*4]
    133e:	4d 03 ef             	add    r13,r15
    1341:	4d 8d 52 e8          	lea    r10,[r10-0x18]
    1345:	4e 8d 14 51          	lea    r10,[rcx+r10*2]
    1349:	49 83 ff 01          	cmp    r15,0x1
    134d:	75 04                	jne    0x1353
    134f:	33 c0                	xor    eax,eax
    1351:	eb 08                	jmp    0x135b
    1353:	41 0f be 45 01       	movsx  eax,BYTE PTR [r13+0x1]
    1358:	c1 e0 08             	shl    eax,0x8
    135b:	41 0f b6 4d 00       	movzx  ecx,BYTE PTR [r13+0x0]
    1360:	48 98                	cdqe
    1362:	48 0b c8             	or     rcx,rax
    1365:	48 23 cb             	and    rcx,rbx
    1368:	48 83 f9 30          	cmp    rcx,0x30
    136c:	73 c6                	jae    0x1334
    136e:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
    1372:	4d 2b ef             	sub    r13,r15
    1375:	4d 85 f0             	test   r8,r14
    1378:	75 12                	jne    0x138c
    137a:	49 0f ba ee 09       	bts    r14,0x9
    137f:	4c 89 55 c0          	mov    QWORD PTR [rbp-0x40],r10
    1383:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    1387:	e9 6c fe ff ff       	jmp    0x11f8
    138c:	49 8b f2             	mov    rsi,r10
    138f:	4c 89 55 a8          	mov    QWORD PTR [rbp-0x58],r10
    1393:	e9 60 fe ff ff       	jmp    0x11f8
    1398:	4d 0b f0             	or     r14,r8
    139b:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    139f:	e9 54 fe ff ff       	jmp    0x11f8
    13a4:	33 f6                	xor    esi,esi
    13a6:	48 89 55 78          	mov    QWORD PTR [rbp+0x78],rdx
    13aa:	48 89 75 a8          	mov    QWORD PTR [rbp-0x58],rsi
    13ae:	4c 8b ea             	mov    r13,rdx
    13b1:	49 8b d5             	mov    rdx,r13
    13b4:	4d 8b c5             	mov    r8,r13
    13b7:	48 83 f9 67          	cmp    rcx,0x67
    13bb:	0f 87 cb 01 00 00    	ja     0x158c
    13c1:	0f 84 00 01 00 00    	je     0x14c7
    13c7:	48 83 e9 0a          	sub    rcx,0xa
    13cb:	0f 84 ad 00 00 00    	je     0x147e
    13d1:	48 83 e9 03          	sub    rcx,0x3
    13d5:	74 62                	je     0x1439
    13d7:	48 83 e9 46          	sub    rcx,0x46
    13db:	0f 84 6c 02 00 00    	je     0x164d
    13e1:	48 83 e9 05          	sub    rcx,0x5
    13e5:	0f 84 55 03 00 00    	je     0x1740
    13eb:	48 83 e9 09          	sub    rcx,0x9
    13ef:	0f 84 61 02 00 00    	je     0x1656
    13f5:	48 83 e9 02          	sub    rcx,0x2
    13f9:	74 0f                	je     0x140a
    13fb:	48 83 f9 01          	cmp    rcx,0x1
    13ff:	0f 84 52 03 00 00    	je     0x1757
    1405:	e9 cb fd ff ff       	jmp    0x11d5
    140a:	4d 85 db             	test   r11,r11
    140d:	75 11                	jne    0x1420
    140f:	41 0f b7 01          	movzx  eax,WORD PTR [r9]
    1413:	49 83 c1 08          	add    r9,0x8
    1417:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    141e:	eb 0c                	jmp    0x142c
    1420:	41 0f b7 03          	movzx  eax,WORD PTR [r11]
    1424:	49 83 c3 08          	add    r11,0x8
    1428:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    142c:	48 89 45 d8          	mov    QWORD PTR [rbp-0x28],rax
    1430:	48 8d 5d d8          	lea    rbx,[rbp-0x28]
    1434:	e9 a0 fd ff ff       	jmp    0x11d9
    1439:	4d 03 ef             	add    r13,r15
    143c:	4c 89 6d 78          	mov    QWORD PTR [rbp+0x78],r13
    1440:	49 83 ff 01          	cmp    r15,0x1
    1444:	75 04                	jne    0x144a
    1446:	33 c0                	xor    eax,eax
    1448:	eb 08                	jmp    0x1452
    144a:	41 0f be 45 01       	movsx  eax,BYTE PTR [r13+0x1]
    144f:	c1 e0 08             	shl    eax,0x8
    1452:	48 63 c8             	movsxd rcx,eax
    1455:	41 0f b6 45 00       	movzx  eax,BYTE PTR [r13+0x0]
    145a:	48 0b c8             	or     rcx,rax
    145d:	48 23 cb             	and    rcx,rbx
    1460:	44 8b 5d 80          	mov    r11d,DWORD PTR [rbp-0x80]
    1464:	48 89 4d b8          	mov    QWORD PTR [rbp-0x48],rcx
    1468:	48 83 f9 0a          	cmp    rcx,0xa
    146c:	0f 85 cd 04 00 00    	jne    0x193f
    1472:	48 8d 1d 3b 14 00 00 	lea    rbx,[rip+0x143b]        # 0x28b4
    1479:	e9 10 05 00 00       	jmp    0x198e
    147e:	4d 03 ef             	add    r13,r15
    1481:	48 8d 1d 2c 14 00 00 	lea    rbx,[rip+0x142c]        # 0x28b4
    1488:	4c 89 6d 78          	mov    QWORD PTR [rbp+0x78],r13
    148c:	49 83 ff 01          	cmp    r15,0x1
    1490:	75 04                	jne    0x1496
    1492:	33 c0                	xor    eax,eax
    1494:	eb 08                	jmp    0x149e
    1496:	41 0f be 45 01       	movsx  eax,BYTE PTR [r13+0x1]
    149b:	c1 e0 08             	shl    eax,0x8
    149e:	48 63 c8             	movsxd rcx,eax
    14a1:	41 0f b6 45 00       	movzx  eax,BYTE PTR [r13+0x0]
    14a6:	48 0b c8             	or     rcx,rax
    14a9:	48 23 4d c8          	and    rcx,QWORD PTR [rbp-0x38]
    14ad:	48 89 4d b8          	mov    QWORD PTR [rbp-0x48],rcx
    14b1:	48 83 f9 0d          	cmp    rcx,0xd
    14b5:	0f 84 cf 04 00 00    	je     0x198a
    14bb:	4c 8b ea             	mov    r13,rdx
    14be:	48 89 55 78          	mov    QWORD PTR [rbp+0x78],rdx
    14c2:	e9 c3 04 00 00       	jmp    0x198a
    14c7:	4d 85 db             	test   r11,r11
    14ca:	75 10                	jne    0x14dc
    14cc:	4d 8b 39             	mov    r15,QWORD PTR [r9]
    14cf:	49 83 c1 08          	add    r9,0x8
    14d3:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    14da:	eb 0b                	jmp    0x14e7
    14dc:	4d 8b 3b             	mov    r15,QWORD PTR [r11]
    14df:	49 83 c3 08          	add    r11,0x8
    14e3:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    14e7:	4d 85 ff             	test   r15,r15
    14ea:	75 0c                	jne    0x14f8
    14ec:	48 8d 1d 45 13 00 00 	lea    rbx,[rip+0x1345]        # 0x2838
    14f3:	e9 92 04 00 00       	jmp    0x198a
    14f8:	41 0f b6 47 0f       	movzx  eax,BYTE PTR [r15+0xf]
    14fd:	41 0f b6 4f 0e       	movzx  ecx,BYTE PTR [r15+0xe]
    1502:	41 0f b6 57 0d       	movzx  edx,BYTE PTR [r15+0xd]
    1507:	45 0f b6 47 0c       	movzx  r8d,BYTE PTR [r15+0xc]
    150c:	45 0f b6 4f 0b       	movzx  r9d,BYTE PTR [r15+0xb]
    1511:	45 0f b6 57 0a       	movzx  r10d,BYTE PTR [r15+0xa]
    1516:	45 0f b6 5f 09       	movzx  r11d,BYTE PTR [r15+0x9]
    151b:	41 0f b6 5f 08       	movzx  ebx,BYTE PTR [r15+0x8]
    1520:	41 0f b7 7f 06       	movzx  edi,WORD PTR [r15+0x6]
    1525:	41 0f b7 77 04       	movzx  esi,WORD PTR [r15+0x4]
    152a:	89 44 24 70          	mov    DWORD PTR [rsp+0x70],eax
    152e:	41 8b 07             	mov    eax,DWORD PTR [r15]
    1531:	89 4c 24 68          	mov    DWORD PTR [rsp+0x68],ecx
    1535:	48 8d 4d f0          	lea    rcx,[rbp-0x10]
    1539:	89 54 24 60          	mov    DWORD PTR [rsp+0x60],edx
    153d:	44 89 44 24 58       	mov    DWORD PTR [rsp+0x58],r8d
    1542:	45 33 c0             	xor    r8d,r8d
    1545:	44 89 4c 24 50       	mov    DWORD PTR [rsp+0x50],r9d
    154a:	4c 8d 0d f7 12 00 00 	lea    r9,[rip+0x12f7]        # 0x2848
    1551:	44 89 54 24 48       	mov    DWORD PTR [rsp+0x48],r10d
    1556:	44 89 5c 24 40       	mov    DWORD PTR [rsp+0x40],r11d
    155b:	89 5c 24 38          	mov    DWORD PTR [rsp+0x38],ebx
    155f:	41 8d 50 26          	lea    edx,[r8+0x26]
    1563:	89 7c 24 30          	mov    DWORD PTR [rsp+0x30],edi
    1567:	89 74 24 28          	mov    DWORD PTR [rsp+0x28],esi
    156b:	89 44 24 20          	mov    DWORD PTR [rsp+0x20],eax
    156f:	e8 28 08 00 00       	call   0x1d9c
    1574:	4c 8b 55 a0          	mov    r10,QWORD PTR [rbp-0x60]
    1578:	48 8d 5d f0          	lea    rbx,[rbp-0x10]
    157c:	40 8a bd 88 00 00 00 	mov    dil,BYTE PTR [rbp+0x88]
    1583:	48 8b 75 a8          	mov    rsi,QWORD PTR [rbp-0x58]
    1587:	e9 fe 03 00 00       	jmp    0x198a
    158c:	48 83 e9 70          	sub    rcx,0x70
    1590:	0f 84 a2 01 00 00    	je     0x1738
    1596:	48 83 e9 02          	sub    rcx,0x2
    159a:	0f 84 01 01 00 00    	je     0x16a1
    15a0:	48 83 e9 01          	sub    rcx,0x1
    15a4:	0f 84 a3 00 00 00    	je     0x164d
    15aa:	48 83 e9 01          	sub    rcx,0x1
    15ae:	74 19                	je     0x15c9
    15b0:	48 83 e9 01          	sub    rcx,0x1
    15b4:	0f 84 8f 01 00 00    	je     0x1749
    15ba:	48 83 f9 03          	cmp    rcx,0x3
    15be:	0f 84 80 01 00 00    	je     0x1744
    15c4:	e9 0c fc ff ff       	jmp    0x11d5
    15c9:	4d 85 db             	test   r11,r11
    15cc:	75 11                	jne    0x15df
    15ce:	49 83 c1 08          	add    r9,0x8
    15d2:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    15d9:	4d 8b 49 f8          	mov    r9,QWORD PTR [r9-0x8]
    15dd:	eb 0b                	jmp    0x15ea
    15df:	4d 8b 0b             	mov    r9,QWORD PTR [r11]
    15e2:	49 83 c3 08          	add    r11,0x8
    15e6:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    15ea:	4d 85 c9             	test   r9,r9
    15ed:	75 0c                	jne    0x15fb
    15ef:	48 8d 1d 8a 12 00 00 	lea    rbx,[rip+0x128a]        # 0x2880
    15f6:	e9 8f 03 00 00       	jmp    0x198a
    15fb:	41 0f b6 49 04       	movzx  ecx,BYTE PTR [r9+0x4]
    1600:	41 0f b7 11          	movzx  edx,WORD PTR [r9]
    1604:	45 0f b6 41 03       	movzx  r8d,BYTE PTR [r9+0x3]
    1609:	41 0f b6 41 05       	movzx  eax,BYTE PTR [r9+0x5]
    160e:	45 0f b6 49 02       	movzx  r9d,BYTE PTR [r9+0x2]
    1613:	89 44 24 40          	mov    DWORD PTR [rsp+0x40],eax
    1617:	89 4c 24 38          	mov    DWORD PTR [rsp+0x38],ecx
    161b:	48 8d 4d f0          	lea    rcx,[rbp-0x10]
    161f:	89 54 24 30          	mov    DWORD PTR [rsp+0x30],edx
    1623:	44 89 44 24 28       	mov    DWORD PTR [rsp+0x28],r8d
    1628:	45 33 c0             	xor    r8d,r8d
    162b:	44 89 4c 24 20       	mov    DWORD PTR [rsp+0x20],r9d
    1630:	4c 8d 0d 59 12 00 00 	lea    r9,[rip+0x1259]        # 0x2890
    1637:	41 8d 50 26          	lea    edx,[r8+0x26]
    163b:	e8 5c 07 00 00       	call   0x1d9c
    1640:	48 8d 5d f0          	lea    rbx,[rbp-0x10]
    1644:	4c 8b 55 a0          	mov    r10,QWORD PTR [rbp-0x60]
    1648:	e9 3d 03 00 00       	jmp    0x198a
    164d:	49 0f ba ee 0a       	bts    r14,0xa
    1652:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    1656:	4d 85 db             	test   r11,r11
    1659:	75 10                	jne    0x166b
    165b:	49 8b 19             	mov    rbx,QWORD PTR [r9]
    165e:	49 83 c1 08          	add    r9,0x8
    1662:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    1669:	eb 0b                	jmp    0x1676
    166b:	49 8b 1b             	mov    rbx,QWORD PTR [r11]
    166e:	49 83 c3 08          	add    r11,0x8
    1672:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    1676:	48 85 db             	test   rbx,rbx
    1679:	75 10                	jne    0x168b
    167b:	49 0f ba f6 0a       	btr    r14,0xa
    1680:	48 8d 1d a1 11 00 00 	lea    rbx,[rip+0x11a1]        # 0x2828
    1687:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    168b:	49 8b c6             	mov    rax,r14
    168e:	25 00 08 00 00       	and    eax,0x800
    1693:	48 f7 d8             	neg    rax
    1696:	48 1b c0             	sbb    rax,rax
    1699:	48 23 f0             	and    rsi,rax
    169c:	e9 e9 02 00 00       	jmp    0x198a
    16a1:	4d 85 db             	test   r11,r11
    16a4:	75 10                	jne    0x16b6
    16a6:	49 8b 09             	mov    rcx,QWORD PTR [r9]
    16a9:	49 83 c1 08          	add    r9,0x8
    16ad:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    16b4:	eb 0b                	jmp    0x16c1
    16b6:	49 8b 0b             	mov    rcx,QWORD PTR [r11]
    16b9:	49 83 c3 08          	add    r11,0x8
    16bd:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    16c1:	48 8d 5d f0          	lea    rbx,[rbp-0x10]
    16c5:	48 85 c9             	test   rcx,rcx
    16c8:	79 2b                	jns    0x16f5
    16ca:	48 b8 ff ff ff ff ff 	movabs rax,0x7fffffffffffffff
    16d1:	ff ff 7f 
    16d4:	48 8b d1             	mov    rdx,rcx
    16d7:	48 23 d0             	and    rdx,rax
    16da:	48 8d 42 ff          	lea    rax,[rdx-0x1]
    16de:	48 83 f8 20          	cmp    rax,0x20
    16e2:	77 33                	ja     0x1717
    16e4:	48 8d 05 15 e9 ff ff 	lea    rax,[rip+0xffffffffffffe915]        # 0x0
    16eb:	48 8b 9c d0 e8 28 00 	mov    rbx,QWORD PTR [rax+rdx*8+0x28e8]
    16f2:	00 
    16f3:	eb 15                	jmp    0x170a
    16f5:	48 83 f9 05          	cmp    rcx,0x5
    16f9:	77 1c                	ja     0x1717
    16fb:	48 8d 05 fe e8 ff ff 	lea    rax,[rip+0xffffffffffffe8fe]        # 0x0
    1702:	48 8b 9c c8 c0 28 00 	mov    rbx,QWORD PTR [rax+rcx*8+0x28c0]
    1709:	00 
    170a:	48 8d 45 f0          	lea    rax,[rbp-0x10]
    170e:	48 3b d8             	cmp    rbx,rax
    1711:	0f 85 73 02 00 00    	jne    0x198a
    1717:	45 33 c0             	xor    r8d,r8d
    171a:	48 89 4c 24 20       	mov    QWORD PTR [rsp+0x20],rcx
    171f:	4c 8d 0d 86 11 00 00 	lea    r9,[rip+0x1186]        # 0x28ac
    1726:	48 8d 4d f0          	lea    rcx,[rbp-0x10]
    172a:	41 8d 50 26          	lea    edx,[r8+0x26]
    172e:	e8 69 06 00 00       	call   0x1d9c
    1733:	e9 0c ff ff ff       	jmp    0x1644
    1738:	49 83 e6 d9          	and    r14,0xffffffffffffffd9
    173c:	49 83 ce 10          	or     r14,0x10
    1740:	49 83 ce 20          	or     r14,0x20
    1744:	49 0f ba ee 07       	bts    r14,0x7
    1749:	45 84 f6             	test   r14b,r14b
    174c:	78 09                	js     0x1757
    174e:	49 83 e6 fd          	and    r14,0xfffffffffffffffd
    1752:	49 0f ba ee 0e       	bts    r14,0xe
    1757:	49 8b d6             	mov    rdx,r14
    175a:	83 e2 10             	and    edx,0x10
    175d:	75 1e                	jne    0x177d
    175f:	4d 85 db             	test   r11,r11
    1762:	75 10                	jne    0x1774
    1764:	49 63 09             	movsxd rcx,DWORD PTR [r9]
    1767:	49 83 c1 08          	add    r9,0x8
    176b:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    1772:	eb 29                	jmp    0x179d
    1774:	49 63 0b             	movsxd rcx,DWORD PTR [r11]
    1777:	49 83 c3 08          	add    r11,0x8
    177b:	eb 1c                	jmp    0x1799
    177d:	4d 85 db             	test   r11,r11
    1780:	75 10                	jne    0x1792
    1782:	49 8b 09             	mov    rcx,QWORD PTR [r9]
    1785:	49 83 c1 08          	add    r9,0x8
    1789:	4c 89 8d 80 00 00 00 	mov    QWORD PTR [rbp+0x80],r9
    1790:	eb 0b                	jmp    0x179d
    1792:	49 8b 0b             	mov    rcx,QWORD PTR [r11]
    1795:	49 83 c3 08          	add    r11,0x8
    1799:	4c 89 5d b0          	mov    QWORD PTR [rbp-0x50],r11
    179d:	41 8a c6             	mov    al,r14b
    17a0:	c0 e0 03             	shl    al,0x3
    17a3:	24 20                	and    al,0x20
    17a5:	44 0f b6 d8          	movzx  r11d,al
    17a9:	41 f6 c6 02          	test   r14b,0x2
    17ad:	b8 2b 00 00 00       	mov    eax,0x2b
    17b2:	44 0f 45 d8          	cmovne r11d,eax
    17b6:	49 8b c6             	mov    rax,r14
    17b9:	83 e0 08             	and    eax,0x8
    17bc:	44 89 5d 80          	mov    DWORD PTR [rbp-0x80],r11d
    17c0:	40 0f 95 c7          	setne  dil
    17c4:	40 88 7d 68          	mov    BYTE PTR [rbp+0x68],dil
    17c8:	45 84 f6             	test   r14b,r14b
    17cb:	78 41                	js     0x180e
    17cd:	41 b9 0a 00 00 00    	mov    r9d,0xa
    17d3:	48 85 c0             	test   rax,rax
    17d6:	74 08                	je     0x17e0
    17d8:	49 83 e6 df          	and    r14,0xffffffffffffffdf
    17dc:	41 8d 71 f7          	lea    esi,[r9-0x9]
    17e0:	48 85 c9             	test   rcx,rcx
    17e3:	79 17                	jns    0x17fc
    17e5:	49 0f ba e6 0e       	bt     r14,0xe
    17ea:	72 10                	jb     0x17fc
    17ec:	49 83 ce 02          	or     r14,0x2
    17f0:	41 b3 2d             	mov    r11b,0x2d
    17f3:	44 89 5d 80          	mov    DWORD PTR [rbp-0x80],r11d
    17f7:	48 f7 d9             	neg    rcx
    17fa:	eb 2b                	jmp    0x1827
    17fc:	49 8b c6             	mov    rax,r14
    17ff:	25 10 40 00 00       	and    eax,0x4010
    1804:	48 3d 00 40 00 00    	cmp    rax,0x4000
    180a:	75 1b                	jne    0x1827
    180c:	eb 17                	jmp    0x1825
    180e:	40 32 ff             	xor    dil,dil
    1811:	41 b9 10 00 00 00    	mov    r9d,0x10
    1817:	40 88 7d 68          	mov    BYTE PTR [rbp+0x68],dil
    181b:	48 85 d2             	test   rdx,rdx
    181e:	75 07                	jne    0x1827
    1820:	48 85 c9             	test   rcx,rcx
    1823:	79 02                	jns    0x1827
    1825:	8b c9                	mov    ecx,ecx
    1827:	4c 8b c1             	mov    r8,rcx
    182a:	c6 45 f0 00          	mov    BYTE PTR [rbp-0x10],0x0
    182e:	4c 8d 55 f0          	lea    r10,[rbp-0x10]
    1832:	45 8b c9             	mov    r9d,r9d
    1835:	4c 8d 1d c4 e7 ff ff 	lea    r11,[rip+0xffffffffffffe7c4]        # 0x0
    183c:	33 d2                	xor    edx,edx
    183e:	49 8b c0             	mov    rax,r8
    1841:	49 f7 f1             	div    r9
    1844:	49 ff c2             	inc    r10
    1847:	4c 8b c0             	mov    r8,rax
    184a:	8b c2                	mov    eax,edx
    184c:	42 8a 84 18 00 2a 00 	mov    al,BYTE PTR [rax+r11*1+0x2a00]
    1853:	00 
    1854:	41 88 02             	mov    BYTE PTR [r10],al
    1857:	4d 85 c0             	test   r8,r8
    185a:	75 e0                	jne    0x183c
    185c:	44 8b 5d 80          	mov    r11d,DWORD PTR [rbp-0x80]
    1860:	48 8d 45 f0          	lea    rax,[rbp-0x10]
    1864:	4c 2b d0             	sub    r10,rax
    1867:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
    186b:	48 85 c9             	test   rcx,rcx
    186e:	75 10                	jne    0x1880
    1870:	48 8b c6             	mov    rax,rsi
    1873:	48 f7 d8             	neg    rax
    1876:	48 1b c9             	sbb    rcx,rcx
    1879:	4c 23 d1             	and    r10,rcx
    187c:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
    1880:	49 b8 ab aa aa aa aa 	movabs r8,0xaaaaaaaaaaaaaaab
    1887:	aa aa aa 
    188a:	48 8d 5d f0          	lea    rbx,[rbp-0x10]
    188e:	49 03 da             	add    rbx,r10
    1891:	49 8b c0             	mov    rax,r8
    1894:	49 f7 e2             	mul    r10
    1897:	49 8b ca             	mov    rcx,r10
    189a:	48 d1 ea             	shr    rdx,1
    189d:	48 8d 04 52          	lea    rax,[rdx+rdx*2]
    18a1:	ba 03 00 00 00       	mov    edx,0x3
    18a6:	48 2b c8             	sub    rcx,rax
    18a9:	48 2b d1             	sub    rdx,rcx
    18ac:	48 85 c9             	test   rcx,rcx
    18af:	48 0f 44 d1          	cmove  rdx,rcx
    18b3:	48 89 55 d0          	mov    QWORD PTR [rbp-0x30],rdx
    18b7:	40 84 ff             	test   dil,dil
    18ba:	74 1d                	je     0x18d9
    18bc:	4d 85 d2             	test   r10,r10
    18bf:	74 18                	je     0x18d9
    18c1:	49 8d 4a ff          	lea    rcx,[r10-0x1]
    18c5:	49 8b c0             	mov    rax,r8
    18c8:	48 f7 e1             	mul    rcx
    18cb:	48 d1 ea             	shr    rdx,1
    18ce:	4c 03 d2             	add    r10,rdx
    18d1:	48 8b 55 d0          	mov    rdx,QWORD PTR [rbp-0x30]
    18d5:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
    18d9:	45 84 db             	test   r11b,r11b
    18dc:	74 0a                	je     0x18e8
    18de:	49 ff c2             	inc    r10
    18e1:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
    18e5:	48 ff c6             	inc    rsi
    18e8:	49 0f ba ee 0c       	bts    r14,0xc
    18ed:	40 b7 01             	mov    dil,0x1
    18f0:	49 8b c6             	mov    rax,r14
    18f3:	4c 89 75 70          	mov    QWORD PTR [rbp+0x70],r14
    18f7:	25 21 0a 00 00       	and    eax,0xa21
    18fc:	48 3d 20 02 00 00    	cmp    rax,0x220
    1902:	0f 85 86 00 00 00    	jne    0x198e
    1908:	48 8b 75 c0          	mov    rsi,QWORD PTR [rbp-0x40]
    190c:	48 89 55 d0          	mov    QWORD PTR [rbp-0x30],rdx
    1910:	eb 7c                	jmp    0x198e
    1912:	4d 03 ef             	add    r13,r15
    1915:	4c 89 6d 78          	mov    QWORD PTR [rbp+0x78],r13
    1919:	49 83 ff 01          	cmp    r15,0x1
    191d:	75 04                	jne    0x1923
    191f:	33 c0                	xor    eax,eax
    1921:	eb 08                	jmp    0x192b
    1923:	41 0f be 45 01       	movsx  eax,BYTE PTR [r13+0x1]
    1928:	c1 e0 08             	shl    eax,0x8
    192b:	48 63 c8             	movsxd rcx,eax
    192e:	41 0f b6 45 00       	movzx  eax,BYTE PTR [r13+0x0]
    1933:	48 0b c8             	or     rcx,rax
    1936:	48 23 4d c8          	and    rcx,QWORD PTR [rbp-0x38]
    193a:	e9 21 fb ff ff       	jmp    0x1460
    193f:	48 8d 1d 72 0f 00 00 	lea    rbx,[rip+0xf72]        # 0x28b8
    1946:	4c 89 45 78          	mov    QWORD PTR [rbp+0x78],r8
    194a:	4d 8b e8             	mov    r13,r8
    194d:	eb 3f                	jmp    0x198e
    194f:	4d 03 ef             	add    r13,r15
    1952:	48 8d 1d 5b 0f 00 00 	lea    rbx,[rip+0xf5b]        # 0x28b4
    1959:	49 83 ff 01          	cmp    r15,0x1
    195d:	75 04                	jne    0x1963
    195f:	33 c0                	xor    eax,eax
    1961:	eb 08                	jmp    0x196b
    1963:	41 0f be 45 01       	movsx  eax,BYTE PTR [r13+0x1]
    1968:	c1 e0 08             	shl    eax,0x8
    196b:	48 63 c8             	movsxd rcx,eax
    196e:	41 0f b6 45 00       	movzx  eax,BYTE PTR [r13+0x0]
    1973:	48 0b c8             	or     rcx,rax
    1976:	48 23 4d c8          	and    rcx,QWORD PTR [rbp-0x38]
    197a:	48 83 f9 0d          	cmp    rcx,0xd
    197e:	48 89 4d b8          	mov    QWORD PTR [rbp-0x48],rcx
    1982:	4c 0f 45 ea          	cmovne r13,rdx
    1986:	4c 89 6d 78          	mov    QWORD PTR [rbp+0x78],r13
    198a:	44 8b 5d 80          	mov    r11d,DWORD PTR [rbp-0x80]
    198e:	49 8b ce             	mov    rcx,r14
    1991:	81 e1 00 04 00 00    	and    ecx,0x400
    1997:	8b c1                	mov    eax,ecx
    1999:	48 f7 d8             	neg    rax
    199c:	48 1b d2             	sbb    rdx,rdx
    199f:	48 f7 da             	neg    rdx
    19a2:	48 ff c2             	inc    rdx
    19a5:	48 f7 d9             	neg    rcx
    19a8:	4d 1b c9             	sbb    r9,r9
    19ab:	41 81 e1 00 ff 00 00 	and    r9d,0xff00
    19b2:	49 81 c1 ff 00 00 00 	add    r9,0xff
    19b9:	4c 89 8d 88 00 00 00 	mov    QWORD PTR [rbp+0x88],r9
    19c0:	49 0f ba e6 0c       	bt     r14,0xc
    19c5:	73 08                	jae    0x19cf
    19c7:	48 f7 da             	neg    rdx
    19ca:	4c 8b fa             	mov    r15,rdx
    19cd:	eb 3b                	jmp    0x1a0a
    19cf:	45 33 d2             	xor    r10d,r10d
    19d2:	4c 8b c3             	mov    r8,rbx
    19d5:	4c 3b d6             	cmp    r10,rsi
    19d8:	72 0a                	jb     0x19e4
    19da:	4c 8b fa             	mov    r15,rdx
    19dd:	49 0f ba e6 0b       	bt     r14,0xb
    19e2:	72 22                	jb     0x1a06
    19e4:	41 0f be 40 01       	movsx  eax,BYTE PTR [r8+0x1]
    19e9:	4c 8b fa             	mov    r15,rdx
    19ec:	c1 e0 08             	shl    eax,0x8
    19ef:	48 63 c8             	movsxd rcx,eax
    19f2:	41 0f b6 00          	movzx  eax,BYTE PTR [r8]
    19f6:	48 0b c8             	or     rcx,rax
    19f9:	49 85 c9             	test   r9,rcx
    19fc:	74 08                	je     0x1a06
    19fe:	49 ff c2             	inc    r10
    1a01:	4c 03 c2             	add    r8,rdx
    1a04:	eb cf                	jmp    0x19d5
    1a06:	4c 89 55 a0          	mov    QWORD PTR [rbp-0x60],r10
    1a0a:	49 3b f2             	cmp    rsi,r10
    1a0d:	49 0f 42 f2          	cmovb  rsi,r10
    1a11:	48 89 75 a8          	mov    QWORD PTR [rbp-0x58],rsi
    1a15:	49 8b f6             	mov    rsi,r14
    1a18:	4c 8b 4d a8          	mov    r9,QWORD PTR [rbp-0x58]
    1a1c:	81 e6 01 02 00 00    	and    esi,0x201
    1a22:	48 89 75 18          	mov    QWORD PTR [rbp+0x18],rsi
    1a26:	48 81 fe 00 02 00 00 	cmp    rsi,0x200
    1a2d:	75 45                	jne    0x1a74
    1a2f:	4c 8b 45 c0          	mov    r8,QWORD PTR [rbp-0x40]
    1a33:	8b 4d 98             	mov    ecx,DWORD PTR [rbp-0x68]
    1a36:	4d 2b c1             	sub    r8,r9
    1a39:	49 8b c0             	mov    rax,r8
    1a3c:	48 0f af c1          	imul   rax,rcx
    1a40:	48 01 45 88          	add    QWORD PTR [rbp-0x78],rax
    1a44:	49 0f ba e6 0d       	bt     r14,0xd
    1a49:	72 29                	jb     0x1a74
    1a4b:	48 8b 55 90          	mov    rdx,QWORD PTR [rbp-0x70]
    1a4f:	4d 85 e4             	test   r12,r12
    1a52:	74 24                	je     0x1a78
    1a54:	48 89 4c 24 20       	mov    QWORD PTR [rsp+0x20],rcx
    1a59:	41 b9 20 00 00 00    	mov    r9d,0x20
    1a5f:	49 8b cc             	mov    rcx,r12
    1a62:	e8 9d f5 ff ff       	call   0x1004
    1a67:	4c 8b 55 a0          	mov    r10,QWORD PTR [rbp-0x60]
    1a6b:	4c 8b e0             	mov    r12,rax
    1a6e:	4c 8b 4d a8          	mov    r9,QWORD PTR [rbp-0x58]
    1a72:	eb 04                	jmp    0x1a78
    1a74:	48 8b 55 90          	mov    rdx,QWORD PTR [rbp-0x70]
    1a78:	48 8b 4d 88          	mov    rcx,QWORD PTR [rbp-0x78]
    1a7c:	40 84 ff             	test   dil,dil
    1a7f:	0f 84 ea 01 00 00    	je     0x1c6f
    1a85:	45 84 db             	test   r11b,r11b
    1a88:	74 4f                	je     0x1ad9
    1a8a:	8b 55 98             	mov    edx,DWORD PTR [rbp-0x68]
    1a8d:	48 03 ca             	add    rcx,rdx
    1a90:	48 89 4d 88          	mov    QWORD PTR [rbp-0x78],rcx
    1a94:	49 0f ba e6 0d       	bt     r14,0xd
    1a99:	72 3e                	jb     0x1ad9
    1a9b:	4d 85 e4             	test   r12,r12
    1a9e:	74 39                	je     0x1ad9
    1aa0:	48 8b 45 90          	mov    rax,QWORD PTR [rbp-0x70]
    1aa4:	33 c9                	xor    ecx,ecx
    1aa6:	45 0f b6 c3          	movzx  r8d,r11b
    1aaa:	4c 3b e0             	cmp    r12,rax
    1aad:	73 26                	jae    0x1ad5
    1aaf:	45 88 04 24          	mov    BYTE PTR [r12],r8b
    1ab3:	48 83 fa 01          	cmp    rdx,0x1
    1ab7:	74 10                	je     0x1ac9
    1ab9:	49 8b c0             	mov    rax,r8
    1abc:	48 c1 e8 08          	shr    rax,0x8
    1ac0:	41 88 44 24 01       	mov    BYTE PTR [r12+0x1],al
    1ac5:	48 8b 45 90          	mov    rax,QWORD PTR [rbp-0x70]
    1ac9:	4c 03 e2             	add    r12,rdx
    1acc:	48 ff c1             	inc    rcx
    1acf:	48 83 f9 01          	cmp    rcx,0x1
    1ad3:	7c d5                	jl     0x1aaa
    1ad5:	48 8b 4d 88          	mov    rcx,QWORD PTR [rbp-0x78]
    1ad9:	44 8b 5d 98          	mov    r11d,DWORD PTR [rbp-0x68]
    1add:	4d 8b c1             	mov    r8,r9
    1ae0:	4d 2b c2             	sub    r8,r10
    1ae3:	49 8b fe             	mov    rdi,r14
    1ae6:	49 8b c0             	mov    rax,r8
    1ae9:	49 0f af c3          	imul   rax,r11
    1aed:	48 03 c8             	add    rcx,rax
    1af0:	48 89 4d 88          	mov    QWORD PTR [rbp-0x78],rcx
    1af4:	81 e7 00 20 00 00    	and    edi,0x2000
    1afa:	75 1d                	jne    0x1b19
    1afc:	4d 85 e4             	test   r12,r12
    1aff:	74 18                	je     0x1b19
    1b01:	48 8b 55 90          	mov    rdx,QWORD PTR [rbp-0x70]
    1b05:	44 8d 4f 30          	lea    r9d,[rdi+0x30]
    1b09:	49 8b cc             	mov    rcx,r12
    1b0c:	4c 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],r11
    1b11:	e8 ee f4 ff ff       	call   0x1004
    1b16:	4c 8b e0             	mov    r12,rax
    1b19:	44 8b 4d 80          	mov    r9d,DWORD PTR [rbp-0x80]
    1b1d:	4c 8b 55 a0          	mov    r10,QWORD PTR [rbp-0x60]
    1b21:	45 33 c0             	xor    r8d,r8d
    1b24:	45 84 c9             	test   r9b,r9b
    1b27:	41 0f 95 c0          	setne  r8b
    1b2b:	4d 3b c2             	cmp    r8,r10
    1b2e:	0f 83 d3 00 00 00    	jae    0x1c07
    1b34:	4c 8b 8d 88 00 00 00 	mov    r9,QWORD PTR [rbp+0x88]
    1b3b:	48 8b 55 90          	mov    rdx,QWORD PTR [rbp-0x70]
    1b3f:	48 8b 75 d0          	mov    rsi,QWORD PTR [rbp-0x30]
    1b43:	4c 8b 6d 88          	mov    r13,QWORD PTR [rbp-0x78]
    1b47:	44 8a 75 68          	mov    r14b,BYTE PTR [rbp+0x68]
    1b4b:	0f be 43 01          	movsx  eax,BYTE PTR [rbx+0x1]
    1b4f:	4d 03 eb             	add    r13,r11
    1b52:	c1 e0 08             	shl    eax,0x8
    1b55:	48 63 c8             	movsxd rcx,eax
    1b58:	0f b6 03             	movzx  eax,BYTE PTR [rbx]
    1b5b:	48 0b c8             	or     rcx,rax
    1b5e:	49 23 c9             	and    rcx,r9
    1b61:	48 85 ff             	test   rdi,rdi
    1b64:	75 3a                	jne    0x1ba0
    1b66:	4d 85 e4             	test   r12,r12
    1b69:	74 35                	je     0x1ba0
    1b6b:	48 8b 45 90          	mov    rax,QWORD PTR [rbp-0x70]
    1b6f:	33 d2                	xor    edx,edx
    1b71:	4c 3b e0             	cmp    r12,rax
    1b74:	73 26                	jae    0x1b9c
    1b76:	41 88 0c 24          	mov    BYTE PTR [r12],cl
    1b7a:	49 83 fb 01          	cmp    r11,0x1
    1b7e:	74 10                	je     0x1b90
    1b80:	48 8b c1             	mov    rax,rcx
    1b83:	48 c1 e8 08          	shr    rax,0x8
    1b87:	41 88 44 24 01       	mov    BYTE PTR [r12+0x1],al
    1b8c:	48 8b 45 90          	mov    rax,QWORD PTR [rbp-0x70]
    1b90:	4d 03 e3             	add    r12,r11
    1b93:	48 ff c2             	inc    rdx
    1b96:	48 83 fa 01          	cmp    rdx,0x1
    1b9a:	7c d5                	jl     0x1b71
    1b9c:	48 8b 55 90          	mov    rdx,QWORD PTR [rbp-0x70]
    1ba0:	49 03 df             	add    rbx,r15
    1ba3:	49 ff c0             	inc    r8
    1ba6:	45 84 f6             	test   r14b,r14b
    1ba9:	74 43                	je     0x1bee
    1bab:	48 ff c6             	inc    rsi
    1bae:	48 83 fe 03          	cmp    rsi,0x3
    1bb2:	75 3a                	jne    0x1bee
    1bb4:	33 f6                	xor    esi,esi
    1bb6:	49 ff c0             	inc    r8
    1bb9:	4d 3b c2             	cmp    r8,r10
    1bbc:	73 39                	jae    0x1bf7
    1bbe:	4d 03 eb             	add    r13,r11
    1bc1:	48 85 ff             	test   rdi,rdi
    1bc4:	75 28                	jne    0x1bee
    1bc6:	4d 85 e4             	test   r12,r12
    1bc9:	74 23                	je     0x1bee
    1bcb:	33 c0                	xor    eax,eax
    1bcd:	4c 3b e2             	cmp    r12,rdx
    1bd0:	73 1c                	jae    0x1bee
    1bd2:	41 c6 04 24 2c       	mov    BYTE PTR [r12],0x2c
    1bd7:	49 83 fb 01          	cmp    r11,0x1
    1bdb:	74 05                	je     0x1be2
    1bdd:	41 88 74 24 01       	mov    BYTE PTR [r12+0x1],sil
    1be2:	4d 03 e3             	add    r12,r11
    1be5:	48 ff c0             	inc    rax
    1be8:	48 83 f8 01          	cmp    rax,0x1
    1bec:	7c df                	jl     0x1bcd
    1bee:	4d 3b c2             	cmp    r8,r10
    1bf1:	0f 82 54 ff ff ff    	jb     0x1b4b
    1bf7:	4c 8b 75 70          	mov    r14,QWORD PTR [rbp+0x70]
    1bfb:	48 8b 75 18          	mov    rsi,QWORD PTR [rbp+0x18]
    1bff:	4c 89 6d 88          	mov    QWORD PTR [rbp-0x78],r13
    1c03:	4c 8b 6d 78          	mov    r13,QWORD PTR [rbp+0x78]
    1c07:	48 8b 5d 88          	mov    rbx,QWORD PTR [rbp-0x78]
    1c0b:	48 81 fe 01 02 00 00 	cmp    rsi,0x201
    1c12:	75 3b                	jne    0x1c4f
    1c14:	48 8b 4d c0          	mov    rcx,QWORD PTR [rbp-0x40]
    1c18:	48 2b 4d a8          	sub    rcx,QWORD PTR [rbp-0x58]
    1c1c:	48 8b c1             	mov    rax,rcx
    1c1f:	49 0f af c3          	imul   rax,r11
    1c23:	48 03 d8             	add    rbx,rax
    1c26:	48 89 5d 88          	mov    QWORD PTR [rbp-0x78],rbx
    1c2a:	48 85 ff             	test   rdi,rdi
    1c2d:	75 20                	jne    0x1c4f
    1c2f:	4d 85 e4             	test   r12,r12
    1c32:	74 1b                	je     0x1c4f
    1c34:	48 8b 55 90          	mov    rdx,QWORD PTR [rbp-0x70]
    1c38:	44 8d 4f 20          	lea    r9d,[rdi+0x20]
    1c3c:	4c 8b c1             	mov    r8,rcx
    1c3f:	4c 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],r11
    1c44:	49 8b cc             	mov    rcx,r12
    1c47:	e8 b8 f3 ff ff       	call   0x1004
    1c4c:	4c 8b e0             	mov    r12,rax
    1c4f:	4c 8b 7d e0          	mov    r15,QWORD PTR [rbp-0x20]
    1c53:	be 01 00 00 00       	mov    esi,0x1
    1c58:	4d 03 ef             	add    r13,r15
    1c5b:	4c 89 6d 78          	mov    QWORD PTR [rbp+0x78],r13
    1c5f:	4c 3b fe             	cmp    r15,rsi
    1c62:	0f 85 ab 00 00 00    	jne    0x1d13
    1c68:	33 c0                	xor    eax,eax
    1c6a:	e9 ac 00 00 00       	jmp    0x1d1b
    1c6f:	44 8b 5d 98          	mov    r11d,DWORD PTR [rbp-0x68]
    1c73:	4d 8b c1             	mov    r8,r9
    1c76:	4d 2b c2             	sub    r8,r10
    1c79:	49 8b fe             	mov    rdi,r14
    1c7c:	49 8b c0             	mov    rax,r8
    1c7f:	49 0f af c3          	imul   rax,r11
    1c83:	48 03 c8             	add    rcx,rax
    1c86:	48 89 4d 88          	mov    QWORD PTR [rbp-0x78],rcx
    1c8a:	81 e7 00 20 00 00    	and    edi,0x2000
    1c90:	75 1d                	jne    0x1caf
    1c92:	4d 85 e4             	test   r12,r12
    1c95:	74 18                	je     0x1caf
    1c97:	44 8d 4f 20          	lea    r9d,[rdi+0x20]
    1c9b:	4c 89 5c 24 20       	mov    QWORD PTR [rsp+0x20],r11
    1ca0:	49 8b cc             	mov    rcx,r12
    1ca3:	e8 5c f3 ff ff       	call   0x1004
    1ca8:	48 8b 4d 88          	mov    rcx,QWORD PTR [rbp-0x78]
    1cac:	4c 8b e0             	mov    r12,rax
    1caf:	44 8b 4d 80          	mov    r9d,DWORD PTR [rbp-0x80]
    1cb3:	45 84 c9             	test   r9b,r9b
    1cb6:	0f 84 61 fe ff ff    	je     0x1b1d
    1cbc:	49 03 cb             	add    rcx,r11
    1cbf:	48 89 4d 88          	mov    QWORD PTR [rbp-0x78],rcx
    1cc3:	48 85 ff             	test   rdi,rdi
    1cc6:	0f 85 51 fe ff ff    	jne    0x1b1d
    1ccc:	4d 85 e4             	test   r12,r12
    1ccf:	0f 84 48 fe ff ff    	je     0x1b1d
    1cd5:	48 8b 45 90          	mov    rax,QWORD PTR [rbp-0x70]
    1cd9:	33 c9                	xor    ecx,ecx
    1cdb:	41 0f b6 d1          	movzx  edx,r9b
    1cdf:	4c 3b e0             	cmp    r12,rax
    1ce2:	0f 83 35 fe ff ff    	jae    0x1b1d
    1ce8:	41 88 14 24          	mov    BYTE PTR [r12],dl
    1cec:	49 83 fb 01          	cmp    r11,0x1
    1cf0:	74 10                	je     0x1d02
    1cf2:	48 8b c2             	mov    rax,rdx
    1cf5:	48 c1 e8 08          	shr    rax,0x8
    1cf9:	41 88 44 24 01       	mov    BYTE PTR [r12+0x1],al
    1cfe:	48 8b 45 90          	mov    rax,QWORD PTR [rbp-0x70]
    1d02:	4d 03 e3             	add    r12,r11
    1d05:	48 ff c1             	inc    rcx
    1d08:	48 83 f9 01          	cmp    rcx,0x1
    1d0c:	7c d1                	jl     0x1cdf
    1d0e:	e9 0a fe ff ff       	jmp    0x1b1d
    1d13:	41 0f be 45 01       	movsx  eax,BYTE PTR [r13+0x1]
    1d18:	c1 e0 08             	shl    eax,0x8
    1d1b:	4c 8b 5d b0          	mov    r11,QWORD PTR [rbp-0x50]
    1d1f:	4c 8b 4d 90          	mov    r9,QWORD PTR [rbp-0x70]
    1d23:	48 63 c8             	movsxd rcx,eax
    1d26:	41 0f b6 45 00       	movzx  eax,BYTE PTR [r13+0x0]
    1d2b:	48 0b c8             	or     rcx,rax
    1d2e:	48 23 4d c8          	and    rcx,QWORD PTR [rbp-0x38]
    1d32:	48 89 4d b8          	mov    QWORD PTR [rbp-0x48],rcx
    1d36:	0f 85 37 f4 ff ff    	jne    0x1173
    1d3c:	8b 4d 98             	mov    ecx,DWORD PTR [rbp-0x68]
    1d3f:	33 d2                	xor    edx,edx
    1d41:	49 0f ba e6 0d       	bt     r14,0xd
    1d46:	73 08                	jae    0x1d50
    1d48:	48 8b c3             	mov    rax,rbx
    1d4b:	48 f7 f1             	div    rcx
    1d4e:	eb 2f                	jmp    0x1d7f
    1d50:	49 8b c4             	mov    rax,r12
    1d53:	4e 8d 04 09          	lea    r8,[rcx+r9*1]
    1d57:	49 3b c0             	cmp    rax,r8
    1d5a:	73 17                	jae    0x1d73
    1d5c:	c6 00 00             	mov    BYTE PTR [rax],0x0
    1d5f:	48 3b ce             	cmp    rcx,rsi
    1d62:	74 04                	je     0x1d68
    1d64:	c6 40 01 00          	mov    BYTE PTR [rax+0x1],0x0
    1d68:	48 03 c1             	add    rax,rcx
    1d6b:	48 03 d6             	add    rdx,rsi
    1d6e:	48 3b d6             	cmp    rdx,rsi
    1d71:	7c e4                	jl     0x1d57
    1d73:	4c 2b 65 e8          	sub    r12,QWORD PTR [rbp-0x18]
    1d77:	49 8b c4             	mov    rax,r12
    1d7a:	48 99                	cqo
    1d7c:	48 f7 f9             	idiv   rcx
    1d7f:	48 8b 9c 24 60 01 00 	mov    rbx,QWORD PTR [rsp+0x160]
    1d86:	00 
    1d87:	48 81 c4 20 01 00 00 	add    rsp,0x120
    1d8e:	41 5f                	pop    r15
    1d90:	41 5e                	pop    r14
    1d92:	41 5d                	pop    r13
    1d94:	41 5c                	pop    r12
    1d96:	5f                   	pop    rdi
    1d97:	5e                   	pop    rsi
    1d98:	5d                   	pop    rbp
    1d99:	c3                   	ret
    1d9a:	cc                   	int3
    1d9b:	cc                   	int3
    1d9c:	4c 8b dc             	mov    r11,rsp
    1d9f:	4d 89 4b 20          	mov    QWORD PTR [r11+0x20],r9
    1da3:	48 83 ec 38          	sub    rsp,0x38
    1da7:	49 83 63 f0 00       	and    QWORD PTR [r11-0x10],0x0
    1dac:	49 8d 43 28          	lea    rax,[r11+0x28]
    1db0:	49 89 43 e8          	mov    QWORD PTR [r11-0x18],rax
    1db4:	e8 7f f2 ff ff       	call   0x1038
    1db9:	48 83 c4 38          	add    rsp,0x38
    1dbd:	c3                   	ret

/* fltioc 0_4: cut from /usr/bin/units by host/recon/libc.py cut; fltioc 0_2 with a frame word more in every function */
	.extern	__cnvt, __ctype, __filbuf, _atof, _ecvt, _strcpy, _ungetc
	.psec
	.code
__fltuse::
	ret
__inflt::
	sub	r15,#%00B2
	ldm	%00A8(r15),r10,#5
	ldm	%0010(r15),r3,#5
	lda	r2,%0026(r15)
	ld	r14,r2
	ldk	r10,#0
	ld	r11,r10
	ld	r12,r10
	cp	r6,#%007E
	jr	le,L002a
	ld	%0016(r15),#%007E
L002a:
	ld	r2,%0012(r15)
	dec	%0002(r2),#1
	ld	r3,%0002(r2)
	cp	r3,#%0000
	jr	lt,L0052
	ld	r2,%0012(r15)
	ld	r3,@r2
	ldb	rl4,@r3
	extsb	r4
	and	r4,#%00FF
	ld	%0002(r15),r4
	inc	@r2,#1
	jr	L005e
L0052:
	ld	r7,%0012(r15)
	call	__filbuf
	ld	%0002(r15),r2
L005e:
	ldb	rl2,%0003(r15)
	ldb	%001B(r15),rl2
	cpb	rl2,#%20
	ldk	r3,#0
	tcc	eq,r3
	extsb	r3
	ld	@r15,r3
	test	r3
	jr	ne,L0084
	cpb	%001B(r15),#%09
	ldk	r3,#0
	tcc	eq,r3
	extsb	r3
	ld	@r15,r3
L0084:
	test	@r15
	jr	ne,L002a
	cpb	%001B(r15),#%0A
	jr	eq,L002a
	cpb	%001B(r15),#%2D
	jr	ne,L00e2
	ldb	rl2,%001B(r15)
	ldb	@r14,rl2
	inc	r14,#1
	ld	r2,%0012(r15)
	dec	%0002(r2),#1
	ld	r3,%0002(r2)
	cp	r3,#%0000
	jr	lt,L00c8
	ld	r2,%0012(r15)
	ld	r3,@r2
	ldb	rl4,@r3
	extsb	r4
	and	r4,#%00FF
	ld	%0004(r15),r4
	inc	@r2,#1
	jr	L00d4
L00c8:
	ld	r7,%0012(r15)
	call	__filbuf
	ld	%0004(r15),r2
L00d4:
	ldb	rl2,%0005(r15)
	ldb	%001B(r15),rl2
	dec	%0016(r15),#1
	jr	L012a
L00e2:
	cpb	%001B(r15),#%2B
	jr	ne,L012a
	dec	%0016(r15),#1
	ld	r2,%0012(r15)
	dec	%0002(r2),#1
	ld	r3,%0002(r2)
	cp	r3,#%0000
	jr	lt,L0116
	ld	r2,%0012(r15)
	ld	r3,@r2
	ldb	rl4,@r3
	extsb	r4
	and	r4,#%00FF
	ld	%0006(r15),r4
	inc	@r2,#1
	jr	L0122
L0116:
	ld	r7,%0012(r15)
	call	__filbuf
	ld	%0006(r15),r2
L0122:
	ldb	rl2,%0007(r15)
	ldb	%001B(r15),rl2
L012a:
	cpb	%001B(r15),#%49
	jr	eq,L013c
	cpb	%001B(r15),#%4E
	jp	ne,L02b6
L013c:
	cpb	%001B(r15),#%49
	jr	ne,L014c
	ld	%0008(r15),#D000c
	jr	L0152
L014c:
	ld	%0008(r15),#D0015
L0152:
	ld	r13,%0008(r15)
	jr	L01b0
L0158:
	testb	@r13
	jr	eq,L01c4
	ldb	rl2,@r13
	cpb	rl2,%001B(r15)
	jr	eq,L016a
	cpb	@r13,#%7E
	jr	ne,L01c4
L016a:
	ldb	rl2,%001B(r15)
	ldb	@r14,rl2
	inc	r14,#1
	inc	r13,#1
	ld	r2,%0012(r15)
	dec	%0002(r2),#1
	ld	r3,%0002(r2)
	cp	r3,#%0000
	jr	lt,L019c
	ld	r2,%0012(r15)
	ld	r3,@r2
	ldb	rl4,@r3
	extsb	r4
	and	r4,#%00FF
	ld	%000A(r15),r4
	inc	@r2,#1
	jr	L01a8
L019c:
	ld	r7,%0012(r15)
	call	__filbuf
	ld	%000A(r15),r2
L01a8:
	ldb	rl2,%000B(r15)
	ldb	%001B(r15),rl2
L01b0:
	dec	%0016(r15),#1
	cp	%0016(r15),#%0000
	jr	lt,L01c4
	cpb	%FFFF(r14),#%29
	jr	ne,L0158
L01c4:
	cpb	%001B(r15),#%FF
	jp	eq,L02d6
	ldb	rl7,%001B(r15)
	extsb	r7
	ld	r6,%0012(r15)
	call	_ungetc
	ld	r2,%0010(r15)
	clr	@r2
	jr	L02de
L01e4:
	test	r10
	jr	ne,L0226
	test	r11
	jr	ne,L0226
	inc	r10,#1
L01ee:
	ldb	rl2,%001B(r15)
	ldb	@r14,rl2
	inc	r14,#1
	ld	r2,%0012(r15)
	dec	%0002(r2),#1
	ld	r3,%0002(r2)
	cp	r3,#%0000
	jr	lt,L02a2
	ld	r2,%0012(r15)
	ld	r3,@r2
	ldb	rl4,@r3
	extsb	r4
	and	r4,#%00FF
	ld	%000E(r15),r4
	inc	@r2,#1
	jr	L02ae
L021e:
	cpb	%001B(r15),#%2E
	jr	eq,L01e4
L0226:
	cpb	%001B(r15),#%65
	jr	eq,L0236
	cpb	%001B(r15),#%45
	jr	ne,L01c4
L0236:
	test	r11
	jr	ne,L01c4
	test	r12
	jr	eq,L01c4
	inc	r11,#1
	ldb	rl2,%001B(r15)
	ldb	@r14,rl2
	inc	r14,#1
	ld	r2,%0012(r15)
	dec	%0002(r2),#1
	ld	r3,%0002(r2)
	cp	r3,#%0000
	jr	lt,L0270
	ld	r2,%0012(r15)
	ld	r3,@r2
	ldb	rl4,@r3
	extsb	r4
	and	r4,#%00FF
	ld	%000C(r15),r4
	inc	@r2,#1
	jr	L027c
L0270:
	ld	r7,%0012(r15)
	call	__filbuf
	ld	%000C(r15),r2
L027c:
	ldb	rl2,%000D(r15)
	ldb	%001B(r15),rl2
	cpb	rl2,#%2B
	jr	eq,L01ee
	cpb	rl2,#%2D
	jr	eq,L01ee
	cpb	rl2,#%30
	jr	lt,L01c4
	ldb	rl3,rl2
	extsb	r3
	cp	r3,#%0039
	jr	le,L01ee
	jr	L01c4
L02a2:
	ld	r7,%0012(r15)
	call	__filbuf
	ld	%000E(r15),r2
L02ae:
	ldb	rl2,%000F(r15)
	ldb	%001B(r15),rl2
L02b6:
	dec	%0016(r15),#1
	cp	%0016(r15),#%0000
	jr	lt,L01c4
	ldb	rl2,%001B(r15)
	extsb	r2
	ldb	rl3,__ctype+1(r2)
	extsb	r3
	bit	r3,#2
	jr	eq,L021e
	inc	r12,#1
	jr	L01ee
L02d6:
	ld	r2,%0010(r15)
	ld	@r2,#%0001
L02de:
	test	%0018(r15)
	jr	eq,L02ec
	lda	r2,%0026(r15)
	cp	r14,r2
	jr	ne,L02f0
L02ec:
	sub	r2,r2
	jr	L033a
L02f0:
	clrb	@r14
	inc	r14,#1
	ld	r2,%0014(r15)
	ld	r3,#D0000
	ld	r4,#%0003
	cpir	r2,@r3,r4,eq
	jr	ne,L0322
	add	r4,r4
	neg	r4
	ld	r2,D000a(r4)
	jp	@r2
L0310:
	lda	r7,%0026(r15)
	call	_atof
	ld	r2,%0018(r15)
	ld	r3,@r2
	.word	%0F3C,%8001
L0322:
	ldk	r2,#1
	jr	L033a
L0326:
	lda	r7,%0026(r15)
	call	_atof
	ld	r2,%0018(r15)
	ld	r3,@r2
	.word	%0F3C,%8003
	jr	L0322
L033a:
	ldm	r10,%00A8(r15),#5
	add	r15,#%00B2
	ret
_gcvt::
	dec	r15,#14
	.word	%4FFC,%8303,%0004
	ldl	@r15,rr6
	.word	%8E04,%8300
	.word	%8E34,%8000
	ld	r2,r7
	ld	r3,r6
	ld	r5,#%0067
	calr	__fegcvt
	inc	r15,#14
	ret
_fegcvt::
	dec	r15,#16
	.word	%4FFC,%8303,%0006
	ldm	@r15,r5,#3
	.word	%8E04,%8300
	.word	%8E34,%8000
	ld	r4,r7
	ld	r2,r6
	ldb	rl3,rl5
	extsb	r5
	calr	__fegcvt
	inc	r15,#16
	ret
__fegcvt::
	sub	r15,#%0026
	ldm	%001E(r15),r11,#4
	.word	%4FFC,%8303,%0008
	ldm	%0002(r15),r5,#3
	ld	r14,r6
	cp	r7,#%0000
	jr	ge,L03ac
	ld	%0006(r15),#%0006
L03ac:
	cpb	%0003(r15),#%66
	jr	ne,L03bc
	ld	r2,%0006(r15)
	neg	r2
	jr	L03c2
L03bc:
	ld	r2,%0006(r15)
	inc	r2,#1
L03c2:
	ld	r11,r2
	lda	r6,%0018(r15)
	lda	r5,%001A(r15)
	.word	%4FF4,%8303,%0008
	ld	r7,r11
	call	_ecvt
	ld	r13,r2
	test	%001A(r15)
	jr	eq,L03e6
	ldb	@r14,#%2D
	inc	r14,#1
L03e6:
	cpb	@r13,#%39
	jr	le,L03f8
	ld	r7,r14
	ld	r6,r13
	call	_strcpy
	jp	L054e
L03f8:
	cpb	%0003(r15),#%67
	jr	ne,L0458
	ld	r2,%0006(r15)
	neg	r2
	ld	r5,r2
	exts	rr4
	div	rr4,#%0002
	cp	r5,%0018(r15)
	jr	gt,L0458
	cp	%0006(r15),#%0006
	jr	ge,L0422
	ld	@r15,#%0006
	jr	L0428
L0422:
	ld	r2,%0006(r15)
	ld	@r15,r2
L0428:
	ld	r2,%0018(r15)
	cp	r2,@r15
	jr	gt,L0458
	add	r2,%0006(r15)
	cp	r2,#%0013
	jr	gt,L0458
	ld	r2,%0006(r15)
	neg	r2
	ld	r11,r2
	lda	r6,%0018(r15)
	lda	r5,%001A(r15)
	.word	%4FF4,%8303,%0008
	ld	r7,r11
	call	_ecvt
	ld	r13,r2
L0458:
	cpb	@r13,#%30
	jr	ne,L04a8
	testb	%0001(r13)
	jr	ne,L04a8
	cpb	%0003(r15),#%67
	jr	ne,L0486
	ldk	r11,#0
L046e:
	ldk	r12,#1
L0470:
	cp	r12,#%0000
	jr	le,L04d4
	testb	@r13
	jr	eq,L04d4
	ldb	rl2,@r13
	ldb	@r14,rl2
	inc	r13,#1
	inc	r14,#1
	dec	r12,#1
	jr	L0470
L0486:
	cpb	%0003(r15),#%66
	jr	ne,L0498
	ldk	r2,#1
	sub	r2,%0006(r15)
	ld	r12,r2
	jr	L04b2
L0498:
	ldk	r2,#1
	sub	r2,%0006(r15)
	ld	r12,r2
	ld	%0018(r15),#%0001
	jr	L04b2
L04a8:
	cp	r11,#%0000
	jr	gt,L046e
	ld	r12,%0018(r15)
L04b2:
	cp	r12,#%0000
	jr	gt,L0470
	ldb	@r14,#%30
	inc	r14,#1
	ldb	@r14,#%2E
	inc	r14,#1
L04c4:
	cp	r12,#%0000
	jr	ge,L04f6
	ldb	@r14,#%30
	inc	r14,#1
	inc	r12,#1
	jr	L04c4
L04d4:
	cp	r12,#%0000
	jr	le,L04e4
	ldb	@r14,#%30
	inc	r14,#1
	dec	r12,#1
	jr	L04d4
L04e4:
	ldb	@r14,#%2E
	inc	r14,#1
	jr	L04f6
L04ec:
	ldb	rl2,@r13
	ldb	@r14,rl2
	inc	r13,#1
	inc	r14,#1
	inc	r12,#1
L04f6:
	testb	@r13
	jr	ne,L04ec
	cp	r11,#%0000
	jr	le,L0524
	ldb	@r14,#%65
	inc	r14,#1
	dec	%0018(r15),#1
	ld	r5,%0018(r15)
	exts	rr4
	ld	r6,#%FFF6
	ld	r7,r14
	call	__cnvt
	ld	r12,r2
	ld	r2,r14
	add	r2,r12
	clrb	@r2
	jr	L054e
L0524:
	cp	r11,#%0000
	jr	ge,L054a
	clrb	@r14
	cpb	%0003(r15),#%67
	jr	eq,L0538
	jr	L054e
L0536:
	clrb	@r14
L0538:
	dec	r14,#1
	ldb	rl2,@r14
	cpb	rl2,#%30
	jr	eq,L0536
	cpb	@r14,#%2E
	jr	eq,L054c
	jr	L054e
L054a:
	dec	r14,#1
L054c:
	clrb	@r14
L054e:
	ld	r2,%0004(r15)
	ldm	r11,%001E(r15),#4
	add	r15,#%0026
	ret
	.psec
	.data
D0000:
	.byte	%00,%00,%00,%01,%00,%02
	.addr	L0310
	.addr	L0310
D000a:
	.addr	L0326
D000c:
	.byte	%49,%4e,%46,%49,%4e,%49,%54,%59
	.byte	%00
D0015:
	.byte	%4e,%41,%4e,%28,%7e,%7e,%7e,%7e
	.byte	%7e,%7e,%29,%00,%00

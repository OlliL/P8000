/* fltioc 0_5: cut from /usr/bin/pack by host/recon/libc.py cut; fltioc 0_1 with __fltuse as a ret of its own in front of __inflt and two reloads less (ld r3,4(r15); ld r2,2(r15)) */
	.extern	__cnvt, __ctype, __filbuf, _atof, _ecvt, _strcpy, _ungetc
	.psec
	.code
__fltuse::
	ret
__inflt::
	sub	r15,#%0096
	ldm	%008C(r15),r10,#5
	ldm	%0000(r15),r3,#5
	lda	r2,%000C(r15)
	ld	r14,r2
	ldk	r10,#0
	ld	r11,r10
	ld	r12,r10
	cp	r6,#%007E
	jr	le,L002a
	ld	%0006(r15),#%007E
L002a:
	ld	r2,%0002(r15)
	dec	%0002(r2),#1
	ld	r2,%0002(r2)
	cp	r2,#%0000
	jr	lt,L0050
	ld	r2,%0002(r15)
	inc	@r2,#1
	ld	r2,@r2
	dec	r2,#1
	ldb	rl2,@r2
	extsb	r2
	and	r2,#%00FF
	jr	L0058
L0050:
	ld	r7,%0002(r15)
	call	__filbuf
L0058:
	ldb	%000B(r15),rl2
	cpb	rl2,#%20
	jr	eq,L002a
	cpb	rl2,#%09
	jr	eq,L002a
	cpb	rl2,#%0A
	jr	eq,L002a
	cpb	rl2,#%2D
	jr	ne,L00b0
	ldb	@r14,rl2
	inc	r14,#1
	ld	r2,%0002(r15)
	dec	%0002(r2),#1
	ld	r2,%0002(r2)
	cp	r2,#%0000
	jr	lt,L009e
	ld	r2,%0002(r15)
	inc	@r2,#1
	ld	r2,@r2
	dec	r2,#1
	ldb	rl2,@r2
	extsb	r2
	and	r2,#%00FF
	jr	L00a6
L009e:
	ld	r7,%0002(r15)
	call	__filbuf
L00a6:
	ldb	%000B(r15),rl2
	dec	%0006(r15),#1
	jr	L00ee
L00b0:
	cpb	%000B(r15),#%2B
	jr	ne,L00ee
	dec	%0006(r15),#1
	ld	r2,%0002(r15)
	dec	%0002(r2),#1
	ld	r2,%0002(r2)
	cp	r2,#%0000
	jr	lt,L00e2
	ld	r2,%0002(r15)
	inc	@r2,#1
	ld	r2,@r2
	dec	r2,#1
	ldb	rl2,@r2
	extsb	r2
	and	r2,#%00FF
	jr	L00ea
L00e2:
	ld	r7,%0002(r15)
	call	__filbuf
L00ea:
	ldb	%000B(r15),rl2
L00ee:
	cpb	%000B(r15),#%49
	jr	eq,L0100
	cpb	%000B(r15),#%4E
	jp	ne,L0252
L0100:
	cpb	%000B(r15),#%49
	jr	ne,L010e
	ld	r2,#D0000
	jr	L0112
L010e:
	ld	r2,#D0009
L0112:
	ld	r13,r2
	jr	L0164
L0116:
	testb	@r13
	jr	eq,L0178
	ldb	rl2,@r13
	cpb	rl2,%000B(r15)
	jr	eq,L0128
	cpb	@r13,#%7E
	jr	ne,L0178
L0128:
	ldb	rl2,%000B(r15)
	ldb	@r14,rl2
	inc	r14,#1
	inc	r13,#1
	ld	r2,%0002(r15)
	dec	%0002(r2),#1
	ld	r2,%0002(r2)
	cp	r2,#%0000
	jr	lt,L0158
	ld	r2,%0002(r15)
	inc	@r2,#1
	ld	r2,@r2
	dec	r2,#1
	ldb	rl2,@r2
	extsb	r2
	and	r2,#%00FF
	jr	L0160
L0158:
	ld	r7,%0002(r15)
	call	__filbuf
L0160:
	ldb	%000B(r15),rl2
L0164:
	dec	%0006(r15),#1
	cp	%0006(r15),#%0000
	jr	lt,L0178
	cpb	%FFFF(r14),#%29
	jr	ne,L0116
L0178:
	cpb	%000B(r15),#%FF
	jr	eq,L0272
	ldb	rl7,%000B(r15)
	extsb	r7
	ld	r6,%0002(r15)
	call	_ungetc
	ld	r2,%0000(r15)
	clr	@r2
	jr	L027a
L0196:
	test	r10
	jr	ne,L01d6
	test	r11
	jr	ne,L01d6
	inc	r10,#1
L01a0:
	ldb	rl2,%000B(r15)
	ldb	@r14,rl2
	inc	r14,#1
	ld	r2,%0002(r15)
	dec	%0002(r2),#1
	ld	r2,%0002(r2)
	cp	r2,#%0000
	jr	lt,L0246
	ld	r2,%0002(r15)
	inc	@r2,#1
	ld	r2,@r2
	dec	r2,#1
	ldb	rl2,@r2
	extsb	r2
	and	r2,#%00FF
	jr	L024e
L01ce:
	cpb	%000B(r15),#%2E
	jr	eq,L0196
L01d6:
	cpb	%000B(r15),#%65
	jr	eq,L01e6
	cpb	%000B(r15),#%45
	jr	ne,L0178
L01e6:
	test	r11
	jr	ne,L0178
	test	r12
	jr	eq,L0178
	inc	r11,#1
	ldb	rl2,%000B(r15)
	ldb	@r14,rl2
	inc	r14,#1
	ld	r2,%0002(r15)
	dec	%0002(r2),#1
	ld	r2,%0002(r2)
	cp	r2,#%0000
	jr	lt,L021e
	ld	r2,%0002(r15)
	inc	@r2,#1
	ld	r2,@r2
	dec	r2,#1
	ldb	rl2,@r2
	extsb	r2
	and	r2,#%00FF
	jr	L0226
L021e:
	ld	r7,%0002(r15)
	call	__filbuf
L0226:
	ldb	%000B(r15),rl2
	cpb	rl2,#%2B
	jr	eq,L01a0
	cpb	rl2,#%2D
	jr	eq,L01a0
	cpb	rl2,#%30
	jr	lt,L0178
	extsb	r2
	cp	r2,#%0039
	jr	le,L01a0
	jr	L0178
L0246:
	ld	r7,%0002(r15)
	call	__filbuf
L024e:
	ldb	%000B(r15),rl2
L0252:
	dec	%0006(r15),#1
	cp	%0006(r15),#%0000
	jr	lt,L0178
	ldb	rl2,%000B(r15)
	extsb	r2
	ldb	rl2,__ctype+1(r2)
	extsb	r2
	bit	r2,#2
	jr	eq,L01ce
	inc	r12,#1
	jr	L01a0
L0272:
	ld	r2,%0000(r15)
	ld	@r2,#%0001
L027a:
	test	%0008(r15)
	jr	eq,L0288
	lda	r2,%000C(r15)
	cp	r14,r2
	jr	ne,L028c
L0288:
	sub	r2,r2
	jr	L02d8
L028c:
	clrb	@r14
	inc	r14,#1
	ld	r2,%0004(r15)
	test	r2
	jr	eq,L02a8
	cp	r2,#%0001
	jr	eq,L02a8
	cp	r2,#%0002
	jr	eq,L02c0
L02a4:
	ldk	r2,#1
	jr	L02d8
L02a8:
	lda	r7,%000C(r15)
	call	_atof
	.word	%8F08,%8403
	ld	r2,%0008(r15)
	ld	r2,@r2
	.word	%0F2C,%8001
	jr	L02a4
L02c0:
	lda	r7,%000C(r15)
	call	_atof
	.word	%8F08,%8403
	ld	r2,%0008(r15)
	ld	r2,@r2
	.word	%0F2C,%8003
	jr	L02a4
L02d8:
	ldm	r10,%008C(r15),#5
	add	r15,#%0096
	ret
	dec	r15,#14
	ldl	%0002(r15),rr2
	ldm	%0006(r15),r4,#4
	ld	r0,#%0067
	ld	@r15,r0
	ldm	r4,%0006(r15),#4
	calr	__fegcvt
	inc	r15,#14
	ret
	dec	r15,#14
	ldl	%0002(r15),rr2
	ldm	%0006(r15),r4,#4
	ldb	rl0,%0011(r15)
	extsb	r0
	ld	@r15,r0
	ldm	r4,%0006(r15),#4
	calr	__fegcvt
	inc	r15,#14
	ret
__fegcvt::
	sub	r15,#%001A
	ldm	%0012(r15),r11,#4
	ldl	%0002(r15),rr2
	ldm	%0006(r15),r4,#4
	ld	r14,r2
	cp	r3,#%0000
	jr	ge,L0344
	ld	%0004(r15),#%0006
L0344:
	cpb	%001D(r15),#%66
	jr	ne,L0354
	ld	r3,%0004(r15)
	neg	r3
	jr	L035a
L0354:
	ld	r3,%0004(r15)
	inc	r3,#1
L035a:
	ld	r11,r3
	lda	r3,%0010(r15)
	ld	@r15,r3
	lda	r2,%000E(r15)
	ld	r3,r11
	ldm	r4,%0006(r15),#4
	call	_ecvt
	ld	r13,r2
	test	%0010(r15)
	jr	eq,L0380
	ldb	@r14,#%2D
	inc	r14,#1
L0380:
	cpb	@r13,#%39
	jr	le,L0392
	ld	r7,r14
	ld	r6,r13
	call	_strcpy
	jp	L04e8
L0392:
	cpb	%001D(r15),#%67
	jr	ne,L03f2
	ld	r2,%0004(r15)
	neg	r2
	ld	r1,r2
	exts	rr0
	div	rr0,#%0002
	cp	r1,%000E(r15)
	jr	gt,L03f2
	cp	%0004(r15),#%0006
	jr	ge,L03ba
	ldk	r2,#6
	jr	L03be
L03ba:
	ld	r2,%0004(r15)
L03be:
	cp	r2,%000E(r15)
	jr	lt,L03f2
	ld	r2,%000E(r15)
	add	r2,%0004(r15)
	cp	r2,#%0013
	jr	gt,L03f2
	ld	r2,%0004(r15)
	neg	r2
	ld	r11,r2
	lda	r2,%0010(r15)
	ld	@r15,r2
	lda	r2,%000E(r15)
	ld	r3,r11
	ldm	r4,%0006(r15),#4
	call	_ecvt
	ld	r13,r2
L03f2:
	cpb	@r13,#%30
	jr	ne,L0442
	testb	%0001(r13)
	jr	ne,L0442
	cpb	%001D(r15),#%67
	jr	ne,L0420
	ldk	r11,#0
L0408:
	ldk	r12,#1
L040a:
	cp	r12,#%0000
	jr	le,L046e
	testb	@r13
	jr	eq,L046e
	ldb	rl2,@r13
	ldb	@r14,rl2
	inc	r13,#1
	inc	r14,#1
	dec	r12,#1
	jr	L040a
L0420:
	cpb	%001D(r15),#%66
	jr	ne,L0432
	ldk	r2,#1
	sub	r2,%0004(r15)
	ld	r12,r2
	jr	L044c
L0432:
	ldk	r2,#1
	sub	r2,%0004(r15)
	ld	r12,r2
	ld	%000E(r15),#%0001
	jr	L044c
L0442:
	cp	r11,#%0000
	jr	gt,L0408
	ld	r12,%000E(r15)
L044c:
	cp	r12,#%0000
	jr	gt,L040a
	ldb	@r14,#%30
	inc	r14,#1
	ldb	@r14,#%2E
	inc	r14,#1
L045e:
	cp	r12,#%0000
	jr	ge,L0490
	ldb	@r14,#%30
	inc	r14,#1
	inc	r12,#1
	jr	L045e
L046e:
	cp	r12,#%0000
	jr	le,L047e
	ldb	@r14,#%30
	inc	r14,#1
	dec	r12,#1
	jr	L046e
L047e:
	ldb	@r14,#%2E
	inc	r14,#1
	jr	L0490
L0486:
	ldb	rl2,@r13
	ldb	@r14,rl2
	inc	r13,#1
	inc	r14,#1
	inc	r12,#1
L0490:
	testb	@r13
	jr	ne,L0486
	cp	r11,#%0000
	jr	le,L04be
	ldb	@r14,#%65
	inc	r14,#1
	dec	%000E(r15),#1
	ld	r5,%000E(r15)
	exts	rr4
	ld	r6,#%FFF6
	ld	r7,r14
	call	__cnvt
	ld	r12,r2
	ld	r2,r14
	add	r2,r12
	clrb	@r2
	jr	L04e8
L04be:
	cp	r11,#%0000
	jr	ge,L04e4
	clrb	@r14
	cpb	%001D(r15),#%67
	jr	eq,L04d2
	jr	L04e8
L04d0:
	clrb	@r14
L04d2:
	dec	r14,#1
	ldb	rl2,@r14
	cpb	rl2,#%30
	jr	eq,L04d0
	cpb	@r14,#%2E
	jr	eq,L04e6
	jr	L04e8
L04e4:
	dec	r14,#1
L04e6:
	clrb	@r14
L04e8:
	ld	r2,%0002(r15)
	ldm	r11,%0012(r15),#4
	add	r15,#%001A
	ret
	.psec
	.data
D0000:
	.byte	%49,%4e,%46,%49,%4e,%49,%54,%59
	.byte	%00
D0009:
	.byte	%4e,%41,%4e,%28,%7e,%7e,%7e,%7e
	.byte	%7e,%7e,%29,%00,%00

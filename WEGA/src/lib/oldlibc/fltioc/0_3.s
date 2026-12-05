/* fltioc 0_3: cut from /usr/lib/acct/acctcon1 by host/recon/libc.py cut; in no other version */
	.extern	__cnvt, __ctype, __filbuf, _atof, _ecvt, _strcpy, _ungetc
	.psec
	.code
__fltuse::
	ret
__inflt::
	sub	r15,#%00A2
	ldm	%0098(r15),r10,#5
	ldm	@r15,r3,#5
	lda	r2,%0016(r15)
	ld	r14,r2
	ldk	r10,#0
	ld	r11,r10
	ld	r12,r10
	cp	r6,#%007E
	jr	le,L0028
	ld	%0006(r15),#%007E
L0028:
	ld	r2,%0002(r15)
	dec	%0002(r2),#1
	ld	r3,%0002(r2)
	cp	r3,#%0000
	jr	lt,L004e
	ld	r2,%0002(r15)
	inc	@r2,#1
	ld	r3,@r2
	dec	r3,#1
	ldb	rl2,@r3
	extsb	r2
	and	r2,#%00FF
	jr	L0056
L004e:
	ld	r7,%0002(r15)
	call	__filbuf
L0056:
	ldb	%000B(r15),rl2
	cpb	rl2,#%20
	jr	eq,L0028
	cpb	rl2,#%09
	jr	eq,L0028
	cpb	rl2,#%0A
	jr	eq,L0028
	cpb	rl2,#%2D
	jr	ne,L00ae
	ldb	@r14,rl2
	inc	r14,#1
	ld	r2,%0002(r15)
	dec	%0002(r2),#1
	ld	r3,%0002(r2)
	cp	r3,#%0000
	jr	lt,L009c
	ld	r2,%0002(r15)
	inc	@r2,#1
	ld	r3,@r2
	dec	r3,#1
	ldb	rl2,@r3
	extsb	r2
	and	r2,#%00FF
	jr	L00a4
L009c:
	ld	r7,%0002(r15)
	call	__filbuf
L00a4:
	ldb	%000B(r15),rl2
	dec	%0006(r15),#1
	jr	L00ec
L00ae:
	cpb	%000B(r15),#%2B
	jr	ne,L00ec
	dec	%0006(r15),#1
	ld	r2,%0002(r15)
	dec	%0002(r2),#1
	ld	r3,%0002(r2)
	cp	r3,#%0000
	jr	lt,L00e0
	ld	r2,%0002(r15)
	inc	@r2,#1
	ld	r3,@r2
	dec	r3,#1
	ldb	rl2,@r3
	extsb	r2
	and	r2,#%00FF
	jr	L00e8
L00e0:
	ld	r7,%0002(r15)
	call	__filbuf
L00e8:
	ldb	%000B(r15),rl2
L00ec:
	cpb	%000B(r15),#%49
	jr	eq,L00fe
	cpb	%000B(r15),#%4E
	jp	ne,L0250
L00fe:
	cpb	%000B(r15),#%49
	jr	ne,L010c
	ld	r2,#D000c
	jr	L0110
L010c:
	ld	r2,#D0015
L0110:
	ld	r13,r2
	jr	L0162
L0114:
	testb	@r13
	jr	eq,L0176
	ldb	rl2,@r13
	cpb	rl2,%000B(r15)
	jr	eq,L0126
	cpb	@r13,#%7E
	jr	ne,L0176
L0126:
	ldb	rl2,%000B(r15)
	ldb	@r14,rl2
	inc	r14,#1
	inc	r13,#1
	ld	r2,%0002(r15)
	dec	%0002(r2),#1
	ld	r3,%0002(r2)
	cp	r3,#%0000
	jr	lt,L0156
	ld	r2,%0002(r15)
	inc	@r2,#1
	ld	r3,@r2
	dec	r3,#1
	ldb	rl2,@r3
	extsb	r2
	and	r2,#%00FF
	jr	L015e
L0156:
	ld	r7,%0002(r15)
	call	__filbuf
L015e:
	ldb	%000B(r15),rl2
L0162:
	dec	%0006(r15),#1
	cp	%0006(r15),#%0000
	jr	lt,L0176
	cpb	%FFFF(r14),#%29
	jr	ne,L0114
L0176:
	cpb	%000B(r15),#%FF
	jr	eq,L0270
	ldb	rl7,%000B(r15)
	extsb	r7
	ld	r6,%0002(r15)
	call	_ungetc
	ld	r2,%0000(r15)
	clr	@r2
	jr	L0278
L0194:
	test	r10
	jr	ne,L01d4
	test	r11
	jr	ne,L01d4
	inc	r10,#1
L019e:
	ldb	rl2,%000B(r15)
	ldb	@r14,rl2
	inc	r14,#1
	ld	r2,%0002(r15)
	dec	%0002(r2),#1
	ld	r3,%0002(r2)
	cp	r3,#%0000
	jr	lt,L0244
	ld	r2,%0002(r15)
	inc	@r2,#1
	ld	r3,@r2
	dec	r3,#1
	ldb	rl2,@r3
	extsb	r2
	and	r2,#%00FF
	jr	L024c
L01cc:
	cpb	%000B(r15),#%2E
	jr	eq,L0194
L01d4:
	cpb	%000B(r15),#%65
	jr	eq,L01e4
	cpb	%000B(r15),#%45
	jr	ne,L0176
L01e4:
	test	r11
	jr	ne,L0176
	test	r12
	jr	eq,L0176
	inc	r11,#1
	ldb	rl2,%000B(r15)
	ldb	@r14,rl2
	inc	r14,#1
	ld	r2,%0002(r15)
	dec	%0002(r2),#1
	ld	r3,%0002(r2)
	cp	r3,#%0000
	jr	lt,L021c
	ld	r2,%0002(r15)
	inc	@r2,#1
	ld	r3,@r2
	dec	r3,#1
	ldb	rl2,@r3
	extsb	r2
	and	r2,#%00FF
	jr	L0224
L021c:
	ld	r7,%0002(r15)
	call	__filbuf
L0224:
	ldb	%000B(r15),rl2
	cpb	rl2,#%2B
	jr	eq,L019e
	cpb	rl2,#%2D
	jr	eq,L019e
	cpb	rl2,#%30
	jr	lt,L0176
	extsb	r2
	cp	r2,#%0039
	jr	le,L019e
	jr	L0176
L0244:
	ld	r7,%0002(r15)
	call	__filbuf
L024c:
	ldb	%000B(r15),rl2
L0250:
	dec	%0006(r15),#1
	cp	%0006(r15),#%0000
	jr	lt,L0176
	ldb	rl2,%000B(r15)
	extsb	r2
	ldb	rl3,__ctype+1(r2)
	extsb	r3
	bit	r3,#2
	jr	eq,L01cc
	inc	r12,#1
	jr	L019e
L0270:
	ld	r2,%0000(r15)
	ld	@r2,#%0001
L0278:
	test	%0008(r15)
	jr	eq,L0286
	lda	r2,%0016(r15)
	cp	r14,r2
	jr	ne,L028a
L0286:
	sub	r2,r2
	jr	L02d4
L028a:
	clrb	@r14
	inc	r14,#1
	ld	r2,%0004(r15)
	ld	r3,#D0000
	ld	r4,#%0003
	cpir	r2,@r3,r4,eq
	jr	ne,L02bc
	add	r4,r4
	neg	r4
	ld	r2,D000a(r4)
	jp	@r2
L02aa:
	lda	r7,%0016(r15)
	call	_atof
	ld	r2,%0008(r15)
	ld	r3,@r2
	.word	%0F3C,%8001
L02bc:
	ldk	r2,#1
	jr	L02d4
L02c0:
	lda	r7,%0016(r15)
	call	_atof
	ld	r2,%0008(r15)
	ld	r3,@r2
	.word	%0F3C,%8003
	jr	L02bc
L02d4:
	ldm	r10,%0098(r15),#5
	add	r15,#%00A2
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
	sub	r15,#%0024
	ldm	%001C(r15),r11,#4
	.word	%4FFC,%8303,%0006
	ldm	@r15,r5,#3
	ld	r14,r6
	cp	r7,#%0000
	jr	ge,L0344
	ld	%0004(r15),#%0006
L0344:
	cpb	%0001(r15),#%66
	jr	ne,L0354
	ld	r2,%0004(r15)
	neg	r2
	jr	L035a
L0354:
	ld	r2,%0004(r15)
	inc	r2,#1
L035a:
	ld	r11,r2
	lda	r6,%0016(r15)
	lda	r5,%0018(r15)
	.word	%4FF4,%8303,%0006
	ld	r7,r11
	call	_ecvt
	ld	r13,r2
	test	%0018(r15)
	jr	eq,L037e
	ldb	@r14,#%2D
	inc	r14,#1
L037e:
	cpb	@r13,#%39
	jr	le,L0390
	ld	r7,r14
	ld	r6,r13
	call	_strcpy
	jp	L04e4
L0390:
	cpb	%0001(r15),#%67
	jr	ne,L03ee
	ld	r2,%0004(r15)
	neg	r2
	ld	r5,r2
	exts	rr4
	div	rr4,#%0002
	cp	r5,%0016(r15)
	jr	gt,L03ee
	cp	%0004(r15),#%0006
	jr	ge,L03b8
	ldk	r2,#6
	jr	L03bc
L03b8:
	ld	r2,%0004(r15)
L03bc:
	cp	r2,%0016(r15)
	jr	lt,L03ee
	ld	r3,%0016(r15)
	add	r3,%0004(r15)
	cp	r3,#%0013
	jr	gt,L03ee
	ld	r2,%0004(r15)
	neg	r2
	ld	r11,r2
	lda	r6,%0016(r15)
	lda	r5,%0018(r15)
	.word	%4FF4,%8303,%0006
	ld	r7,r11
	call	_ecvt
	ld	r13,r2
L03ee:
	cpb	@r13,#%30
	jr	ne,L043e
	testb	%0001(r13)
	jr	ne,L043e
	cpb	%0001(r15),#%67
	jr	ne,L041c
	ldk	r11,#0
L0404:
	ldk	r12,#1
L0406:
	cp	r12,#%0000
	jr	le,L046a
	testb	@r13
	jr	eq,L046a
	ldb	rl2,@r13
	ldb	@r14,rl2
	inc	r13,#1
	inc	r14,#1
	dec	r12,#1
	jr	L0406
L041c:
	cpb	%0001(r15),#%66
	jr	ne,L042e
	ldk	r2,#1
	sub	r2,%0004(r15)
	ld	r12,r2
	jr	L0448
L042e:
	ldk	r2,#1
	sub	r2,%0004(r15)
	ld	r12,r2
	ld	%0016(r15),#%0001
	jr	L0448
L043e:
	cp	r11,#%0000
	jr	gt,L0404
	ld	r12,%0016(r15)
L0448:
	cp	r12,#%0000
	jr	gt,L0406
	ldb	@r14,#%30
	inc	r14,#1
	ldb	@r14,#%2E
	inc	r14,#1
L045a:
	cp	r12,#%0000
	jr	ge,L048c
	ldb	@r14,#%30
	inc	r14,#1
	inc	r12,#1
	jr	L045a
L046a:
	cp	r12,#%0000
	jr	le,L047a
	ldb	@r14,#%30
	inc	r14,#1
	dec	r12,#1
	jr	L046a
L047a:
	ldb	@r14,#%2E
	inc	r14,#1
	jr	L048c
L0482:
	ldb	rl2,@r13
	ldb	@r14,rl2
	inc	r13,#1
	inc	r14,#1
	inc	r12,#1
L048c:
	testb	@r13
	jr	ne,L0482
	cp	r11,#%0000
	jr	le,L04ba
	ldb	@r14,#%65
	inc	r14,#1
	dec	%0016(r15),#1
	ld	r5,%0016(r15)
	exts	rr4
	ld	r6,#%FFF6
	ld	r7,r14
	call	__cnvt
	ld	r12,r2
	ld	r2,r14
	add	r2,r12
	clrb	@r2
	jr	L04e4
L04ba:
	cp	r11,#%0000
	jr	ge,L04e0
	clrb	@r14
	cpb	%0001(r15),#%67
	jr	eq,L04ce
	jr	L04e4
L04cc:
	clrb	@r14
L04ce:
	dec	r14,#1
	ldb	rl2,@r14
	cpb	rl2,#%30
	jr	eq,L04cc
	cpb	@r14,#%2E
	jr	eq,L04e2
	jr	L04e4
L04e0:
	dec	r14,#1
L04e2:
	clrb	@r14
L04e4:
	ld	r2,%0002(r15)
	ldm	r11,%001C(r15),#4
	add	r15,#%0024
	ret
	.psec
	.data
D0000:
	.byte	%00,%00,%00,%01,%00,%02
	.addr	L02aa
	.addr	L02aa
D000a:
	.addr	L02c0
D000c:
	.byte	%49,%4e,%46,%49,%4e,%49,%54,%59
	.byte	%00
D0015:
	.byte	%4e,%41,%4e,%28,%7e,%7e,%7e,%7e
	.byte	%7e,%7e,%29,%00,%00

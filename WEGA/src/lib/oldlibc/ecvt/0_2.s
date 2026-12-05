/* ecvt 0_2: cut from /usr/lib/acct/acctcon2 by host/recon/libc.py cut; in no other version */
	.extern	__pow10
	.psec
	.code
_ecvt::
	call	__cvt
	ret
_fcvt::
	neg	r7
	call	__cvt
	ret
__cvt::
	dec	r15,#12
	ldm	@r15,r8,#6
	ld	r3,r5
	ld	r5,r6
	clr	@r3
	clr	@r5
	.word	%8F30,%8804
	bit	r8,#15
	jr	eq,L002a
	set	@r3,#0
	.word	%8E34,%8380
L002a:
	res	r8,#15
	cp	r8,#%7FFF
	jr	ne,L008c
	or	r9,r10
	or	r9,r11
	or	r9,r12
	jr	ne,L004c
	lda	r3,D0000
	lda	r5,D0020
	ldk	r1,#4
	ldirb	@r3,@r5,r1
	jp	L019e
L004c:
	lda	r3,D0000
	lda	r5,D0024
	ldk	r1,#4
	ldirb	@r3,@r5,r1
	.word	%8F30,%8401
	res	r4,#7
	ldk	r1,#6
L0062:
	subb	rh4,rh4
	rldb	rh4,rl4
	rldb	rl4,rh5
	rldb	rh5,rl5
	cpb	rh4,#%09
	jr	gt,L0076
	orb	rh4,#%30
	jr	L007a
L0076:
	addb	rh4,#%36
L007a:
	ldb	@r3,rh4
	inc	r3,#1
	djnz	r1,L0062
	ldb	@r3,#%29
	inc	r3,#1
	clrb	@r3
	jp	L019e
L008c:
	.word	%8E30,%0010
	jr	ne,L009e
L0092:
	ld	r2,#%3000
	ld	D0000,r2
	jp	L019e
L009e:
	pushl	@r15,rr4
	dec	r15,#10
	.word	%0FFC,%8504
	dec	r15,#10
	.word	%0FFC,%8404
	.word	%8E44,%8300
	sub	r6,r6
	or	r7,r7
	jr	le,L00d0
	.word	%8F30,%8004
	sub	r0,#%3FFF
	bit	r1,#15
	jr	ne,L00c4
	sub	r1,r1
L00c4:
	add	r1,r1
	ldl	rr2,#%4D104D42
	multl	rq0,rr0
	ld	r6,r0
L00d0:
	ld	r5,r7
	or	r5,r5
	jr	gt,L00dc
	neg	r5
	ld	r4,r5
	jr	L00f0
L00dc:
	cp	r5,#%0013
	jr	le,L00e6
	ld	r5,#%0013
L00e6:
	sub	r5,r6
	dec	r5,#1
	ld	r4,r5
	jr	pl,L00f0
	neg	r4
L00f0:
	pushl	@r15,rr6
	push	@r15,r5
	ld	r7,r4
	call	__pow10
	.word	%8E14,%8400
	pop	r5,@r15
	bit	r5,#15
	jr	ne,L010a
	.word	%8E14,%40B0
	jr	L010e
L010a:
	.word	%8E14,%40A0
L010e:
	.word	%8E14,%81D0
	.word	%8E54,%8100
	popl	rr6,@r15
	or	r7,r7
	jr	le,L013c
	pushl	@r15,rr6
	call	__pow10
	popl	rr6,@r15
	.word	%8E50,%4010
	jr	c,L013c
	jr	eq,L0130
	inc	r6,#1
	jr	L00d0
L0130:
	inc	r6,#1
	ldl	rr0,#%41200000
	.word	%8F58,%40A1
L013c:
	.word	%8E04,%8500
	.word	%0FF4,%8404
	inc	r15,#10
	.word	%0FF4,%8504
	inc	r15,#10
	.word	%8F00,%8014
	andb	rh0,#%0F
	lda	r11,D0000
	popl	rr8,@r15
	inc	r6,#1
	ld	@r9,r6
	or	r7,r7
	jr	gt,L0184
	.word	%8E00,%0010
	jr	eq,L0092
	sub	r6,r6
L016a:
	orb	rh0,rh0
	jr	ne,L0174
	calr	L01ac
	inc	r6,#1
	jr	L016a
L0174:
	sub	r6,#%0013
	sub	r7,r6
	ld	@r9,r7
	ld	r7,r6
	neg	r7
	sub	r6,r6
	jr	L018a
L0184:
	ld	r6,r7
	sub	r6,#%0013
L018a:
	orb	rh0,#%30
L018e:
	inc	r6,#1
	jr	le,L0196
	ldb	@r11,rh0
	inc	r11,#1
L0196:
	calr	L01ac
	cp	r6,r7
	jr	lt,L018e
	clrb	@r11
L019e:
	lda	r3,D0000
	ld	r2,r3
	ldm	r8,@r15,#6
	inc	r15,#12
	ret
L01ac:
	rldb	rh0,rl0
	rldb	rl0,rh1
	rldb	rh1,rl1
	rldb	rl1,rh2
	rldb	rh2,rl2
	rldb	rl2,rh3
	rldb	rh3,rl3
	rldb	rl3,rh4
	rldb	rh4,rl4
	ret
	.psec
	.data
D0000:
	.byte	%00,%00,%00,%00,%00,%00,%00,%00
	.byte	%00,%00,%00,%00,%00,%00,%00,%00
	.byte	%00,%00,%00,%00,%00,%00,%00,%00
	.byte	%00,%00,%00,%00,%00,%00,%00,%00
D0020:
	.byte	%49,%4e,%46,%00
D0024:
	.byte	%4e,%41,%4e,%28,%30,%30,%30,%30
	.byte	%30,%00

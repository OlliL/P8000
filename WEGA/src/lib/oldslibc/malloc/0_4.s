/* malloc 0_4: cut from /usr/bin/yacc by host/recon/libc.py cut -s (malloc, free, realloc; no calloc), data as in 0_3 */
	.seg
	.extern	_stkseg
	.extern	_ssgbrk
	.code

_malloc::
L6b22:
	sub	r15,#%0022
	ldm	_stkseg+22(r15),r8,#6
	ld	|_stkseg+0|(r15),r7
	ldl	rr2,D1efc
	testl	rr2
	jr	ne,L6bc0
	ldl	rr2,#D1f00
	or	r3,#%0001
	ldl	rr4,rr2
	and	r4,#%7F00
	ldl	D1efc,rr4
	ldl	rr2,#D1efc
	or	r3,#%0001
	ldl	rr4,rr2
	and	r4,#%7F00
	ldl	D1f00,rr4
	ldl	rr2,#D1f00
	ldl	D1f16,rr2
	and	r2,#%7F00
	ldl	D1f16,rr2
	ldl	D1f08,rr2
	ldl	rr4,#D1efc
	ldl	D1f16,rr4
	and	r4,#%7F00
	ldl	D1f16,rr4
	ldl	D1f04,rr4
	ldl	rr0,#D1f12
	ldl	D1f12,rr0
	ld	r6,D1f12
	and	r6,#%7FFF
	ldb	rl6,rh6
	clrb	rh6
	ld	D1f12,r6
L6bc0:
	ld	r2,|_stkseg+0|(r15)
	inc	r2,#11
	srl	r2,#2
	ld	|_stkseg+14|(r15),r2
	subl	rr8,rr8
	ldl	rr12,D1f04
L6bd6:
	clr	D1f10
L6bdc:
	ldl	rr2,@rr12
	ldk	r2,#0
	and	r3,#%0001
	testl	rr2
	jr	ne,L6c22
	ldl	rr8,rr12
	jr	L6bf0
L6bec:
	ldl	rr2,@rr10
	ldl	@rr12,rr2
L6bf0:
	ldl	rr10,@rr12
	ldl	rr2,@rr10
	ldk	r2,#0
	and	r3,#%0001
	testl	rr2
	jr	eq,L6bec
	ld	r2,|_stkseg+14|(r15)
	sla	r2,#2
	ldl	rr4,rr12
	add	r5,r2
	cpl	rr10,rr4
	jr	c,L6c22
	ld	r2,|_stkseg+14|(r15)
	sla	r2,#2
	ldl	rr4,rr12
	add	r5,r2
	cpl	rr12,rr4
	jp	ule,L6d46
L6c22:
	ldl	rr10,rr12
	ldl	rr2,@rr12
	and	r3,#%FFFE
	ldl	rr4,rr2
	and	r4,#%7F00
	ldl	rr12,rr4
	cpl	rr4,rr10
	jr	ugt,L6bdc
	cpl	rr10,D1f08
	jr	ne,L6c46
	cpl	rr4,D1f16
	jr	eq,L6c4e
L6c46:
	subl	rr2,rr2
	jp	L6d86
L6c4e:
	inc	D1f10,#1
	cp	D1f10,#%0001
	jr	ule,L6bdc
	testl	rr8
	jr	eq,L6c80
	ldl	rr2,@rr8
	cpl	rr2,D1f08
	jr	ne,L6c80
	ldl	rr2,D1f08
	sub	r3,r9
	sra	r3,#2
	ld	r2,|_stkseg+14|(r15)
	sub	r2,r3
	jr	L6c84
L6c80:
	ld	r2,|_stkseg+14|(r15)
L6c84:
	ld	|_stkseg+16|(r15),r2
	add	r2,#%0100
	ldb	rl2,rh2
	clrb	rh2
	ldb	rh2,rl2
	clrb	rl2
	ld	D1f10,r2
	ld	r7,D1f12
	sub	r6,r6
	call	_ssgbrk
	and	r2,#%7F00
	ldl	rr4,rr2
	and	r4,#%7F00
	ldl	rr10,rr4
	ld	r2,D1f10
	sla	r2,#2
	add	r5,r2
	cpl	rr10,rr4
	jr	ugt,L6c46
	ld	r6,D1f10
	sla	r6,#2
	ld	r7,D1f12
	call	_ssgbrk
	and	r2,#%7F00
	ldl	rr4,rr2
	and	r4,#%7F00
	ldl	rr10,rr4
	cpl	rr4,#%FFFFFFFF
	jr	eq,L6c46
	ldl	rr2,D1f08
	ldl	@rr2,rr4
	inc	r3,#4
	cpl	rr10,rr2
	jr	eq,L6d10
	ldl	rr2,D1f08
	ldl	rr4,@rr2
	or	r5,#%0001
	ldl	rr6,rr4
	and	r6,#%7F00
	ldl	@rr2,rr6
L6d10:
	ld	r2,D1f10
	sla	r2,#2
	ldl	rr4,rr10
	add	r5,r2
	dec	r5,#4
	ldl	@rr10,rr4
	ldl	D1f08,rr4
	ldl	rr2,#D1efc
	or	r3,#%0001
	ldl	rr4,rr2
	and	r4,#%7F00
	ldl	rr2,D1f08
	ldl	@rr2,rr4
	jp	L6bd6
L6d46:
	ldk	r2,#0
	ld	r3,|_stkseg+14|(r15)
	slal	rr2,#2
	ldl	rr4,rr12
	add	r5,r3
	ldl	D1f04,rr4
	cpl	rr10,D1f04
	jr	ule,L6d70
	ldl	rr2,rr4
	ldl	rr4,@rr2
	ldl	D1f0c,rr4
	ldl	rr6,@rr12
	ldl	@rr2,rr6
L6d70:
	ldl	rr2,D1f04
	or	r3,#%0001
	ldl	rr4,rr2
	and	r4,#%7F00
	ldl	@rr12,rr4
	ldl	rr2,rr12
	inc	r3,#4
L6d86:
	ldm	r8,_stkseg+22(r15),#6
	add	r15,#%0022
	ret
_free::
L6d94:
	dec	r15,#16
	ldm	_stkseg+8(r15),r10,#4
	ldl	rr12,rr6
	ldl	rr10,rr6
	dec	r11,#4
	ldl	D1f04,rr10
	ldl	rr2,@rr10
	and	r3,#%FFFE
	ldl	rr4,rr2
	and	r4,#%7F00
	ldl	@rr10,rr4
	ldm	r10,_stkseg+8(r15),#4
	inc	r15,#16
	ret
_realloc::
	sub	r15,#%0026
	ldm	_stkseg+28(r15),r9,#5
	ld	|_stkseg+0|(r15),r5
	ldl	rr12,rr6
	ldl	rr2,rr12(#%FFFC)
	ldk	r2,#0
	and	r3,#%0001
	testl	rr2
	jr	eq,L6de6
	calr	L6d94
L6de6:
	ldl	rr2,rr12(#%FFFC)
	sub	r3,r13
	sra	r3,#2
	ld	r5,r3
	exts	rr4
	ldl	|_stkseg+20|(r15),rr4
	ld	r7,|_stkseg+0|(r15)
	calr	L6b22
	and	r2,#%7F00
	ldl	rr4,rr2
	and	r4,#%7F00
	ldl	rr10,rr4
	testl	rr4
	jr	eq,L6e92
	cpl	rr4,rr12
	jr	eq,L6e92
	ldl	|_stkseg+10|(r15),rr12
	ldl	|_stkseg+14|(r15),rr4
	ld	r2,|_stkseg+0|(r15)
	inc	r2,#1
	srl	r2,#2
	ld	r9,r2
	ldk	r2,#0
	ld	r3,r9
	cpl	rr2,|_stkseg+20|(r15)
	jr	nc,L6e4c
	ld	r3,r9
	ldl	|_stkseg+20|(r15),rr2
	jr	L6e4c
L6e38:
	ldl	rr2,|_stkseg+10|(r15)
	ldl	rr4,|_stkseg+14|(r15)
	ldl	rr6,@rr2
	ldl	@rr4,rr6
	inc	|_stkseg+12|(r15),#4
	inc	|_stkseg+16|(r15),#4
L6e4c:
	ldl	rr2,|_stkseg+20|(r15)
	ldl	rr4,rr2
	subl	rr2,#%00000001
	ldl	|_stkseg+20|(r15),rr2
	testl	rr4
	jr	ne,L6e38
	cpl	rr10,rr12
	jr	nc,L6e92
	ld	r2,r9
	sla	r2,#2
	ldl	rr4,rr10
	add	r5,r2
	cpl	rr12,rr4
	jr	ugt,L6e92
	ld	r2,r9
	sla	r2,#2
	ldl	rr4,rr10
	add	r5,r2
	sub	r5,r13
	sra	r5,#2
	sla	r5,#2
	ldl	rr2,rr10
	add	r3,r5
	ldl	rr4,D1f0c
	ldl	@rr2,rr4
L6e92:
	ldl	rr2,rr10
	ldm	r9,_stkseg+28(r15),#5
	add	r15,#%0026
	ret

	.psec data
	.data
D1efc:
	.byte	%00
	.byte	%00
	.byte	%00
	.byte	%00
D1f00:
	.byte	%00
	.byte	%00
	.byte	%00
	.byte	%00
D1f04:
	.byte	%00
	.byte	%00
	.byte	%00
	.byte	%00
D1f08:
	.byte	%00
	.byte	%00
	.byte	%00
	.byte	%00
D1f0c:
	.byte	%00
	.byte	%00
	.byte	%00
	.byte	%00
D1f10:
	.byte	%00
	.byte	%00
D1f12:
	.byte	%00
	.byte	%00
	.byte	%00
	.byte	%00
D1f16:
	.byte	%00
	.byte	%00
	.byte	%00
	.byte	%00

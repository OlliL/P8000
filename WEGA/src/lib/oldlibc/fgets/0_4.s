/* fgets 0_4: cut from /usr/bin/checkeq by host/recon/libc.py cut (0_3 with a frame word more); in no other version */
	.extern	__filbuf
	.psec
	.code
_fgets::
	sub	r15,#%0014
	ldm	%000E(r15),r12,#3
	ldl	%0004(r15),rr6
	ld	r14,r5
	ld	r12,r7
L0012:
	dec	%0004(r15),#1
	cp	%0004(r15),#%0000
	jr	le,L0056
	dec	%0002(r14),#1
	cp	%0002(r14),#%0000
	jr	lt,L003a
	ld	r2,@r14
	ldb	rl3,@r2
	extsb	r3
	and	r3,#%00FF
	ld	@r15,r3
	inc	@r14,#1
	jr	L0042
L003a:
	ld	r7,r14
	call	__filbuf
	ld	@r15,r2
L0042:
	ld	r13,@r15
	cp	r13,#%0000
	jr	lt,L0056
	ld	r2,r13
	ldb	@r12,rl2
	inc	r12,#1
	cp	r13,#%000A
	jr	ne,L0012
L0056:
	cp	r13,#%0000
	jr	ge,L0066
	cp	r12,%0006(r15)
	jr	ne,L0066
	sub	r2,r2
	jr	L006e
L0066:
	clrb	@r12
	inc	r12,#1
	ld	r2,%0006(r15)
L006e:
	ldm	r12,%000E(r15),#3
	add	r15,#%0014
	ret

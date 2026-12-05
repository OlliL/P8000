/* calloc 0_4: cut from /usr/lib/acct/wtmpfix by host/recon/libc.py cut; in no other version */
	.extern	_free, _malloc
	.psec
	.code
_calloc::
	dec	r15,#16
	ldm	%000A(r15),r12,#3
	ldl	@r15,rr6
	ld	r3,%0002(r15)
	mult	rr2,r6
	ld	%0002(r15),r3
	ld	r7,r3
	call	_malloc
	ld	r14,r2
	test	r2
	jr	ne,L0024
	sub	r2,r2
	jr	L0042
L0024:
	ld	r13,r14
	ld	r2,%0002(r15)
	inc	r2,#1
	res	r2,#0
	rr	r2,#1
	ld	r12,r2
	jr	L0038
L0034:
	clr	@r13
	inc	r13,#2
L0038:
	dec	r12,#1
	cp	r12,#%0000
	jr	ge,L0034
	ld	r2,r14
L0042:
	ldm	r12,%000A(r15),#3
	inc	r15,#16
	ret
_cfree::
	dec	r15,#6
	ldm	@r15,r5,#3
	ld	r4,r7
	call	_free
	inc	r15,#6
	ret

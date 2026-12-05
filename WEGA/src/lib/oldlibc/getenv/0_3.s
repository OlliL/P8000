/* getenv 0_3: cut from /usr/lib/acct/wtmpfix by host/recon/libc.py cut; in no other version */
	.extern	_environ
	.psec
	.code
_getenv::
	dec	r15,#12
	ldm	%0006(r15),r12,#3
	ld	r14,r7
	ld	r13,_environ
	jr	L0022
L0010:
	ld	r6,r13
	inc	r13,#2
	ld	r7,@r6
	ld	r6,r7
	ld	r7,r14
	calr	L0032
	ld	r12,r2
	test	r2
	jr	ne,L0028
L0022:
	test	@r13
	jr	ne,L0010
	sub	r2,r2
L0028:
	ldm	r12,%0006(r15),#3
	inc	r15,#12
	ret
L0032:
	dec	r15,#8
	ld	r4,r6
	ld	r1,r7
L0038:
	ld	r2,r4
	inc	r4,#1
	ldb	rl3,@r2
	cpb	rl3,@r1
	jr	ne,L0052
	ld	r2,r1
	inc	r1,#1
	ldb	rl3,@r2
	cpb	rl3,#%3D
	jr	ne,L0038
L004e:
	ld	r2,r4
	jr	L0060
L0052:
	testb	@r1
	jr	ne,L005e
	cpb	%FFFF(r4),#%3D
	jr	eq,L004e
L005e:
	sub	r2,r2
L0060:
	inc	r15,#8
	ret

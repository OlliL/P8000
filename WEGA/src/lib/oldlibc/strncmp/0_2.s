/* strncmp 0_2: cut from /usr/lib/acct/acctdusg by host/recon/libc.py cut; in no other version */
	.psec
	.code
_strncmp::
	dec	r15,#14
	ld	%0008(r15),r12
	ld	r12,r5
	ld	r4,r6
	ld	r1,r7
L000c:
	dec	r12,#1
	cp	r12,#%0000
	jr	lt,L002c
	ld	r2,r4
	inc	r4,#1
	ldb	rl3,@r2
	cpb	rl3,@r1
	jr	ne,L002c
	ld	r2,r1
	inc	r1,#1
	ldb	rl3,@r2
	testb	rl3
	jr	ne,L000c
	sub	r2,r2
	jr	L0046
L002c:
	cp	r12,#%0000
	jr	ge,L0036
	clr	@r15
	jr	L0044
L0036:
	ldb	rl2,@r1
	extsb	r2
	dec	r4,#1
	ldb	rl3,@r4
	extsb	r3
	sub	r2,r3
	ld	@r15,r2
L0044:
	ld	r2,@r15
L0046:
	ld	r12,%0008(r15)
	inc	r15,#14
	ret

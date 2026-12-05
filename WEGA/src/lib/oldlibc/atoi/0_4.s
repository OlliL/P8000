/* atoi 0_4: cut from /usr/lib/acct/acctprc1 by host/recon/libc.py cut; in no other version */
	.psec
	.code
_atoi::
	dec	r15,#14
	ld	r1,r7
	ldk	r5,#0
	ldk	r6,#0
	jr	L0026
L000a:
	cpb	@r1,#%39
	jr	gt,L004e
	ld	r3,r5
	mult	rr2,#%000A
	ldb	rl2,@r1
	extsb	r2
	add	r3,r2
	sub	r3,#%0030
	ld	r5,r3
	jr	L0046
L0024:
	inc	r1,#1
L0026:
	ldb	rl3,@r1
	extsb	r3
	ld	r2,r3
	ld	r3,#D0000
	ld	r4,#%0004
	cpir	r2,@r3,r4,eq
	jr	ne,L0048
	add	r4,r4
	neg	r4
	ld	r2,D000e(r4)
	jp	@r2
L0044:
	inc	r6,#1
L0046:
	inc	r1,#1
L0048:
	cpb	@r1,#%30
	jr	ge,L000a
L004e:
	test	r6
	jr	eq,L005a
	ld	r2,r5
	neg	r2
	ld	@r15,r2
	jr	L005c
L005a:
	ld	@r15,r5
L005c:
	ld	r2,@r15
	inc	r15,#14
	ret
	.psec
	.data
D0000:
	.byte	%00,%09,%00,%20,%00,%2b,%00,%2d
	.addr	L0024
	.addr	L0024
	.addr	L0046
D000e:
	.addr	L0044

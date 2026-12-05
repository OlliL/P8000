/* fdopen 0_3: cut from /usr/lib/lp_nf (backend.c 2.6 01/24/83) by host/recon/libc.py cut (git b0d50b5f^); no compiler and no source form gives it */
	.extern	__findiop, _lseek
	.psec
	.code
_fdopen::
	dec	r15,#12
	ldm	%0008(r15),r13,#2
	ld	%0002(r15),r7
	ld	r14,r6
	call	__findiop
	ld	r13,r2
	test	r2
	jr	eq,L0084
	clr	%0002(r13)
	ldb	rl2,%0003(r15)
	ldb	%0007(r13),rl2
	ldb	rl3,@r14
	extsb	r3
	ld	r2,r3
	ld	r3,#D0000
	ld	r4,#%0003
	cpir	r2,@r3,r4,eq
	jr	ne,L0084
	add	r4,r4
	neg	r4
	ld	r2,D000a(r4)
	jp	@r2
L0042:
	setb	%0006(r13),#0
L0046:
	cpb	%0001(r14),#%2B
	jr	eq,L0056
	cpb	%0001(r14),#%77
	jr	ne,L006e
L0056:
	ldb	rl2,%0006(r13)
	andb	rl2,#%FC
	ldb	%0006(r13),rl2
	ldb	rl2,%0006(r13)
	orb	rl2,#%80
	ldb	%0006(r13),rl2
L006e:
	ld	r2,r13
	jr	L0086
L0072:
	ld	r7,%0002(r15)
	subl	rr4,rr4
	ldk	r3,#2
	call	_lseek
L007e:
	setb	%0006(r13),#1
	jr	L0046
L0084:
	sub	r2,r2
L0086:
	ldm	r13,%0008(r15),#2
	inc	r15,#12
	ret
	.psec
	.data
D0000:
	.byte	%00,%61,%00,%72,%00,%77
	.addr	L0072
	.addr	L0042
D000a:
	.addr	L007e

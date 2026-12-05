/* ftell 0_3: cut from /usr/lib/lp_nf (backend.c 2.6 01/24/83) by host/recon/libc.py cut (git b0d50b5f^); no compiler and no source form gives it */
	.extern	_lseek
	.psec
	.code
_ftell::
	dec	r15,#14
	ld	%000C(r15),r14
	ld	@r15,r7
	ld	r6,r7
	cp	%0002(r6),#%0000
	jr	ge,L0016
	clr	%0002(r7)
L0016:
	ld	r2,%0000(r15)
	ldb	rl3,%0006(r2)
	extsb	r3
	bit	r3,#0
	jr	eq,L0082
	ld	r3,%0002(r2)
	neg	r3
	ld	r14,r3
	jr	L0060
L002e:
	ldk	r14,#0
	ld	r2,%0000(r15)
	ldb	rl3,%0006(r2)
	extsb	r3
	bit	r3,#1
	jr	eq,L0060
	test	%0004(r2)
	jr	eq,L0060
	ldb	rl3,%0006(r2)
	extsb	r3
	and	r3,#%0004
	test	r3
	jr	ne,L0060
	ld	r2,%0000(r15)
	ld	r3,r2
	ld	r4,@r3
	sub	r4,%0004(r2)
	ld	r14,r4
L0060:
	ld	r7,%0000(r15)
	ldb	rl6,%0007(r7)
	ldb	rl7,rl6
	extsb	r7
	subl	rr4,rr4
	ldk	r3,#1
	call	_lseek
	ldl	%0002(r15),rr2
	cpl	rr2,#%00000000
	jr	ge,L009a
	jr	L00a6
L0082:
	ld	r2,%0000(r15)
	ldb	rl3,%0006(r2)
	extsb	r3
	and	r3,#%0082
	jr	ne,L002e
	ldl	rr2,#%FFFFFFFF
	jr	L00aa
L009a:
	ld	r3,r14
	exts	rr2
	addl	rr2,%0002(r15)
	ldl	%0002(r15),rr2
L00a6:
	ldl	rr2,%0002(r15)
L00aa:
	ld	r14,%000C(r15)
	inc	r15,#14
	ret

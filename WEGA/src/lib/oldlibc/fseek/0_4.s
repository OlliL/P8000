/* fseek 0_4: cut from /usr/lib/acct/acctwtmp by host/recon/libc.py cut; in no other version */
	.extern	_fflush, _lseek
	.psec
	.code
_fseek::
	sub	r15,#%0016
	ldm	%0012(r15),r13,#2
	ldm	%0002(r15),r3,#3
	ld	r14,r7
	resb	%0006(r14),#4
	ldb	rl2,%0006(r14)
	extsb	r2
	bit	r2,#0
	jr	eq,L00e2
	cp	r3,#%0002
	jr	ge,L00b2
	test	%0004(r14)
	jr	eq,L00b2
	ldb	rl2,%0006(r14)
	extsb	r2
	bit	r2,#2
	jr	ne,L00b2
	ld	r13,%0002(r14)
	ldl	%000E(r15),rr4
	test	r3
	jr	ne,L0060
	ldb	rl7,%0007(r14)
	extsb	r7
	subl	rr4,rr4
	ldk	r3,#1
	call	_lseek
	ld	r5,r13
	exts	rr4
	subl	rr4,rr2
	addl	rr4,%000E(r15)
	ldl	%000E(r15),rr4
	jr	L006e
L0060:
	ld	r3,r13
	exts	rr2
	ldl	rr4,%0004(r15)
	subl	rr4,rr2
	ldl	%0004(r15),rr4
L006e:
	ldb	rl2,%0006(r14)
	extsb	r2
	bit	r2,#7
	jr	ne,L00b2
	cp	r13,#%0000
	jr	le,L00b2
	ld	r3,r13
	exts	rr2
	cpl	rr2,%000E(r15)
	jr	lt,L00b2
	ld	r2,%0004(r14)
	sub	r2,@r14
	ld	r5,r2
	exts	rr4
	cpl	rr4,%000E(r15)
	jr	gt,L00b2
	ld	r2,%0010(r15)
	add	r2,@r14
	ld	@r14,r2
	ld	r2,%0010(r15)
	ld	r3,%0002(r14)
	sub	r3,r2
	ld	%0002(r14),r3
	sub	r2,r2
	jr	L0138
L00b2:
	ldb	rl2,%0006(r14)
	extsb	r2
	bit	r2,#7
	jr	eq,L00c6
	ld	r2,%0004(r14)
	ld	@r14,r2
	resb	%0006(r14),#0
L00c6:
	ldb	rl7,%0007(r14)
	extsb	r7
	ldl	rr4,%0004(r15)
	ld	r3,%0002(r15)
	call	_lseek
	ldl	%000E(r15),rr2
	clr	%0002(r14)
	jr	L0122
L00e2:
	ldb	rl2,%0006(r14)
	extsb	r2
	and	r2,#%0082
	jr	eq,L0122
	ld	r7,r14
	call	_fflush
	ldb	rl2,%0006(r14)
	extsb	r2
	bit	r2,#7
	jr	eq,L010c
	clr	%0002(r14)
	resb	%0006(r14),#1
	ld	r2,%0004(r14)
	ld	@r14,r2
L010c:
	ldb	rl7,%0007(r14)
	extsb	r7
	ldl	rr4,%0004(r15)
	ld	r3,%0002(r15)
	call	_lseek
	ldl	%000E(r15),rr2
L0122:
	ldl	rr2,%000E(r15)
	cpl	rr2,#%FFFFFFFF
	jr	ne,L0134
	ld	@r15,#%FFFF
	jr	L0136
L0134:
	clr	@r15
L0136:
	ld	r2,@r15
L0138:
	ldm	r13,%0012(r15),#2
	add	r15,#%0016
	ret

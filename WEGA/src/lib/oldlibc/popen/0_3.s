	.extern	__exit, _close, _dup2, _execl, _fclose, _fdopen, _fork, _pipe, _signal, _wait
	.psec
	.code
_popen::
	sub	r15,#%0016
	ldm	%0010(r15),r12,#3
	ldl	@r15,rr6
	lda	r7,%0004(r15)
	call	_pipe
	cp	r2,#%0000
	jr	ge,L001e
L001a:
	sub	r2,r2
	jr	L00b0
L001e:
	ld	r2,%0000(r15)
	cpb	@r2,#%72
	jr	ne,L002e
	ld	r3,%0004(r15)
	jr	L0032
L002e:
	ld	r3,%0006(r15)
L0032:
	ld	r14,r3
	ld	r2,%0000(r15)
	cpb	@r2,#%72
	jr	ne,L0044
	ld	r3,%0006(r15)
	jr	L0048
L0044:
	ld	r3,%0004(r15)
L0048:
	ld	r13,r3
	call	_fork
	ld	r12,r2
	test	r2
	jr	ne,L0092
	ld	r7,r14
	call	_close
	ld	r2,%0000(r15)
	cpb	@r2,#%72
	jr	ne,L0068
	ldk	r6,#1
	jr	L006a
L0068:
	sub	r6,r6
L006a:
	ld	r7,r13
	call	_dup2
	ld	r7,r13
	call	_close
	ld	r7,#D0028
	ld	r6,#D0030
	ld	r5,#D0033
	ld	r4,%0002(r15)
	sub	r3,r3
	call	_execl
	ldk	r7,#1
	call	__exit
L0092:
	cp	r12,#%FFFF
	jr	eq,L001a
	ld	r2,r14
	add	r2,r14
	ld	D0000(r2),r12
	ld	r7,r13
	call	_close
	ld	r7,r14
	ld	r6,%0000(r15)
	call	_fdopen
L00b0:
	ldm	r12,%0010(r15),#3
	add	r15,#%0016
	ret
_pclose::
	sub	r15,#%001A
	ldm	%0010(r15),r10,#5
	ld	@r15,r7
	ld	r6,r7
	ldb	rl2,%0007(r6)
	extsb	r2
	ld	r14,r2
	call	_fclose
	ldk	r7,#2
	ldk	r6,#1
	call	_signal
	ld	r11,r2
	ldk	r7,#3
	ldk	r6,#1
	call	_signal
	ld	r10,r2
	ldk	r7,#1
	ldk	r6,#1
	call	_signal
	ld	r12,r2
L00f4:
	lda	r7,%000C(r15)
	call	_wait
	ld	r13,r2
	ld	r3,r14
	add	r3,r14
	cp	r2,D0000(r3)
	jr	eq,L010e
	cp	r2,#%FFFF
	jr	ne,L00f4
L010e:
	cp	r13,#%FFFF
	jr	ne,L011a
	ld	%000C(r15),#%FFFF
L011a:
	ldk	r7,#2
	ld	r6,r11
	call	_signal
	ldk	r7,#3
	ld	r6,r10
	call	_signal
	ldk	r7,#1
	ld	r6,r12
	call	_signal
	ld	r2,%000C(r15)
	ldm	r10,%0010(r15),#5
	add	r15,#%001A
	ret
	.psec
	.data
D0000:
	.byte	%00,%00,%00,%00,%00,%00,%00,%00
	.byte	%00,%00,%00,%00,%00,%00,%00,%00
	.byte	%00,%00,%00,%00,%00,%00,%00,%00
	.byte	%00,%00,%00,%00,%00,%00,%00,%00
	.byte	%00,%00,%00,%00,%00,%00,%00,%00
D0028:
	.byte	%2f,%62,%69,%6e,%2f,%73,%68,%00
D0030:
	.byte	%73,%68,%00
D0033:
	.byte	%2d,%63,%00

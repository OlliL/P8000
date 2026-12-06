	.extern	_execvp
	.psec
	.code
_execlp::
	ex	r2,@r15
	push	@r15,r3
	push	@r15,r4
	push	@r15,r5
	push	@r15,r6
	ld	r6,r15
	push	@r15,r2
	call	_execvp
	ld	r1,@r15
	inc	r15,#10
	jp	@r1

/* pow10 0_1: cut from /usr/lib/acct/acctcon2 by host/recon/libc.py cut; in no other version */
	.psec
	.code
__pow10::
	dec	r15,#4
	.word	%0FFC,%C401
	.word	%8E04,%C640
	ldl	rr2,#%3F800000
	cp	r7,#%1388
	jr	c,L001e
	set	r2,#14
	.word	%8F08,%8201
	ret
L001e:
	.word	%8F08,%8201
	cp	r7,#%001B
	jr	le,L003e
	lda	r3,D0000
	ldk	r1,#8
L002e:
	pop	r0,@r3
	cp	r7,r0
	jr	c,L003a
	.word	%0F34,%40B4
	sub	r7,r0
L003a:
	inc	r3,#10
	djnz	r1,L002e
L003e:
	ldl	rr2,#%3F800000
	.word	%8F18,%8201
	ld	r2,#%4120
	.word	%8F28,%8201
	or	r7,r7
	jr	eq,L0066
L0054:
	bit	r7,#0
	jr	eq,L005c
	.word	%8E14,%42B0
L005c:
	.word	%8E24,%42B0
	res	r7,#0
	rr	r7,#1
	jr	ne,L0054
L0066:
	.word	%0FF4,%C401
	inc	r15,#4
	.word	%8E04,%41B0
	ret
	.psec
	.data
D0000:
	.byte	%0d,%80,%6c,%d7,%bf,%ce,%0f,%5a
	.byte	%b8,%a6,%76,%1e,%06,%c0,%55,%5d
	.byte	%9c,%b0,%0b,%fd,%6f,%02,%53,%39
	.byte	%03,%60,%4b,%25,%8d,%9e,%89,%d1
	.byte	%13,%46,%bd,%a5,%01,%b0,%45,%9a
	.byte	%86,%a3,%36,%4e,%a6,%2c,%67,%2d
	.byte	%00,%d8,%42,%cc,%b9,%a7,%4a,%06
	.byte	%37,%ce,%2e,%e1,%00,%6c,%41,%65
	.byte	%da,%01,%ee,%64,%1a,%70,%8d,%ea
	.byte	%00,%36,%40,%b2,%a7,%0c,%3c,%40
	.byte	%a6,%4e,%6c,%52,%00,%1b,%40,%58
	.byte	%ce,%cb,%8f,%27,%f4,%20,%0f,%3a

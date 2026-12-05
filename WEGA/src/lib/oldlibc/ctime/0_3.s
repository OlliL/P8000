/* ctime 0_3: cut from /usr/lib/lp (backend.c 2.5 11/22/82) by host/recon/libc.py cut (git b0d50b5f^), _tzname made symbolic; the size of ctime/0_1.c by ccv0, but other code */
	.comm	26, _cbuf
	.extern	_getenv
	.psec
	.code
_ctime::
	dec	r15,#4
	ld	%0000(r15),r7
	ld	r7,%0000(r15)
	calr	_localtime
	ld	%0002(r15),r2
	ld	r7,r2
	calr	_asctime
	inc	r15,#4
	ret
_localtime::
	dec	r15,#14
	ldm	%0006(r15),r11,#4
	ld	%0000(r15),r7
	calr	_tzset
	ld	r2,%0000(r15)
	ldl	rr2,@r2
	subl	rr2,_timezone
	ldl	%0002(r15),rr2
	lda	r7,%0002(r15)
	calr	_gmtime
	ld	r13,r2
	ld	r14,%000E(r13)
	ld	r12,#%0077
	ld	r11,#%012F
	cp	%000A(r13),#%004A
	jr	eq,L0058
	cp	%000A(r13),#%004B
	jr	ne,L0078
L0058:
	ld	r2,%000A(r13)
	sub	r2,#%004A
	sla	r2,#2
	ld	r12,_daytab(r2)
	ld	r2,%000A(r13)
	sub	r2,#%004A
	sla	r2,#2
	ld	r11,D0024(r2)
L0078:
	ld	r7,r13
	ld	r6,r12
	calr	_sunday
	ld	r12,r2
	ld	r7,r13
	ld	r6,r11
	calr	_sunday
	ld	r11,r2
	test	_daylight
	jr	eq,L00c8
	cp	r14,r12
	jr	gt,L009e
	cp	r14,r12
	jr	ne,L00c8
	cp	%0004(r13),#%0002
	jr	lt,L00c8
L009e:
	cp	r14,r11
	jr	lt,L00ae
	cp	r14,r11
	jr	ne,L00c8
	cp	%0004(r13),#%0001
	jr	ge,L00c8
L00ae:
	ldl	rr2,%0002(r15)
	addl	rr2,#%00000E10
	ldl	%0002(r15),rr2
	lda	r7,%0002(r15)
	calr	_gmtime
	ld	r13,r2
	inc	%0010(r13),#1
L00c8:
	ld	r2,r13
	ldm	r11,%0006(r15),#4
	inc	r15,#14
	ret
_sunday::
	dec	r15,#4
	ldm	%0000(r15),r13,#2
	ld	r14,r7
	ld	r13,r6
	cp	r6,#%003A
	jr	lt,L00f2
	ld	r7,%000A(r14)
	calr	_dysize
	sub	r2,#%016D
	add	r13,r2
L00f2:
	ld	r2,r13
	sub	r2,%000E(r14)
	add	r2,%000C(r14)
	add	r2,#%02BC
	ld	r1,r2
	exts	rr0
	div	rr0,#%0007
	ld	r2,r13
	sub	r2,r0
	ldm	r13,%0000(r15),#2
	inc	r15,#4
	ret
_gmtime::
	dec	r15,#16
	ldm	%000A(r15),r12,#3
	ld	%0000(r15),r7
	ld	r6,%0000(r15)
	ldl	rr6,@r6
	extsl	rq4
	divl	rq4,#%00015180
	ldl	%0002(r15),rr4
	ld	r6,%0000(r15)
	ldl	rr6,@r6
	extsl	rq4
	divl	rq4,#%00015180
	ldl	%0006(r15),rr6
	ldl	rr2,%0002(r15)
	cpl	rr2,#%00000000
	jr	ge,L0168
	addl	rr2,#%00015180
	ldl	%0002(r15),rr2
	ldl	rr2,rr6
	subl	rr2,#%00000001
	ldl	%0006(r15),rr2
L0168:
	ld	r12,#D002a
	ldl	rr6,%0002(r15)
	extsl	rq4
	divl	rq4,#%0000003C
	ld	@r12,r5
	inc	r12,#2
	ldl	rr6,%0002(r15)
	extsl	rq4
	divl	rq4,#%0000003C
	ld	r13,r7
	ld	r3,r7
	exts	rr2
	div	rr2,#%003C
	ld	@r12,r2
	inc	r12,#2
	ld	r3,r13
	exts	rr2
	div	rr2,#%003C
	ld	r13,r3
	ld	@r12,r3
	inc	r12,#2
	ldl	rr6,%0006(r15)
	addl	rr6,#%00700004
	extsl	rq4
	divl	rq4,#%00000007
	ld	D0036,r5
	ldl	rr2,%0006(r15)
	cpl	rr2,#%00000000
	jr	lt,L01ee
	ld	r13,#%0046
L01ca:
	ld	r7,r13
	calr	_dysize
	ld	r1,r2
	exts	rr0
	cpl	rr0,%0006(r15)
	jr	gt,L0214
	ld	r7,r13
	calr	_dysize
	ld	r1,r2
	exts	rr0
	ldl	rr2,%0006(r15)
	subl	rr2,rr0
	ldl	%0006(r15),rr2
	inc	r13,#1
	jr	L01ca
L01ee:
	ld	r13,#%0046
	jr	L0208
L01f4:
	ld	r7,r13
	dec	r7,#1
	calr	_dysize
	ld	r1,r2
	exts	rr0
	addl	rr0,%0006(r15)
	ldl	%0006(r15),rr0
	dec	r13,#1
L0208:
	ldl	rr2,%0006(r15)
	cpl	rr2,#%00000000
	jr	lt,L01f4
L0214:
	ld	D0034,r13
	ld	r14,%0008(r15)
	ld	D0038,r14
	ld	r7,r13
	calr	_dysize
	cp	r2,#%016E
	jr	ne,L0230
	ld	D0002,#%001D
L0230:
	ldk	r13,#0
	jr	L023e
L0234:
	ld	r2,r13
	add	r2,r13
	sub	r14,_dmsize(r2)
	inc	r13,#1
L023e:
	ld	r2,r13
	add	r2,r13
	cp	r14,_dmsize(r2)
	jr	ge,L0234
	ld	D0002,#%001C
	lda	r2,%0001(r14)
	ld	@r12,r2
	inc	r12,#2
	ld	@r12,r13
	inc	r12,#2
	clr	D003a
	ld	r2,#D002a
	ldm	r12,%000A(r15),#3
	inc	r15,#16
	ret
_asctime::
	dec	r15,#8
	ldm	%0002(r15),r12,#3
	ld	%0000(r15),r7
	ld	r14,#_cbuf
	ld	r13,#D0044
L0280:
	ld	r2,r13
	inc	r13,#1
	ld	r3,r14
	inc	r14,#1
	ldb	rl0,@r2
	ldb	@r3,rl0
	testb	rl0
	jr	ne,L0280
	ld	r2,%0000(r15)
	ld	r3,%000C(r2)
	mult	rr2,#%0003
	add	r3,#D005e
	ld	r13,r3
	ld	r14,#_cbuf
	ldb	rl2,@r13
	ldb	@r14,rl2
	inc	r13,#1
	inc	r14,#1
	ldb	rl2,@r13
	ldb	@r14,rl2
	inc	r13,#1
	inc	r14,#1
	ldb	rl2,@r13
	ldb	@r14,rl2
	inc	r13,#1
	inc	r14,#1
	inc	r14,#1
	ld	r2,%0000(r15)
	inc	r2,#8
	ld	r12,r2
	ld	r3,@r12
	mult	rr2,#%0003
	add	r3,#D0074
	ld	r13,r3
	ldb	rl2,@r13
	ldb	@r14,rl2
	inc	r13,#1
	inc	r14,#1
	ldb	rl2,@r13
	ldb	@r14,rl2
	inc	r13,#1
	inc	r14,#1
	ldb	rl2,@r13
	ldb	@r14,rl2
	inc	r13,#1
	inc	r14,#1
	dec	r12,#2
	ld	r6,@r12
	ld	r7,r14
	calr	_ct_numb
	dec	r12,#2
	ld	r6,@r12
	add	r6,#%0064
	ld	r7,r2
	calr	_ct_numb
	dec	r12,#2
	ld	r6,@r12
	add	r6,#%0064
	ld	r7,r2
	calr	_ct_numb
	dec	r12,#2
	ld	r6,@r12
	add	r6,#%0064
	ld	r7,r2
	calr	_ct_numb
	ld	r14,r2
	ld	r2,%0000(r15)
	cp	%000A(r2),#%0064
	jr	lt,L0332
	ldb	%0001(r14),#%32
	ldb	%0002(r14),#%30
L0332:
	inc	r14,#2
	ld	r6,%0000(r15)
	ld	r6,%000A(r6)
	add	r6,#%0064
	ld	r7,r14
	calr	_ct_numb
	ld	r14,r2
	ld	r2,#_cbuf
	ldm	r12,%0002(r15),#3
	inc	r15,#8
	ret
_dysize::
	dec	r15,#2
	ld	r3,r7
	exts	rr2
	div	rr2,#%0004
	test	r2
	jr	ne,L0368
	ld	r2,#%016E
	jr	L036c
L0368:
	ld	r2,#%016D
L036c:
	inc	r15,#2
	ret
_ct_numb::
	dec	r15,#4
	ld	%0002(r15),r14
	ld	r14,r7
	inc	r14,#1
	cp	r6,#%000A
	jr	lt,L0398
	ld	r3,r6
	exts	rr2
	div	rr2,#%000A
	ld	r1,r3
	ldk	r0,#0
	div	rr0,#%000A
	add	r0,#%0030
	ldb	@r14,rl0
	jr	L039c
L0398:
	ldb	@r14,#%20
L039c:
	inc	r14,#1
	ld	r3,r6
	exts	rr2
	div	rr2,#%000A
	add	r2,#%0030
	ldb	@r14,rl2
	inc	r14,#1
	ld	r2,r14
	ld	r14,%0002(r15)
	inc	r15,#4
	ret
_tzset::
	dec	r15,#8
	ldm	%0002(r15),r12,#3
	ld	r7,#D0099
	call	_getenv
	ld	r14,r2
	test	r2
	jr	eq,L047e
	testb	@r14
	jr	eq,L047e
	ldk	r12,#3
	ld	r13,_tzname
L03d8:
	testb	@r14
	jr	eq,L03e6
	ld	r2,r14
	inc	r14,#1
	ldb	rl2,@r2
	extsb	r2
	jr	L03ea
L03e6:
	ld	r2,#%0020
L03ea:
	ldb	@r13,rl2
	inc	r13,#1
	dec	r12,#1
	jr	ne,L03d8
	cpb	@r14,#%2D
	ldk	r2,#0
	tcc	eq,r2
	extsb	r2
	ld	%0000(r15),r2
	test	r2
	jr	eq,L0406
	inc	r14,#1
L0406:
	ldk	r12,#0
	jr	L0424
L040a:
	cpb	@r14,#%39
	jr	gt,L042a
	ld	r3,r12
	mult	rr2,#%000A
	ldb	rl2,@r14
	extsb	r2
	add	r3,r2
	sub	r3,#%0030
	ld	r12,r3
	inc	r14,#1
L0424:
	cpb	@r14,#%30
	jr	ge,L040a
L042a:
	test	%0000(r15)
	jr	eq,L0436
	ld	r2,r12
	neg	r2
	ld	r12,r2
L0436:
	ld	r7,r12
	mult	rr6,#%003C
	ld	r3,r7
	exts	rr2
	ldl	rr6,rr2
	multl	rq4,#%0000003C
	ldl	_timezone,rr6
	cpb	@r14,#%00
	ldk	r2,#0
	tcc	ne,r2
	extsb	r2
	ld	_daylight,r2
	test	r2
	jr	eq,L047e
	ld	r13,D001e
	ldk	r12,#3
L0464:
	testb	@r14
	jr	eq,L0472
	ld	r2,r14
	inc	r14,#1
	ldb	rl2,@r2
	extsb	r2
	jr	L0476
L0472:
	ld	r2,#%0020
L0476:
	ldb	@r13,rl2
	inc	r13,#1
	dec	r12,#1
	jr	ne,L0464
L047e:
	ldm	r12,%0002(r15),#3
	inc	r15,#8
	ret
	.psec
	.data
_dmsize::
	.byte	%00,%1f
D0002:
	.byte	%00,%1c,%00,%1f,%00,%1e,%00,%1f
	.byte	%00,%1e,%00,%1f,%00,%1f,%00,%1e
	.byte	%00,%1f,%00,%1e,%00,%1f
_timezone::
	.byte	%00,%00,%46,%50
_tzname::
	.addr	D003c
D001e:
	.addr	D0040
_daylight::
	.byte	%00,%01
_daytab::
	.byte	%00,%05
D0024:
	.byte	%01,%4d,%00,%3a,%01,%2f
D002a:
	.byte	%00,%00,%00,%00,%00,%00,%00,%00
	.byte	%00,%00
D0034:
	.byte	%00,%00
D0036:
	.byte	%00,%00
D0038:
	.byte	%00,%00
D003a:
	.byte	%00,%00
D003c:
	.byte	%45,%53,%54,%00
D0040:
	.byte	%45,%44,%54,%00
D0044:
	.byte	%44,%61,%79,%20,%4d,%6f,%6e,%20
	.byte	%30,%30,%20,%30,%30,%3a,%30,%30
	.byte	%3a,%30,%30,%20,%31,%39,%30,%30
	.byte	%0a,%00
D005e:
	.byte	%53,%75,%6e,%4d,%6f,%6e,%54,%75
	.byte	%65,%57,%65,%64,%54,%68,%75,%46
	.byte	%72,%69,%53,%61,%74,%00
D0074:
	.byte	%4a,%61,%6e,%46,%65,%62,%4d,%61
	.byte	%72,%41,%70,%72,%4d,%61,%79,%4a
	.byte	%75,%6e,%4a,%75,%6c,%41,%75,%67
	.byte	%53,%65,%70,%4f,%63,%74,%4e,%6f
	.byte	%76,%44,%65,%63,%00
D0099:
	.byte	%54,%5a,%00

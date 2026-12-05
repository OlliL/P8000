/* ctime 0_4: cut from /usr/lib/acct/wtmpfix by host/recon/libc.py cut; _tzname made symbolic (datafix.py); in no other version */
	.comm	26, _cbuf
	.extern	_getenv
	.psec
	.code
_ctime::
	dec	r15,#4
	ld	@r15,r7
	ld	r6,r7
	calr	_localtime
	ld	%0002(r15),r2
	ld	r7,r2
	calr	_asctime
	inc	r15,#4
	ret
_localtime::
	sub	r15,#%0016
	ldm	%000E(r15),r11,#4
	ld	@r15,r7
	calr	_tzset
	ld	r2,%0000(r15)
	ldl	rr4,@r2
	subl	rr4,_timezone
	ldl	%000A(r15),rr4
	lda	r7,%000A(r15)
	calr	_gmtime
	ld	r13,r2
	ld	r14,%000E(r13)
	ld	r12,#%0077
	ld	r11,#%012F
	cp	%000A(r13),#%004A
	jr	eq,L0054
	cp	%000A(r13),#%004B
	jr	ne,L0074
L0054:
	ld	r2,%000A(r13)
	sub	r2,#%004A
	sla	r2,#2
	ld	r12,_daytab(r2)
	ld	r2,%000A(r13)
	sub	r2,#%004A
	sla	r2,#2
	ld	r11,D0024(r2)
L0074:
	ld	r7,r13
	ld	r6,r12
	calr	_sunday
	ld	r12,r2
	ld	r7,r13
	ld	r6,r11
	calr	_sunday
	ld	r11,r2
	test	_daylight
	jr	eq,L00c4
	cp	r14,r12
	jr	gt,L009a
	cp	r14,r12
	jr	ne,L00c4
	cp	%0004(r13),#%0002
	jr	lt,L00c4
L009a:
	cp	r14,r11
	jr	lt,L00aa
	cp	r14,r11
	jr	ne,L00c4
	cp	%0004(r13),#%0001
	jr	ge,L00c4
L00aa:
	ldl	rr2,%000A(r15)
	addl	rr2,#%00000E10
	ldl	%000A(r15),rr2
	lda	r7,%000A(r15)
	calr	_gmtime
	ld	r13,r2
	inc	%0010(r13),#1
L00c4:
	ld	r2,r13
	ldm	r11,%000E(r15),#4
	add	r15,#%0016
	ret
_sunday::
	dec	r15,#8
	ldm	%0004(r15),r13,#2
	ld	r13,r6
	ld	r14,r7
	cp	r6,#%003A
	jr	lt,L00f0
	ld	r7,%000A(r14)
	calr	_dysize
	sub	r2,#%016D
	add	r13,r2
L00f0:
	ld	r2,r13
	sub	r2,%000E(r14)
	add	r2,%000C(r14)
	add	r2,#%02BC
	ld	r5,r2
	exts	rr4
	div	rr4,#%0007
	ld	r2,r13
	sub	r2,r4
	ldm	r13,%0004(r15),#2
	inc	r15,#8
	ret
_gmtime::
	sub	r15,#%0016
	ldm	%0010(r15),r12,#3
	ld	@r15,r7
	ld	r6,r7
	ldl	rr2,@r6
	ldl	rr6,rr2
	extsl	rq4
	divl	rq4,#%00015180
	ldl	%0006(r15),rr4
	ld	r6,%0000(r15)
	ldl	rr2,@r6
	ldl	rr6,rr2
	extsl	rq4
	divl	rq4,#%00015180
	ldl	%000A(r15),rr6
	ldl	rr2,%0006(r15)
	cpl	rr2,#%00000000
	jr	ge,L016a
	ldl	rr4,rr2
	addl	rr4,#%00015180
	ldl	%0006(r15),rr4
	ldl	rr4,rr6
	subl	rr4,#%00000001
	ldl	%000A(r15),rr4
L016a:
	ld	r12,#D002a
	ldl	rr6,%0006(r15)
	extsl	rq4
	divl	rq4,#%0000003C
	ld	@r12,r5
	inc	r12,#2
	ldl	rr6,%0006(r15)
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
	ldl	rr6,%000A(r15)
	addl	rr6,#%00700004
	extsl	rq4
	divl	rq4,#%00000007
	ld	D0036,r5
	ldl	rr2,%000A(r15)
	cpl	rr2,#%00000000
	jr	lt,L01f0
	ld	r13,#%0046
L01cc:
	ld	r7,r13
	calr	_dysize
	ld	r5,r2
	exts	rr4
	cpl	rr4,%000A(r15)
	jr	gt,L0216
	ld	r7,r13
	calr	_dysize
	ld	r5,r2
	exts	rr4
	ldl	rr2,%000A(r15)
	subl	rr2,rr4
	ldl	%000A(r15),rr2
	inc	r13,#1
	jr	L01cc
L01f0:
	ld	r13,#%0046
	jr	L020a
L01f6:
	ld	r7,r13
	dec	r7,#1
	calr	_dysize
	ld	r5,r2
	exts	rr4
	addl	rr4,%000A(r15)
	ldl	%000A(r15),rr4
	dec	r13,#1
L020a:
	ldl	rr2,%000A(r15)
	cpl	rr2,#%00000000
	jr	lt,L01f6
L0216:
	ld	D0034,r13
	ld	r14,%000C(r15)
	ld	D0038,r14
	ld	r7,r13
	calr	_dysize
	cp	r2,#%016E
	jr	ne,L0232
	ld	D0002,#%001D
L0232:
	ldk	r13,#0
	jr	L0240
L0236:
	ld	r2,r13
	add	r2,r13
	sub	r14,_dmsize(r2)
	inc	r13,#1
L0240:
	ld	r2,r13
	add	r2,r13
	cp	r14,_dmsize(r2)
	jr	ge,L0236
	ld	D0002,#%001C
	lda	r2,%0001(r14)
	ld	@r12,r2
	inc	r12,#2
	ld	@r12,r13
	inc	r12,#2
	clr	D003a
	ld	r2,#D002a
	ldm	r12,%0010(r15),#3
	add	r15,#%0016
	ret
_asctime::
	dec	r15,#14
	ldm	%0008(r15),r12,#3
	ld	@r15,r7
	ld	r14,#_cbuf
	ld	r13,#D0044
L0282:
	ld	r2,r13
	inc	r13,#1
	ld	r3,r14
	inc	r14,#1
	ldb	rl4,@r2
	ldb	@r3,rl4
	testb	rl4
	jr	ne,L0282
	ld	r2,%0000(r15)
	ld	r5,%000C(r2)
	mult	rr4,#%0003
	add	r5,#D005e
	ld	r13,r5
	ld	r14,#_cbuf
	ldb	rl3,@r13
	ldb	@r14,rl3
	inc	r13,#1
	inc	r14,#1
	ldb	rl3,@r13
	ldb	@r14,rl3
	inc	r13,#1
	inc	r14,#1
	ldb	rl3,@r13
	ldb	@r14,rl3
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
	jr	lt,L0334
	ldb	%0001(r14),#%32
	ldb	%0002(r14),#%30
L0334:
	inc	r14,#2
	ld	r6,%0000(r15)
	ld	r7,%000A(r6)
	add	r7,#%0064
	ld	r6,r7
	ld	r7,r14
	calr	_ct_numb
	ld	r14,r2
	ld	r2,#_cbuf
	ldm	r12,%0008(r15),#3
	inc	r15,#14
	ret
_dysize::
	dec	r15,#2
	ld	@r15,r7
	ld	r3,r7
	exts	rr2
	div	rr2,#%0004
	test	r2
	jr	ne,L036e
	ld	r2,#%016E
	jr	L0372
L036e:
	ld	r2,#%016D
L0372:
	inc	r15,#2
	ret
_ct_numb::
	dec	r15,#6
	ld	%0004(r15),r14
	ld	@r15,r6
	ld	r14,r7
	inc	r14,#1
	cp	r6,#%000A
	jr	lt,L03a0
	ld	r3,r6
	exts	rr2
	div	rr2,#%000A
	ld	r5,r3
	ldk	r4,#0
	div	rr4,#%000A
	add	r4,#%0030
	ldb	@r14,rl4
	jr	L03a4
L03a0:
	ldb	@r14,#%20
L03a4:
	inc	r14,#1
	ld	r3,%0000(r15)
	exts	rr2
	div	rr2,#%000A
	add	r2,#%0030
	ldb	@r14,rl2
	inc	r14,#1
	ld	r2,r14
	ld	r14,%0004(r15)
	inc	r15,#6
	ret
_tzset::
	sub	r15,#%0012
	ldm	%000C(r15),r12,#3
	ld	r7,#D0099
	call	_getenv
	ld	r14,r2
	test	r2
	jr	eq,L0496
	testb	@r14
	jr	eq,L0496
	ldk	r12,#3
	ld	r13,_tzname
L03e4:
	testb	@r14
	jr	eq,L03f2
	ldb	rl2,@r14
	extsb	r2
	ld	@r15,r2
	inc	r14,#1
	jr	L03f6
L03f2:
	ld	@r15,#%0020
L03f6:
	ldb	rl2,%0001(r15)
	ldb	@r13,rl2
	inc	r13,#1
	dec	r12,#1
	jr	ne,L03e4
	cpb	@r14,#%2D
	ldk	r2,#0
	tcc	eq,r2
	extsb	r2
	ld	%000A(r15),r2
	test	r2
	jr	eq,L0416
	inc	r14,#1
L0416:
	ldk	r12,#0
	jr	L0434
L041a:
	cpb	@r14,#%39
	jr	gt,L043a
	ld	r3,r12
	mult	rr2,#%000A
	ldb	rl2,@r14
	extsb	r2
	add	r3,r2
	sub	r3,#%0030
	ld	r12,r3
	inc	r14,#1
L0434:
	cpb	@r14,#%30
	jr	ge,L041a
L043a:
	test	%000A(r15)
	jr	eq,L0446
	ld	r2,r12
	neg	r2
	ld	r12,r2
L0446:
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
	jr	eq,L0496
	ld	r13,D001e
	ldk	r12,#3
L0474:
	testb	@r14
	jr	eq,L0484
	ldb	rl2,@r14
	extsb	r2
	ld	%0002(r15),r2
	inc	r14,#1
	jr	L048a
L0484:
	ld	%0002(r15),#%0020
L048a:
	ldb	rl2,%0003(r15)
	ldb	@r13,rl2
	inc	r13,#1
	dec	r12,#1
	jr	ne,L0474
L0496:
	ldm	r12,%000C(r15),#3
	add	r15,#%0012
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


/* ctime 0_5: plzcg3 (Zilog, 11/81): ctime.c of V7 (ftime, no tzset) by ccv0z -O -S; three instructions as in the original
   (the reloads of the parameters in gmtime and ct_numb, which ccv0z does not reproduce: as in ctime 0_2, host/OLDCC_LOG.md) */

fp		:= r15;
sp		:= r15;
_cbuf:
.=.+26
.even
_dmsize:
.word	%1f
.word	%1c
.word	%1f
.word	%1e
.word	%1f
.word	%1e
.word	%1f
.word	%1f
.word	%1e
.word	%1f
.word	%1e
.word	%1f
.even
_daytab:
.word	%5
.word	%14d
.word	%3a
.word	%12f
/*~~ctime:*/

.code

_ctime::
{
	dec	fp,#~L2
	ld	0(fp),r7
	callr	_localtime
	ld	~L1+2(fp),r2
	ld	r7,r2
	callr	_asctime
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 4
	}	/* _ctime */

.data

/*~~localtime:*/

.code

_localtime::
{
	sub	fp,#~L2
	ldm	16(fp),r11,#4
	ld	0(fp),r7
	lda	r7,~L1+6(fp)
	callr	_ftime
	ld	r7,~L1+12(fp)
	exts	rr6
	multl	rq4,#60
	ld	r2,~L1(fp)
	ldl	rr2,@r2
	subl	rr2,rr6
	ldl	~L1+2(fp),rr2
	lda	r7,~L1+2(fp)
	callr	_gmtime
	ld	r13,r2
	ld	r14,14(r13)
	ld	r12,#119
	ld	r11,#303
	cp	10(r13),#74
	jpr	eq,L10006
	cp	10(r13),#75
	jpr	ne,L26
L10006:
	ld	r2,10(r13)
	sub	r2,#74
	sla	r2,#2
	ld	r12,_daytab(r2)
	ld	r2,10(r13)
	sub	r2,#74
	sla	r2,#2
	ld	r11,_daytab+2(r2)
L26:
	ld	r7,r13
	ld	r6,r12
	callr	_sunday
	ld	r12,r2
	ld	r7,r13
	ld	r6,r11
	callr	_sunday
	ld	r11,r2
	test	~L1+14(fp)
	jpr	eq,L28
	cp	r14,r12
	jpr	gt,L10007
	cp	r14,r12
	jpr	ne,L28
	cp	4(r13),#2
	jpr	lt,L28
L10007:
	cp	r14,r11
	jpr	lt,L10008
	cp	r14,r11
	jpr	ne,L28
	cp	4(r13),#1
	jpr	ge,L28
L10008:
	ldl	rr2,~L1+2(fp)
	addl	rr2,#3600
	ldl	~L1+2(fp),rr2
	lda	r7,~L1+2(fp)
	callr	_gmtime
	ld	r13,r2
	inc	16(r13),#1
L28:
	ld	r2,r13
	ldm	r11,16(fp),#4
	add	fp,#~L2
	ret
	~L1 := 0
	~L2 := 24
	}	/* _localtime */

.data


.code

_sunday:
{
	dec	fp,#~L2
	ldm	0(fp),r13,#2
	ld	r14,r7
	ld	r13,r6
	cp	r6,#58
	jpr	lt,L32
	ld	r7,10(r14)
	callr	_dysize
	sub	r2,#365
	add	r13,r2
L32:
	ld	r2,r13
	sub	r2,14(r14)
	add	r2,12(r14)
	add	r2,#700
	ld	r1,r2
	exts	rr0
	div	rr0,#7
	ld	r2,r13
	sub	r2,r0
	ldm	r13,0(fp),#2
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 4
	}	/* _sunday */

.data

.even
L37:
.=.+18
/*~~gmtime:*/

.code

_gmtime::
{
	dec	fp,#~L2
	ldm	10(fp),r12,#3
	ld	0(fp),r7
	ld	r6,0(fp)
	ldl	rr6,@r6
	extsl	rq4
	divl	rq4,#86400
	ldl	~L1+2(fp),rr4
	ld	r6,~L1(fp)
	ldl	rr6,@r6
	extsl	rq4
	divl	rq4,#86400
	ldl	~L1+6(fp),rr6
	ldl	rr2,~L1+2(fp)
	cpl	rr2,#0
	jpr	ge,L38
	addl	rr2,#86400
	ldl	~L1+2(fp),rr2
	ldl	rr2,rr6
	subl	rr2,#1
	ldl	~L1+6(fp),rr2
L38:
	ld	r12,#L37
	ldl	rr6,~L1+2(fp)
	extsl	rq4
	divl	rq4,#60
	ld	@r12,r5
	inc	r12,#2
	ldl	rr6,~L1+2(fp)
	extsl	rq4
	divl	rq4,#60
	ld	r13,r7
	ld	r3,r7
	exts	rr2
	div	rr2,#60
	ld	@r12,r2
	inc	r12,#2
	ld	r3,r13
	exts	rr2
	div	rr2,#60
	ld	r13,r3
	ld	@r12,r3
	inc	r12,#2
	ldl	rr6,~L1+6(fp)
	addl	rr6,#7340036
	extsl	rq4
	divl	rq4,#7
	ld	L37+12,r5
	ldl	rr2,~L1+6(fp)
	cpl	rr2,#0
	jpr	lt,L39
	ld	r13,#70
L42:
	ld	r7,r13
	callr	_dysize
	ld	r1,r2
	exts	rr0
	cpl	rr0,~L1+6(fp)
	jpr	gt,L43
	ld	r7,r13
	callr	_dysize
	ld	r1,r2
	exts	rr0
	ldl	rr2,~L1+6(fp)
	subl	rr2,rr0
	ldl	~L1+6(fp),rr2
	inc	r13,#1
	jpr	L42
L39:
	ld	r13,#70
	jpr	L46
L20001:
	ld	r7,r13
	dec	r7,#1
	callr	_dysize
	ld	r1,r2
	exts	rr0
	addl	rr0,~L1+6(fp)
	ldl	~L1+6(fp),rr0
	dec	r13,#1
L46:
	ldl	rr2,~L1+6(fp)
	cpl	rr2,#0
	jpr	lt,L20001
L43:
	ld	L37+10,r13
	ld	r14,~L1+8(fp)
	ld	L37+14,r14
	ld	r7,r13
	callr	_dysize
	cp	r2,#366
	jpr	ne,L47
	ld	_dmsize+2,#29
L47:
	ldk	r13,#0
	jpr	L50
L20003:
	ld	r2,r13
	add	r2,r13
	sub	r14,_dmsize(r2)
	inc	r13,#1
L50:
	ld	r2,r13
	add	r2,r13
	cp	r14,_dmsize(r2)
	jpr	ge,L20003
	ld	_dmsize+2,#28
	lda	r2,1(r14)
	ld	@r12,r2
	inc	r12,#2
	ld	@r12,r13
	inc	r12,#2
	clr	L37+16
	ld	r2,#L37
	ldm	r12,10(fp),#3
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 16
	}	/* _gmtime */

.data

/*~~asctime:*/

.code

_asctime::
{
	dec	fp,#~L2
	ldm	2(fp),r12,#3
	ld	0(fp),r7
	ld	r14,#_cbuf
	ld	r13,#L54
L57:
	ld	r2,r13
	inc	r13,#1
	ld	r3,r14
	inc	r14,#1
	ldb	rl0,@r2
	ldb	@r3,rl0
	testb	rl0
	jpr	ne,L57
	ld	r2,~L1(fp)
	ld	r3,12(r2)
	mult	rr2,#3
	add	r3,#L58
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
	ld	r2,~L1(fp)
	inc	r2,#8
	ld	r12,r2
	ld	r3,@r12
	mult	rr2,#3
	add	r3,#L59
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
	callr	_ct_numb
	dec	r12,#2
	ld	r6,@r12
	add	r6,#100
	ld	r7,r2
	callr	_ct_numb
	dec	r12,#2
	ld	r6,@r12
	add	r6,#100
	ld	r7,r2
	callr	_ct_numb
	dec	r12,#2
	ld	r6,@r12
	add	r6,#100
	ld	r7,r2
	callr	_ct_numb
	ld	r14,r2
	ld	r2,~L1(fp)
	cp	10(r2),#100
	jpr	lt,L60
	ldb	1(r14),#50
	ldb	2(r14),#48
L60:
	inc	r14,#2
	ld	r6,~L1(fp)
	ld	r6,10(r6)
	add	r6,#100
	ld	r7,r14
	callr	_ct_numb
	ld	r14,r2
	ld	r2,#_cbuf
	ldm	r12,2(fp),#3
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 8
	}	/* _asctime */

.data

/*~~dysize:*/

.code

_dysize::
{
	dec	fp,#~L2
	ld	r3,r7
	exts	rr2
	div	rr2,#4
	test	r2
	jpr	ne,L64
	ld	r2,#366
	jpr	L10018
L64:
	ld	r2,#365
L10018:
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 2
	}	/* _dysize */

.data


.code

_ct_numb:
{
	dec	fp,#~L2
	ld	2(fp),r14
	ld	r14,r7
	inc	r14,#1
	cp	r6,#10
	jpr	lt,L68
	ld	r3,r6
	exts	rr2
	div	rr2,#10
	ld	r1,r3
	ldk	r0,#0
	div	rr0,#10
	add	r0,#48
	ldb	@r14,rl0
	jpr	L20004
L68:
	ldb	@r14,#32
L20004:
	inc	r14,#1
	ld	r3,r6
	exts	rr2
	div	rr2,#10
	add	r2,#48
	ldb	@r14,rl2
	inc	r14,#1
	ld	r2,r14
	ld	r14,2(fp)
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 4
	}	/* _ct_numb */

.data

.even
L54:
.byte	%44,%61,%79,%20,%4d,%6f,%6e,%20
.byte	%30,%30,%20,%30,%30,%3a,%30,%30
.byte	%3a,%30,%30,%20,%31,%39,%30,%30
.byte	%a,%0
L58:
.byte	%53,%75,%6e,%4d,%6f,%6e,%54,%75
.byte	%65,%57,%65,%64,%54,%68,%75,%46
.byte	%72,%69,%53,%61,%74,%0
L59:
.byte	%4a,%61,%6e,%46,%65,%62,%4d,%61
.byte	%72,%41,%70,%72,%4d,%61,%79,%4a
.byte	%75,%6e,%4a,%75,%6c,%41,%75,%67
.byte	%53,%65,%70,%4f,%63,%74,%4e,%6f
.byte	%76,%44,%65,%63,%0
.even

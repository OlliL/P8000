/* doscan 0_3 (libc-v13, shut 11/82): the output of the codgen of v1l with OLD_D1R (ccv1l -O -I../../../head/oldv7 -S) for doscan.c with the hex digit test of innum as a goto form and ++nreg == 5 (the diff to 0_1.c: git history, 0_3.c); no driver builds it, see host/OLDCC_LOG.md 2026-12-04 */

fp		:= r15;
sp		:= r15;
__sctab::
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%1
.byte	%1
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%1
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.byte	%0
.=.+64
.even
L60:
.word	0
.word	9
.word	10
.word	32
.word	37
.even
/*~~_doscan:*/

.code

__doscan::
{
	.data
	.even
L61:
	.word	L20004
	.word	L53
	.word	L53
	.word	L53
	.word	L29
	.code
	sub	fp,#~L2
	ldm	32(fp),r12,#3
	ldm	~L1+0(fp),r4,#4
	ld	r13,r5
	ld	r14,r6
	clr	~L1+10(fp)
	clr	~L1+18(fp)
	clr	~L1+22(fp)
	jpr	L25
L20003:
	add	r4,r4
	neg	r4
	ld	r2,L61+8(r4)
	jp	@r2
L29:
	ld	r2,r14
	inc	r14,#1
	ldb	rl3,@r2
	extsb	r3
	ld	r12,r3
	cp	r3,#37
	jpr	eq,L31
	clr	~L1+16(fp)
	cp	r3,#42
	jpr	eq,L32
	ld	~L1+16(fp),r13
	inc	r13,#2
	inc	~L1+22(fp),#1
	cp	~L1+22(fp),#5
	jpr	ne,L34
	ld	r13,~L1(fp)
	jpr	L34
L32:
	ldb	rl2,@r14
	extsb	r2
	ld	r12,r2
	inc	r14,#1
L34:
	clr	~L1+12(fp)
	ld	~L1+20(fp),#1
	jpr	L35
L20001:
	ld	r3,~L1+12(fp)
	mult	rr2,#10
	add	r3,r12
	sub	r3,#48
	ld	~L1+12(fp),r3
	ldb	rl2,@r14
	extsb	r2
	ld	r12,r2
	inc	r14,#1
L35:
	ldb	rl2,__ctype+1(r12)
	extsb	r2
	bit	r2,#2
	jpr	ne,L20001
	test	~L1+12(fp)
	jpr	ne,L37
	ld	~L1+12(fp),#30000
L37:
	cp	r12,#108
	jpr	ne,L38
	ldb	rl2,@r14
	extsb	r2
	ld	r12,r2
	inc	r14,#1
	ld	~L1+20(fp),#2
	jpr	L39
L38:
	cp	r12,#104
	jpr	ne,L40
	clr	~L1+20(fp)
	ldb	rl2,@r14
	extsb	r2
	ld	r12,r2
	inc	r14,#1
	jpr	L39
L40:
	cp	r12,#91
	jpr	ne,L39
	ld	r7,r14
	callr	_getccl
	ld	r14,r2
L39:
	ldb	rl2,__ctype+1(r12)
	extsb	r2
	bit	r2,#0
	jpr	eq,L43
	ld	r7,r12
	callr	_tolower
	ld	r12,r2
	ld	~L1+20(fp),#2
L43:
	test	r12
	jpr	ne,L45
L20005:
	ld	r2,#-1
	jpr	L10000
L45:
	lda	r2,~L1+18(fp)
	ld	r6,r12
	ld	r5,~L1+12(fp)
	ld	r4,~L1+20(fp)
	ld	r3,~L1+6(fp)
	ld	r7,~L1+16(fp)
	callr	_innum
	test	r2
	jpr	eq,L47
	test	~L1+16(fp)
	jpr	eq,L47
	inc	~L1+10(fp),#1
L47:
	test	~L1+18(fp)
	jpr	eq,L25
	test	~L1+10(fp)
	jpr	eq,L10003
	ld	r2,~L1+10(fp)
	ld	@fp,r2
	jpr	L10004
L10003:
	ld	@fp,#-1
L10004:
	ld	r2,@fp
	jpr	L10000
L53:
	ld	r2,~L1+6(fp)
	dec	2(r2),#1
	ld	r3,2(r2)
	cp	r3,#0
	jpr	lt,L10005
	ld	r2,~L1+6(fp)
	ld	r3,@r2
	ldb	rl4,@r3
	extsb	r4
	and	r4,#255
	ld	4(fp),r4
	inc	@r2,#1
	jpr	L10006
L10005:
	ld	r7,~L1+6(fp)
	callr	__filbuf
	ld	4(fp),r2
L10006:
	ld	r2,4(fp)
	ld	~L1+14(fp),r2
	cp	r2,#32
	ldk	r3,#0
	tcc	eq,r3
	ld	2(fp),r3
	test	r3
	jpr	ne,L10008
	cp	~L1+14(fp),#9
	ldk	r3,#0
	tcc	eq,r3
	ld	2(fp),r3
L10008:
	test	2(fp)
	jpr	ne,L53
	cp	~L1+14(fp),#10
	jpr	eq,L53
	cp	~L1+14(fp),#-1
	jpr	eq,L25
	ld	r7,~L1+14(fp)
	ld	r6,~L1+6(fp)
	callr	_ungetc
L25:
	ldb	rl3,@r14
	extsb	r3
	ld	r12,r3
	ld	r2,r3
	inc	r14,#1
	ld	r3,#L60
	ld	r4,#5
	cpir	r2,@r3,r4,eq
	jpr	eq,L20003
L31:
	ld	r2,~L1+6(fp)
	dec	2(r2),#1
	ld	r3,2(r2)
	cp	r3,#0
	jpr	lt,L10011
	ld	r2,~L1+6(fp)
	ld	r3,@r2
	ldb	rl4,@r3
	extsb	r4
	and	r4,#255
	ld	6(fp),r4
	inc	@r2,#1
	jpr	L10012
L10011:
	ld	r7,~L1+6(fp)
	callr	__filbuf
	ld	6(fp),r2
L10012:
	ld	r2,6(fp)
	ld	~L1+14(fp),r2
	cp	r12,~L1+14(fp)
	jpr	eq,L25
	cp	r2,#-1
	jpr	eq,L20005
	ld	r7,r2
	ld	r6,~L1+6(fp)
	callr	_ungetc
L20004:
	ld	r2,~L1+10(fp)
L10000:
	ldm	r12,32(fp),#3
	add	fp,#~L2
	ret
	~L1 := 8
	~L2 := 38
	}	/* __doscan */

.data

.even
L100:
.word	0
.word	1
.word	2
.even
/*~~innum:*/

.code

_innum::
{
	.data
	.even
L101:
	.word	L96
	.word	L96
	.word	L98
	.code
	sub	fp,#~L2
	ldm	42(fp),r13,#2
	ldm	~L1+0(fp),r2,#6
	clr	~L1+20(fp)
	cp	r6,#99
	ldk	r0,#0
	tcc	eq,r0
	ld	@fp,r0
	test	r0
	jpr	ne,L10017
	cp	r6,#115
	ldk	r0,#0
	tcc	eq,r0
	ld	@fp,r0
L10017:
	test	@fp
	jpr	ne,L10019
	cp	~L1+8(fp),#91
	jpr	ne,L63
L10019:
	test	~L1+10(fp)
	jpr	eq,L10020
	ld	r2,~L1+10(fp)
	ld	r3,@r2
	ld	2(fp),r3
	jpr	L10021
L10020:
	clr	2(fp)
L10021:
	ld	r7,2(fp)
	ld	r6,~L1+8(fp)
	ld	r5,~L1+6(fp)
	ld	r4,~L1+2(fp)
	ld	r3,~L1(fp)
	callr	_instr
	jpr	L10013
L63:
	cp	~L1+8(fp),#101
	jpr	eq,L10022
	cp	~L1+8(fp),#102
	jpr	ne,L65
L10022:
	ld	r7,~L1+10(fp)
	ld	r6,~L1+6(fp)
	ld	r5,~L1+4(fp)
	ld	r4,~L1+2(fp)
	ld	r3,~L1(fp)
	callr	__inflt
	jpr	L10013
L65:
	subl	rr2,rr2
	ldl	~L1+22(fp),rr2
	ldk	r13,#10
	cp	~L1+8(fp),#111
	jpr	ne,L67
	ldk	r13,#8
	jpr	L68
L67:
	cp	~L1+8(fp),#120
	jpr	ne,L68
	ld	r13,#16
L68:
	clr	~L1+16(fp)
L70:
	ld	r2,~L1+2(fp)
	dec	2(r2),#1
	ld	r3,2(r2)
	cp	r3,#0
	jpr	lt,L10023
	ld	r2,~L1+2(fp)
	ld	r3,@r2
	ldb	rl4,@r3
	extsb	r4
	and	r4,#255
	ld	6(fp),r4
	inc	@r2,#1
	jpr	L10024
L10023:
	ld	r7,~L1+2(fp)
	callr	__filbuf
	ld	6(fp),r2
L10024:
	ld	r14,6(fp)
	cp	r14,#32
	ldk	r2,#0
	tcc	eq,r2
	ld	4(fp),r2
	test	r2
	jpr	ne,L10026
	cp	r14,#9
	ldk	r2,#0
	tcc	eq,r2
	ld	4(fp),r2
L10026:
	test	4(fp)
	jpr	ne,L70
	cp	r14,#10
	jpr	eq,L70
	cp	r14,#45
	jpr	ne,L72
	inc	~L1+16(fp),#1
	ld	r2,~L1+2(fp)
	dec	2(r2),#1
	ld	r3,2(r2)
	cp	r3,#0
	jpr	lt,L10029
	ld	r2,~L1+2(fp)
	ld	r3,@r2
	ldb	rl4,@r3
	extsb	r4
	and	r4,#255
	ld	8(fp),r4
	inc	@r2,#1
	jpr	L10030
L10029:
	ld	r7,~L1+2(fp)
	callr	__filbuf
	ld	8(fp),r2
L10030:
	ld	r14,8(fp)
	dec	~L1+6(fp),#1
	jpr	L77
L72:
	cp	r14,#43
	jpr	ne,L77
	dec	~L1+6(fp),#1
	ld	r2,~L1+2(fp)
	dec	2(r2),#1
	ld	r3,2(r2)
	cp	r3,#0
	jpr	lt,L10031
	ld	r2,~L1+2(fp)
	ld	r3,@r2
	ldb	rl4,@r3
	extsb	r4
	and	r4,#255
	ld	10(fp),r4
	inc	@r2,#1
	jpr	L10032
L10031:
	ld	r7,~L1+2(fp)
	callr	__filbuf
	ld	10(fp),r2
L10032:
	ld	r14,10(fp)
	jpr	L77
L20008:
	ldb	rl2,__ctype+1(r14)
	extsb	r2
	bit	r2,#2
	jpr	ne,L79
	cp	r13,#16
	jpr	ne,L76
	cp	r14,#97
	ldk	r2,#0
	tcc	ge,r2
	ld	12(fp),r2
	test	r2
	jpr	eq,L10034
	cp	r14,#102
	ldk	r2,#0
	tcc	le,r2
	ld	12(fp),r2
L10034:
	test	12(fp)
	jpr	ne,L79
	cp	r14,#65
	jpr	lt,L76
	cp	r14,#70
	jpr	gt,L76
L79:
	ld	~L1+20(fp),#1
	cp	r13,#8
	jpr	ne,L82
	ldl	rr2,~L1+22(fp)
	slal	rr2,#3
	jpr	L20006
L82:
	cp	r13,#10
	jpr	ne,L84
	ldl	rr2,~L1+22(fp)
	slal	rr2,#2
	addl	rr2,~L1+22(fp)
	slal	rr2,#1
	jpr	L20006
L84:
	ldl	rr2,~L1+22(fp)
	slal	rr2,#4
L20006:
	ldl	~L1+22(fp),rr2
	ld	~L1+18(fp),r14
	cp	r14,#48
	jpr	lt,L86
	cp	r14,#57
	jpr	gt,L86
	sub	r14,#48
	jpr	L87
L86:
	cp	r14,#97
	jpr	lt,L88
	cp	r14,#102
	jpr	gt,L88
	sub	r14,#87
	jpr	L87
L88:
	sub	r14,#55
L87:
	ld	r3,r14
	exts	rr2
	addl	rr2,~L1+22(fp)
	ldl	~L1+22(fp),rr2
	ld	r14,~L1+18(fp)
	ld	r2,~L1+2(fp)
	dec	2(r2),#1
	ld	r3,2(r2)
	cp	r3,#0
	jpr	lt,L10037
	ld	r2,~L1+2(fp)
	ld	r3,@r2
	ldb	rl4,@r3
	extsb	r4
	and	r4,#255
	ld	14(fp),r4
	inc	@r2,#1
	jpr	L10038
L10037:
	ld	r7,~L1+2(fp)
	callr	__filbuf
	ld	14(fp),r2
L10038:
	ld	r14,14(fp)
L77:
	dec	~L1+6(fp),#1
	cp	~L1+6(fp),#0
	jpr	ge,L20008
L76:
	test	~L1+16(fp)
	jpr	eq,L90
	subl	rr2,rr2
	subl	rr2,~L1+22(fp)
	ldl	~L1+22(fp),rr2
L90:
	cp	r14,#-1
	jpr	eq,L91
	ld	r7,r14
	ld	r6,~L1+2(fp)
	callr	_ungetc
	ld	r2,~L1(fp)
	clr	@r2
	jpr	L92
L91:
	ld	r2,~L1(fp)
	ld	@r2,#1
L92:
	test	~L1+10(fp)
	jpr	eq,L20014
	ld	r2,~L1+4(fp)
	ld	r3,#L100
	ld	r4,#3
	cpir	r2,@r3,r4,eq
	jpr	ne,L94
	add	r4,r4
	neg	r4
	ld	r2,L101+4(r4)
	jp	@r2
L96:
	ld	r3,~L1+10(fp)
	ld	r4,@r3
	ld	r5,~L1+24(fp)
	ld	@r4,r5
	jpr	L94
L20013:
	ldk	r2,#1
	jpr	L10013
L98:
	ld	r3,~L1+10(fp)
	ld	r4,@r3
	ldl	rr6,~L1+22(fp)
	ldl	@r4,rr6
L94:
	test	~L1+20(fp)
	jpr	ne,L20013
L20014:
	sub	r2,r2
L10013:
	ldm	r13,42(fp),#2
	add	fp,#~L2
	ret
	~L1 := 16
	~L2 := 46
	}	/* _innum */

.data

/*~~instr:*/

.code

_instr::
{
	sub	fp,#~L2
	ldm	20(fp),r11,#4
	ldm	~L1+0(fp),r3,#4
	ld	r13,r4
	ld	r14,r7
	ld	r2,r3
	clr	@r2
	ld	r11,r14
	cp	r6,#99
	jpr	ne,L104
	cp	r5,#30000
	jpr	ne,L104
	ld	~L1+4(fp),#1
L104:
	clr	~L1+14(fp)
	cp	~L1+6(fp),#115
	jpr	ne,L106
	ld	~L1+14(fp),#1
L106:
	dec	2(r13),#1
	cp	2(r13),#0
	jpr	lt,L10042
	ld	r2,@r13
	ldb	rl3,@r2
	extsb	r3
	and	r3,#255
	ld	@fp,r3
	inc	@r13,#1
	jpr	L10043
L10042:
	ld	r7,r13
	callr	__filbuf
	ld	@fp,r2
L10043:
	ld	r12,@fp
	ldb	rl2,__sctab(r12)
	extsb	r2
	and	r2,~L1+14(fp)
	jpr	eq,L107
	cp	r12,#-1
	jpr	ne,L106
L107:
	ld	~L1+14(fp),#1
	cp	~L1+6(fp),#99
	jpr	ne,L109
	clr	~L1+14(fp)
	jpr	L112
L109:
	cp	~L1+6(fp),#91
	jpr	ne,L112
	ld	~L1+14(fp),#2
	jpr	L112
L20016:
	ldb	rl2,__sctab(r12)
	extsb	r2
	and	r2,~L1+14(fp)
	test	r2
	jpr	ne,L113
	test	r14
	jpr	eq,L114
	ld	r2,r12
	ldb	@r14,rl2
	inc	r14,#1
L114:
	dec	~L1+4(fp),#1
	cp	~L1+4(fp),#0
	jpr	le,L113
	dec	2(r13),#1
	cp	2(r13),#0
	jpr	lt,L10044
	ld	r2,@r13
	ldb	rl3,@r2
	extsb	r3
	and	r3,#255
	ld	2(fp),r3
	inc	@r13,#1
	jpr	L10045
L10044:
	ld	r7,r13
	callr	__filbuf
	ld	2(fp),r2
L10045:
	ld	r12,2(fp)
L112:
	cp	r12,#-1
	jpr	ne,L20016
L113:
	cp	r12,#-1
	jpr	eq,L116
	cp	~L1+4(fp),#0
	jpr	le,L117
	ld	r7,r12
	ld	r6,r13
	callr	_ungetc
L117:
	ld	r2,~L1(fp)
	clr	@r2
	jpr	L118
L116:
	ld	r2,~L1(fp)
	ld	@r2,#1
L118:
	test	r14
	jpr	eq,L119
	cp	r14,r11
	jpr	eq,L119
	cp	~L1+6(fp),#99
	jpr	eq,L120
	clrb	@r14
	inc	r14,#1
L120:
	ldk	r2,#1
	jpr	L10039
L119:
	sub	r2,r2
L10039:
	ldm	r11,20(fp),#4
	add	fp,#~L2
	ret
	~L1 := 4
	~L2 := 28
	}	/* _instr */

.data

/*~~getccl:*/

.code

_getccl::
{
	dec	fp,#~L2
	ld	r1,r7
	ldk	r5,#0
	cpb	@r1,#94
	jpr	ne,L122
	inc	r5,#1
	inc	r1,#1
L122:
	ldk	r4,#0
L20018:
	test	r5
	jpr	eq,L126
	resb	__sctab(r4),#1
	jpr	L123
L126:
	setb	__sctab(r4),#1
L123:
	inc	r4,#1
	cp	r4,#128
	jpr	lt,L20018
L128:
	ld	r2,r1
	inc	r1,#1
	ldb	rl3,@r2
	extsb	r3
	ld	r4,r3
	and	r3,#127
	cp	r3,#93
	jpr	eq,L129
	test	r5
	jpr	eq,L130
	setb	__sctab(r4),#1
	jpr	L20019
L130:
	resb	__sctab(r4),#1
L20019:
	inc	r4,#1
	test	r4
	jpr	ne,L128
	dec	r1,#1
L129:
	ld	r2,r1
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 12
	}	/* _getccl */

.data


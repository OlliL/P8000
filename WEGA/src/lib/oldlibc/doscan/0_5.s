/* doscan 0_5: the output of the codgen of v0 without OLD_D3K2 for 0_1.c (ccv0 -O -I../../../head/oldv7 -S): innum keeps all its parameters known in their registers behind the || label (atrun, host/OLDCC.md D3K2); see 0_1.c */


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
.even
/*~~_doscan:*/

.code

__doscan::
{
	.data
	.even
L60:
	.word	0
	.word	9
	.word	10
	.word	32
	.word	37
	.even
L61:
	.word	L20004
	.word	L53
	.word	L53
	.word	L53
	.word	L29
	.code
	sub	fp,#~L2
	ldm	22(fp),r12,#3
	ldm	0(fp),r4,#4
	ld	r14,r6
	ld	r13,r5
	clr	~L1+8(fp)
	clr	~L1+16(fp)
	clr	~L1+20(fp)
	jpr	L25
L20003:
	ld	r2,8(r3)
	jp	@r2
L29:
	ld	r2,r14
	inc	r14,#1
	ldb	rl2,@r2
	extsb	r2
	ld	r12,r2
	cp	r2,#37
	jpr	eq,L31
	clr	~L1+14(fp)
	cp	r2,#42
	jpr	eq,L32
	ld	~L1+14(fp),r13
	inc	r13,#2
	inc	~L1+20(fp),#1
	cp	~L1+20(fp),#5
	jpr	ne,L34
	ld	r13,~L1(fp)
	jpr	L34
L32:
	ldb	rl2,@r14
	extsb	r2
	ld	r12,r2
	inc	r14,#1
L34:
	clr	~L1+10(fp)
	ld	~L1+18(fp),#1
	jpr	L35
L20001:
	ld	r3,~L1+10(fp)
	mult	rr2,#10
	add	r3,r12
	sub	r3,#48
	ld	~L1+10(fp),r3
	ldb	rl2,@r14
	extsb	r2
	ld	r12,r2
	inc	r14,#1
L35:
	ldb	rl2,__ctype+1(r12)
	extsb	r2
	bit	r2,#2
	jpr	ne,L20001
	test	~L1+10(fp)
	jpr	ne,L37
	ld	~L1+10(fp),#30000
L37:
	cp	r12,#108
	jpr	ne,L38
	ldb	rl2,@r14
	extsb	r2
	ld	r12,r2
	inc	r14,#1
	ld	~L1+18(fp),#2
	jpr	L39
L38:
	cp	r12,#104
	jpr	ne,L40
	clr	~L1+18(fp)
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
	ld	~L1+18(fp),#2
L43:
	test	r12
	jpr	ne,L45
L20005:
	ld	r2,#-1
	jpr	L10000
L45:
	lda	r2,~L1+16(fp)
	ld	r6,r12
	ld	r5,~L1+10(fp)
	ld	r4,~L1+18(fp)
	ld	r3,~L1+6(fp)
	ld	r7,~L1+14(fp)
	callr	_innum
	test	r2
	jpr	eq,L47
	test	~L1+14(fp)
	jpr	eq,L47
	inc	~L1+8(fp),#1
L47:
	test	~L1+16(fp)
	jpr	eq,L25
	test	~L1+8(fp)
	jpr	eq,L20005
	jpr	L20004
L53:
	ld	r2,~L1+6(fp)
	dec	2(r2),#1
	ld	r2,2(r2)
	cp	r2,#0
	jpr	lt,L10006
	ld	r2,~L1+6(fp)
	inc	@r2,#1
	ld	r2,@r2
	dec	r2,#1
	ldb	rl2,@r2
	extsb	r2
	and	r2,#255
	jpr	L10007
L10006:
	ld	r7,~L1+6(fp)
	callr	__filbuf
L10007:
	ld	~L1+12(fp),r2
	cp	r2,#32
	jpr	eq,L53
	cp	r2,#9
	jpr	eq,L53
	cp	r2,#10
	jpr	eq,L53
	cp	r2,#-1
	jpr	eq,L25
	ld	r7,r2
	ld	r6,~L1+6(fp)
	callr	_ungetc
L25:
	ldb	rl2,@r14
	extsb	r2
	ld	r12,r2
	inc	r14,#1
	ld	r3,#L60
	ld	r4,#5
	cpir	r2,@r3,r4,eq
	jpr	eq,L20003
L31:
	ld	r2,~L1+6(fp)
	dec	2(r2),#1
	ld	r2,2(r2)
	cp	r2,#0
	jpr	lt,L10008
	ld	r2,~L1+6(fp)
	inc	@r2,#1
	ld	r2,@r2
	dec	r2,#1
	ldb	rl2,@r2
	extsb	r2
	and	r2,#255
	jpr	L10009
L10008:
	ld	r7,~L1+6(fp)
	callr	__filbuf
L10009:
	ld	~L1+12(fp),r2
	cp	r12,~L1+12(fp)
	jpr	eq,L25
	cp	r2,#-1
	jpr	eq,L20005
	ld	r7,r2
	ld	r6,~L1+6(fp)
	callr	_ungetc
L20004:
	ld	r2,~L1+8(fp)
L10000:
	ldm	r12,22(fp),#3
	add	fp,#~L2
	ret
	~L1 := 0
	~L2 := 28
	}	/* __doscan */

.data

/*~~innum:*/

.code

_innum::
{
	sub	fp,#~L2
	ldm	22(fp),r13,#2
	ldm	0(fp),r2,#6
	clr	~L1+16(fp)
	cp	r6,#99
	jpr	eq,L10013
	cp	r6,#115
	jpr	eq,L10013
	cp	r6,#91
	jpr	ne,L63
L10013:
	test	r7
	jpr	eq,L10014
	ld	r7,@r7
	jpr	L10015
L10014:
	sub	r7,r7
L10015:
	ld	r4,r3
	ld	r3,r2
	callr	_instr
	jpr	L10010
L63:
	cp	~L1+8(fp),#101
	jpr	eq,L10016
	cp	~L1+8(fp),#102
	jpr	ne,L65
L10016:
	ld	r7,~L1+10(fp)
	ld	r6,~L1+6(fp)
	ld	r5,~L1+4(fp)
	ld	r4,~L1+2(fp)
	ld	r3,~L1(fp)
	callr	__inflt
	jpr	L10010
L65:
	subl	rr2,rr2
	ldl	~L1+18(fp),rr2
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
	clr	~L1+12(fp)
L70:
	ld	r2,~L1+2(fp)
	dec	2(r2),#1
	ld	r2,2(r2)
	cp	r2,#0
	jpr	lt,L10018
	ld	r2,~L1+2(fp)
	inc	@r2,#1
	ld	r2,@r2
	dec	r2,#1
	ldb	rl2,@r2
	extsb	r2
	and	r2,#255
	jpr	L10019
L10018:
	ld	r7,~L1+2(fp)
	callr	__filbuf
L10019:
	ld	r14,r2
	cp	r2,#32
	jpr	eq,L70
	cp	r2,#9
	jpr	eq,L70
	cp	r2,#10
	jpr	eq,L70
	cp	r2,#45
	jpr	ne,L72
	inc	~L1+12(fp),#1
	ld	r2,~L1+2(fp)
	dec	2(r2),#1
	ld	r2,2(r2)
	cp	r2,#0
	jpr	lt,L10020
	ld	r2,~L1+2(fp)
	inc	@r2,#1
	ld	r2,@r2
	dec	r2,#1
	ldb	rl2,@r2
	extsb	r2
	and	r2,#255
	jpr	L10021
L10020:
	ld	r7,~L1+2(fp)
	callr	__filbuf
L10021:
	ld	r14,r2
	dec	~L1+6(fp),#1
	jpr	L77
L76:
	test	~L1+12(fp)
	jpr	eq,L87
	subl	rr2,rr2
	subl	rr2,~L1+18(fp)
	ldl	~L1+18(fp),rr2
L87:
	cp	r14,#-1
	jpr	eq,L88
	ld	r7,r14
	ld	r6,~L1+2(fp)
	callr	_ungetc
	ld	r2,~L1(fp)
	clr	@r2
	jpr	L89
L72:
	cp	r14,#43
	jpr	ne,L77
	dec	~L1+6(fp),#1
	ld	r2,~L1+2(fp)
	dec	2(r2),#1
	ld	r2,2(r2)
	cp	r2,#0
	jpr	lt,L10022
L20021:
	ld	r2,~L1+2(fp)
	inc	@r2,#1
	ld	r2,@r2
	dec	r2,#1
	ldb	rl2,@r2
	extsb	r2
	and	r2,#255
	jpr	L10023
L10022:
	ld	r7,~L1+2(fp)
	callr	__filbuf
L10023:
	ld	r14,r2
L77:
	dec	~L1+6(fp),#1
	cp	~L1+6(fp),#0
	jpr	lt,L76
	ldb	rl2,__ctype+1(r14)
	extsb	r2
	bit	r2,#2
	jpr	ne,L10024
	cp	r13,#16
	jpr	ne,L76
	cp	r14,#97
	jpr	lt,L10026
	cp	r14,#102
	jpr	le,L10024
L10026:
	cp	r14,#65
	jpr	lt,L76
	cp	r14,#70
	jpr	gt,L76
L10024:
	ld	~L1+16(fp),#1
	cp	r13,#8
	jpr	ne,L79
	ldl	rr2,~L1+18(fp)
	ld	r0,#3
	jpr	L20007
L79:
	cp	r13,#10
	jpr	ne,L81
	ldl	rr2,~L1+18(fp)
	ld	r0,#2
	sdal	rr2,r0
	addl	rr2,~L1+18(fp)
	ld	r0,#1
	jpr	L20007
L81:
	ldl	rr2,~L1+18(fp)
	ld	r0,#4
L20007:
	sdal	rr2,r0
	ldl	~L1+18(fp),rr2
	ld	~L1+14(fp),r14
	cp	r14,#48
	jpr	lt,L83
	cp	r14,#57
	jpr	gt,L83
	sub	r14,#48
	jpr	L84
L83:
	cp	r14,#97
	jpr	lt,L85
	cp	r14,#102
	jpr	gt,L85
	sub	r14,#87
	jpr	L84
L85:
	sub	r14,#55
L84:
	ld	r3,r14
	exts	rr2
	addl	rr2,~L1+18(fp)
	ldl	~L1+18(fp),rr2
	ld	r14,~L1+14(fp)
	ld	r2,~L1+2(fp)
	dec	2(r2),#1
	ld	r2,2(r2)
	cp	r2,#0
	jpr	lt,L10022
	jpr	L20021
L88:
	ld	r2,~L1(fp)
	ld	@r2,#1
L89:
	test	~L1+10(fp)
	jpr	eq,L20014
	ld	r2,~L1+4(fp)
	test	r2
	jpr	eq,L93
	cp	r2,#1
	jpr	eq,L93
	cp	r2,#2
	jpr	eq,L95
	jpr	L91
L20012:
	ldk	r2,#1
	jpr	L10010
L93:
	ld	r2,~L1+10(fp)
	ld	r2,@r2
	ld	r3,~L1+20(fp)
	ld	@r2,r3
	jpr	L91
L95:
	ld	r2,~L1+10(fp)
	ld	r2,@r2
	ldl	rr0,~L1+18(fp)
	ldl	@r2,rr0
L91:
	test	~L1+16(fp)
	jpr	ne,L20012
L20014:
	sub	r2,r2
L10010:
	ldm	r13,22(fp),#2
	add	fp,#~L2
	ret
	~L1 := 0
	~L2 := 26
	}	/* _innum */

.data

/*~~instr:*/

.code

_instr::
{
	sub	fp,#~L2
	ldm	10(fp),r11,#4
	ldm	0(fp),r3,#4
	ld	r14,r7
	ld	r13,r4
	ld	r2,r3
	clr	@r2
	ld	r11,r14
	cp	r6,#99
	jpr	ne,L98
	cp	r5,#30000
	jpr	ne,L98
	ld	~L1+4(fp),#1
L98:
	clr	~L1+8(fp)
	cp	r6,#115
	jpr	ne,L100
	ld	~L1+8(fp),#1
L100:
	dec	2(r13),#1
	cp	2(r13),#0
	jpr	lt,L10032
	ld	r2,@r13
	inc	@r13,#1
	ldb	rl2,@r2
	extsb	r2
	and	r2,#255
	jpr	L10033
L10032:
	ld	r7,r13
	callr	__filbuf
L10033:
	ld	r12,r2
	ldb	rl2,__sctab(r2)
	extsb	r2
	and	r2,~L1+8(fp)
	jpr	eq,L101
	cp	r12,#-1
	jpr	ne,L100
L101:
	ld	~L1+8(fp),#1
	cp	~L1+6(fp),#99
	jpr	ne,L103
	clr	~L1+8(fp)
	jpr	L106
L103:
	cp	~L1+6(fp),#91
	jpr	ne,L106
	ld	~L1+8(fp),#2
	jpr	L106
L20026:
	ldb	rl2,__sctab(r12)
	extsb	r2
	and	r2,~L1+8(fp)
	test	r2
	jpr	ne,L107
	test	r14
	jpr	eq,L108
	ld	r2,r12
	ldb	@r14,rl2
	inc	r14,#1
L108:
	dec	~L1+4(fp),#1
	cp	~L1+4(fp),#0
	jpr	le,L107
	dec	2(r13),#1
	cp	2(r13),#0
	jpr	lt,L10034
	ld	r2,@r13
	inc	@r13,#1
	ldb	rl2,@r2
	extsb	r2
	and	r2,#255
	jpr	L10035
L10034:
	ld	r7,r13
	callr	__filbuf
L10035:
	ld	r12,r2
L106:
	cp	r12,#-1
	jpr	ne,L20026
L107:
	cp	r12,#-1
	jpr	eq,L110
	cp	~L1+4(fp),#0
	jpr	le,L111
	ld	r7,r12
	ld	r6,r13
	callr	_ungetc
L111:
	ld	r2,~L1(fp)
	clr	@r2
	jpr	L112
L110:
	ld	r2,~L1(fp)
	ld	@r2,#1
L112:
	test	r14
	jpr	eq,L113
	cp	r14,r11
	jpr	eq,L113
	cp	~L1+6(fp),#99
	jpr	eq,L114
	clrb	@r14
	inc	r14,#1
L114:
	ldk	r2,#1
	jpr	L10029
L113:
	sub	r2,r2
L10029:
	ldm	r11,10(fp),#4
	add	fp,#~L2
	ret
	~L1 := 0
	~L2 := 18
	}	/* _instr */

.data

/*~~getccl:*/

.code

_getccl::
{
	dec	fp,#~L2
	ld	r1,r7
	ldk	r4,#0
	cpb	@r1,#94
	jpr	ne,L116
	inc	r4,#1
	inc	r1,#1
L116:
	ldk	r3,#0
L20028:
	test	r4
	jpr	eq,L120
	resb	__sctab(r3),#1
	jpr	L117
L120:
	setb	__sctab(r3),#1
L117:
	inc	r3,#1
	cp	r3,#128
	jpr	lt,L20028
L122:
	ld	r2,r1
	inc	r1,#1
	ldb	rl2,@r2
	extsb	r2
	ld	r3,r2
	and	r2,#127
	cp	r2,#93
	jpr	eq,L123
	test	r4
	jpr	eq,L124
	setb	__sctab(r3),#1
	jpr	L20029
L124:
	resb	__sctab(r3),#1
L20029:
	inc	r3,#1
	test	r3
	jpr	ne,L122
	dec	r1,#1
L123:
	ld	r2,r1
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 6
	}	/* _getccl */

.data


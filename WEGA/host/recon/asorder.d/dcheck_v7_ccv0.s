
fp		:= r15;
sp		:= r15;
_sccsid:
.byte	%40
.byte	%5b
.byte	%24
.byte	%5d
.byte	%64
.byte	%63
.byte	%68
.byte	%65
.byte	%63
.byte	%6b
.byte	%2e
.byte	%63
.byte	%9
.byte	%31
.byte	%2e
.byte	%31
.byte	%20
.byte	%20
.byte	%30
.byte	%37
.byte	%2f
.byte	%32
.byte	%33
.byte	%2f
.byte	%38
.byte	%32
.byte	%20
.byte	%32
.byte	%30
.byte	%3a
.byte	%30
.byte	%37
.byte	%3a
.byte	%32
.byte	%33
.byte	%20
.byte	%2d
.byte	%20
.byte	%38
.byte	%37
.byte	%77
.byte	%65
.byte	%67
.byte	%61
.byte	%33
.byte	%2e
.byte	%32
.byte	%0
.comm	442,	_sblock;
.comm	8192,	_itab;
.comm	52,	_iaddr;
.comm	20,	_ilist;
.comm	2,	_fi;
.comm	2,	_ino;
.comm	2,	_ecount;
.comm	2,	_headpr;
.comm	2,	_nfiles;
.comm	2,	_nerror;
/*~~main:*/

.code

_main::
{
	dec	fp,#~L2
	ld	8(fp),r14
	ldl	0(fp),rr6
	jpr	L36
L20003:
	ldk	r14,#0
L20001:
	ld	r7,~L1(fp)
	ld	r7,2(r7)
	callr	_atol
	ldl	~L1+4(fp),rr2
	testl	rr2
	jpr	eq,L43
	ld	r2,r14
	add	r2,r14
	ld	r3,~L1+6(fp)
	ld	_ilist(r2),r3
	inc	~L1(fp),#2
	dec	~L1+2(fp),#1
	inc	r14,#1
	cp	r14,#10
	jpr	lt,L20001
L43:
	ld	r2,r14
	add	r2,r14
	clr	_ilist(r2)
	jpr	L36
L20005:
	inc	~L1(fp),#2
	ld	r2,~L1(fp)
	ld	r2,@r2
	cpb	@r2,#45
	jpr	ne,L38
	ld	r2,~L1(fp)
	ld	r2,@r2
	ldb	rl2,1(r2)
	extsb	r2
	cp	r2,#105
	jpr	eq,L20003
	ld	r6,~L1(fp)
	ld	r6,@r6
	ldb	rl6,1(r6)
	extsb	r6
	ld	r7,#L48
	callr	_printf
	inc	_nerror,#1
L38:
	ld	r7,~L1(fp)
	ld	r7,@r7
	callr	_check
L36:
	dec	~L1+2(fp),#1
	jpr	ne,L20005
	ld	r2,_nerror
	ld	r14,8(fp)
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 10
	}	/* _main */

.data

/*~~check:*/

.code

_check::
{
	dec	fp,#~L2
	ldm	2(fp),r13,#2
	ld	0(fp),r7
	sub	r6,r6
	callr	_open
	ld	_fi,r2
	cp	r2,#0
	jpr	ge,L52
	ld	r7,#L53
	ld	r6,~L1(fp)
	callr	_printf
	inc	_nerror,#1
	jpr	L10003
L52:
	clr	_headpr
	ld	r7,#L54
	ld	r6,~L1(fp)
	callr	_printf
	callr	_sync
	ldl	rr6,#1
	ld	r5,#_sblock
	ld	r4,#442
	callr	_bread
	ld	r2,_sblock
	dec	r2,#2
	sla	r2,#3
	ld	_nfiles,r2
	ldk	r2,#0
	ld	r3,_nfiles
	cpl	rr2,#40000
	jpr	ule,L57
	ld	r7,#L58
	callr	_printf
	ld	_nfiles,#40000
L57:
	ld	r7,_nfiles
	inc	r7,#1
	callr	_malloc
	ld	_ecount,r2
	test	r2
	jpr	ne,L59
	ld	r7,#L60
	callr	_printf
	ldk	r7,#4
	callr	_exit
L59:
	ldk	r14,#0
	jpr	L64
L20007:
	ld	r2,_ecount
	add	r2,r14
	clrb	@r2
	inc	r14,#1
L64:
	cp	r14,_nfiles
	jpr	ule,L20007
	clr	_ino
	ldk	r14,#2
	jpr	L67
L20011:
	ld	r7,r14
	exts	rr6
	ld	r5,#_itab
	ld	r4,#8192
	callr	_bread
	ldk	r13,#0
L20009:
	ld	r2,_ino
	cp	r2,_nfiles
	jpr	uge,L65
	inc	_ino,#1
	ld	r2,r13
	sla	r2,#6
	add	r2,#_itab
	ld	r7,r2
	callr	_pass1
	inc	r13,#1
	cp	r13,#128
	jpr	lt,L20009
L65:
	inc	r14,#16
L67:
	ld	r2,_ino
	cp	r2,_nfiles
	jpr	ult,L20011
	clr	_ino
	ldk	r14,#2
	jpr	L76
L20015:
	ld	r7,r14
	exts	rr6
	ld	r5,#_itab
	ld	r4,#8192
	callr	_bread
	ldk	r13,#0
L20013:
	ld	r2,_ino
	cp	r2,_nfiles
	jpr	uge,L74
	inc	_ino,#1
	ld	r2,r13
	sla	r2,#6
	add	r2,#_itab
	ld	r7,r2
	callr	_pass2
	inc	r13,#1
	cp	r13,#128
	jpr	lt,L20013
L74:
	inc	r14,#16
L76:
	ld	r2,_ino
	cp	r2,_nfiles
	jpr	ult,L20015
	ld	r7,_ecount
	callr	_free
L10003:
	ldm	r13,2(fp),#2
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 6
	}	/* _check */

.data

/*~~pass1:*/

.code

_pass1::
{
	sub	fp,#~L2
	ldm	526(fp),r12,#3
	ld	r14,r7
	ld	r2,@r14
	and	r2,#61440
	cp	r2,#16384
	jpr	ne,L10006
	lda	r6,12(r14)
	ld	r7,#_iaddr
	ldk	r5,#13
	callr	_l3tol
	subl	rr2,rr2
	ldl	~L1+512(fp),rr2
	ldk	r13,#0
	jpr	L89
L20021:
	ld	r7,r13
	callr	_bmap
	ldl	~L1+520(fp),rr2
	testl	rr2
	jpr	eq,L10006
	lda	r5,~L1(fp)
	ldl	rr6,rr2
	ld	r4,#512
	callr	_bread
	ldk	r12,#0
L20019:
	ldl	rr2,~L1+512(fp)
	cpl	rr2,8(r14)
	jpr	ge,L87
	addl	rr2,#16
	ldl	~L1+512(fp),rr2
	ld	r2,r12
	sla	r2,#4
	add	r2,#~L1
	add	r2,fp
	ld	~L1+516(fp),r2
	ld	r3,@r2
	ld	~L1+524(fp),r3
	test	r3
	jpr	eq,L92
	ld	r2,r3
	cp	r3,_nfiles
	jpr	ugt,L10009
	cp	r3,#1
	jpr	ugt,L97
L10009:
	ld	r4,~L1+516(fp)
	inc	r4,#2
	ld	r6,~L1+524(fp)
	ld	r5,_ino
	ld	r7,#L98
	callr	_printf
	inc	_nerror,#1
	jpr	L92
L97:
	clr	~L1+518(fp)
	jpr	L101
L20017:
	ld	r2,~L1+518(fp)
	add	r2,r2
	ld	r2,_ilist(r2)
	cp	r2,~L1+524(fp)
	jpr	ne,L99
	ld	r4,~L1+516(fp)
	inc	r4,#2
	ld	r6,~L1+524(fp)
	ld	r5,_ino
	ld	r7,#L103
	callr	_printf
	inc	_nerror,#1
L99:
	inc	~L1+518(fp),#1
L101:
	ld	r2,~L1+518(fp)
	add	r2,r2
	test	_ilist(r2)
	jpr	ne,L20017
	ld	r2,_ecount
	add	r2,~L1+524(fp)
	ld	r2,~L1+524(fp)
	ld	r3,_ecount
	add	r3,r2
	incb	@r3,#1
	ld	r2,~L1+524(fp)
	ld	r3,_ecount
	add	r3,r2
	testb	@r3
	jpr	ne,L92
	ld	r3,_ecount
	add	r3,r2
	ldb	@r3,#-1
L92:
	inc	r12,#1
	cp	r12,#32
	jpr	lt,L20019
L87:
	inc	r13,#1
L89:
	ldl	rr2,~L1+512(fp)
	cpl	rr2,8(r14)
	jpr	lt,L20021
L10006:
	ldm	r12,526(fp),#3
	add	fp,#~L2
	ret
	~L1 := 0
	~L2 := 532
	}	/* _pass1 */

.data

/*~~pass2:*/

.code

_pass2::
{
	dec	fp,#~L2
	ldm	0(fp),r13,#2
	ld	r14,r7
	ld	r13,_ino
	ld	r2,@r14
	and	r2,#61440
	test	r2
	jpr	ne,L106
	ld	r2,_ecount
	add	r2,r13
	testb	@r2
	jpr	eq,L10010
L106:
	ld	r2,_ecount
	add	r2,r13
	ldb	rl2,@r2
	extsb	r2
	and	r2,#255
	cp	r2,2(r14)
	jpr	ne,L107
	test	2(r14)
	jpr	ne,L10010
L107:
	cp	_ino,#2
	jpr	uge,L108
	test	2(r14)
	jpr	ne,L108
	ld	r2,_ecount
	add	r2,r13
	testb	@r2
	jpr	eq,L10010
L108:
	test	_headpr
	jpr	ne,L109
	ld	r7,#L110
	callr	_printf
	inc	_headpr,#1
L109:
	ld	r5,_ecount
	add	r5,r13
	ldb	rl5,@r5
	extsb	r5
	and	r5,#255
	ld	r6,_ino
	ld	r7,#L111
	ld	r4,2(r14)
	callr	_printf
L10010:
	ldm	r13,0(fp),#2
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 4
	}	/* _pass2 */

.data

/*~~bread:*/

.code

_bread::
{
	dec	fp,#~L2
	ld	8(fp),r14
	ldm	0(fp),r4,#4
	ldl	rr4,rr6
	ld	r2,#9
	sdal	rr4,r2
	ld	r7,_fi
	sub	r3,r3
	callr	_lseek
	ld	r7,_fi
	ld	r6,~L1+2(fp)
	ld	r5,~L1(fp)
	callr	_read
	cp	r2,~L1(fp)
	jpr	eq,L10013
	ld	r7,#L116
	ldl	rr4,~L1+4(fp)
	callr	_printf
	ldk	r14,#0
L20023:
	ld	r2,~L1+2(fp)
	add	r2,r14
	clrb	@r2
	inc	r14,#1
	cp	r14,#512
	jpr	lt,L20023
L10013:
	ld	r14,8(fp)
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 10
	}	/* _bread */

.data

/*~~bmap:*/

.code

_bmap::
{
	sub	fp,#~L2
	ld	0(fp),r7
	cp	r7,#10
	jpr	ge,L121
	ld	r2,r7
	sla	r2,#2
	ldl	rr2,_iaddr(r2)
	jpr	L10016
L121:
	dec	~L1(fp),#10
	cp	~L1(fp),#128
	jpr	le,L122
	ld	r7,#L123
	ld	r6,_ino
	callr	_printf
	subl	rr2,rr2
	jpr	L10016
L122:
	lda	r5,~L1+2(fp)
	ldl	rr6,_iaddr+40
	ld	r4,#512
	callr	_bread
	ld	r2,~L1(fp)
	sla	r2,#2
	add	r2,#~L1+2
	add	r2,fp
	ldl	rr2,@r2
L10016:
	add	fp,#~L2
	ret
	~L1 := 0
	~L2 := 514
	}	/* _bmap */

.data

.even
L48:
.byte	%42,%61,%64,%20,%66,%6c,%61,%67
.byte	%20,%25,%63,%a,%0
L53:
.byte	%63,%61,%6e,%6e,%6f,%74,%20,%6f
.byte	%70,%65,%6e,%20,%25,%73,%a,%0
L54:
.byte	%25,%73,%3a,%a,%0
L58:
.byte	%4f,%6e,%6c,%79,%20,%64,%6f,%69
.byte	%6e,%67,%20,%34,%30,%30,%30,%30
.byte	%20,%66,%69,%6c,%65,%73,%a,%0
L60:
.byte	%4e,%6f,%74,%20,%65,%6e,%6f,%75
.byte	%67,%68,%20,%63,%6f,%72,%65,%a
.byte	%0
L98:
.byte	%25,%35,%75,%20,%62,%61,%64,%3b
.byte	%20,%25,%75,%2f,%25,%2e,%31,%34
.byte	%73,%a,%0
L103:
.byte	%25,%35,%75,%20,%61,%72,%67,%3b
.byte	%20,%25,%75,%2f,%25,%2e,%31,%34
.byte	%73,%a,%0
L110:
.byte	%20,%20,%20,%20,%20,%65,%6e,%74
.byte	%72,%69,%65,%73,%20,%20,%6c,%69
.byte	%6e,%6b,%20,%63,%6e,%74,%a,%0
L111:
.byte	%25,%75,%9,%25,%64,%9,%25,%64
.byte	%a,%0
L116:
.byte	%72,%65,%61,%64,%20,%65,%72,%72
.byte	%6f,%72,%20,%25,%44,%a,%0
L123:
.byte	%25,%75,%20,%2d,%20,%68,%75,%67
.byte	%65,%20,%64,%69,%72,%65,%63,%74
.byte	%6f,%72,%79,%a,%0
.even

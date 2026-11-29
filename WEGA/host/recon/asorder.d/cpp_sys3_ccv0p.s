
fp		:= r15;
sp		:= r15;
_sccsid:
.byte	%40
.byte	%5b
.byte	%24
.byte	%5d
.byte	%63
.byte	%70
.byte	%70
.byte	%2e
.byte	%63
.byte	%9
.byte	%31
.byte	%2e
.byte	%35
.byte	%20
.byte	%20
.byte	%31
.byte	%32
.byte	%2f
.byte	%31
.byte	%30
.byte	%2f
.byte	%38
.byte	%32
.byte	%20
.byte	%31
.byte	%30
.byte	%3a
.byte	%33
.byte	%36
.byte	%3a
.byte	%30
.byte	%37
.byte	%20
.byte	%43
.byte	%6f
.byte	%70
.byte	%72
.byte	%2e
.byte	%31
.byte	%39
.byte	%38
.byte	%31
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
.byte	%2e
.byte	%0
.even
_savch::
.addr	_sbf
_warnc:
.byte	%fffe
.byte	0
.even
_fin::
.word	%0
.even
_fout::
.addr	__iob+8
.even
_nd::
.word	%1
.even
_sayflag::
.word	%0
.even
_bflag::
.word	%0
.even
_predef::
.addr	_prespc
.even
_prund::
.addr	_punspc
.comm	2,	_pbeg;
.comm	2,	_pend;
.comm	2,	_outp;
.comm	2,	_inp;
.comm	2,	_newp;
.comm	2,	_pbuf;
.comm	1,	_cinit;
.comm	267,	_macbit;
.comm	256,	_toktyp;
.comm	256,	_fastab;
.comm	256,	_slotab;
.comm	2,	_ptrtab;
.comm	1040,	_buffer;
.comm	16000,	_sbf;
.comm	2,	_mactop;
.comm	2,	_fretop;
.comm	28,	_bufstack;
.comm	28,	_instack;
.comm	28,	_endbuf;
.comm	2,	_plvl;
.comm	2,	_maclin;
.comm	2,	_macfil;
.comm	2,	_macnam;
.comm	2,	_maclvl;
.comm	2,	_macforw;
.comm	2,	_macdam;
.comm	20,	_inctop;
.comm	20,	_fnames;
.comm	20,	_dirnams;
.comm	20,	_fins;
.comm	20,	_lineno;
.comm	20,	_dirs;
.comm	2,	_pflag;
.comm	2,	_passcom;
.comm	2,	_rflag;
.comm	2,	_ifno;
.comm	40,	_prespc;
.comm	40,	_punspc;
.comm	2,	_exfail;
.comm	2,	_lastsym;
.comm	4000,	_stab;
.comm	2,	_defloc;
.comm	2,	_eifloc;
.comm	2,	_udfloc;
.comm	2,	_elsloc;
.comm	2,	_ulnloc;
.comm	2,	_incloc;
.comm	2,	_ifnloc;
.comm	2,	_uflloc;
.comm	2,	_ifloc;
.comm	2,	_ifdloc;
.comm	2,	_ysysloc;
.comm	2,	_varloc;
.comm	2,	_lneloc;
.comm	2,	_trulvl;
.comm	2,	_flslvl;
.comm	512,	__sobuf;
/*~~sayline:*/

.code

_sayline::
{
	test	_pflag
	jpr	ne,L10000
	test	_bflag
	jpr	ne,L95
	ld	r2,_ifno
	add	r2,r2
	ld	r5,_lineno(r2)
	ld	r2,_ifno
	add	r2,r2
	ld	r4,_fnames(r2)
	ld	r7,_fout
	ld	r6,#L97
	jpr	L20000
L95:
	ld	r2,_ifno
	add	r2,r2
	ld	r5,_lineno(r2)
	ld	r2,_ifno
	add	r2,r2
	ld	r4,_fnames(r2)
	ld	r7,_fout
	ld	r6,#L99
L20000:
	callr	_fprintf
L10000:
	ret
	~L1 := 0
	~L2 := 0
	}	/* _sayline */

.data

/*~~dump:*/

.code

_dump::
{
	dec	fp,#~L2
	ldm	0(fp),r12,#3
	ld	r14,_outp
	cp	r14,_inp
	jpr	eq,L10003
	test	_flslvl
	jpr	ne,L10003
	ld	r12,_fout
	jpr	L103
L20002:
	dec	2(r12),#1
	cp	2(r12),#0
	jpr	ge,L10007
	ldb	rl7,@r14
	extsb	r7
	ld	r6,r12
	callr	__flsbuf
	jpr	L10008
L10007:
	ld	r2,@r12
	inc	@r12,#1
	ldb	rl3,@r14
	ldb	@r2,rl3
	subb	rh3,rh3
	ld	r2,r3
L10008:
	ldb	rl3,@r14
	extsb	r3
	cp	r2,r3
	inc	r14,#1
L103:
	cp	r14,_inp
	jpr	ult,L20002
	ld	_outp,r14
L10003:
	ldm	r12,0(fp),#3
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 6
	}	/* _dump */

.data

/*~~refill:*/

.code

_refill::
{
	dec	fp,#~L2
	ldm	6(fp),r11,#4
	ld	r14,r7
	callr	_dump
	ld	r2,r14
	sub	r2,_inp
	ld	r3,_pbuf
	sub	r3,r2
	ld	r13,r3
	ld	r12,_inp
	lda	r2,1(r13)
	cp	r2,_pbeg
	jpr	ugt,L109
	ld	r7,#L111
	callr	_pperror
	ld	r13,_pbeg
	ld	r2,_inp
	add	r2,#512
	ld	r14,r2
L109:
	ld	r2,r13
	sub	r2,_inp
	add	r2,_macdam
	ld	_macdam,r2
	ld	_inp,r13
	ld	_outp,r13
	jpr	L112
L20004:
	ldb	rl2,@r12
	ldb	@r13,rl2
	inc	r12,#1
	inc	r13,#1
L112:
	cp	r12,r14
	jpr	ult,L20004
	ld	r14,r13
L116:
	ld	r2,_ifno
	add	r2,r2
	ld	r3,_mactop
	cp	r3,_inctop(r2)
	jpr	le,L117
	dec	_mactop,#1
	ld	r2,_mactop
	add	r2,r2
	ld	r12,_instack(r2)
	ld	r13,_pbuf
L121:
	ld	r2,r12
	inc	r12,#1
	ld	r3,r13
	inc	r13,#1
	ldb	rl0,@r2
	ldb	@r3,rl0
	testb	rl0
	jpr	ne,L121
	ld	r2,_mactop
	add	r2,r2
	cp	r12,_endbuf(r2)
	jpr	ult,L121
	ld	r2,r13
	dec	r2,#1
	ld	_pend,r2
	cp	_fretop,#14
	jpr	ge,L123
	ld	r2,_mactop
	add	r2,r2
	ld	r3,_fretop
	add	r3,r3
	ld	r0,_instack(r2)
	ld	_bufstack(r3),r0
	inc	_fretop,#1
	jpr	L123
L20009:
	ld	r2,_pbuf
	add	r2,r11
	ld	_pend,r2
	clrb	@r2
L123:
	ld	r2,r14
	jpr	L10009
L117:
	clr	_maclvl
	ld	r7,_fin
	ld	r6,_pbuf
	ld	r5,#512
	callr	_read
	ld	r11,r2
	cp	r2,#0
	jpr	gt,L20009
	test	_ifno
	jpr	ne,L126
	test	_plvl
	jpr	eq,L127
	ld	r2,_plvl
	ld	~L1(fp),r2
	ld	r2,_ifno
	add	r2,r2
	ld	r3,_lineno(r2)
	ld	~L1+2(fp),r3
	ld	r2,_ifno
	add	r2,r2
	ld	r3,_fnames(r2)
	ld	~L1+4(fp),r3
	ld	r2,_ifno
	add	r2,r2
	ld	r3,_maclin
	ld	_lineno(r2),r3
	ld	r2,_ifno
	add	r2,r2
	ld	r3,_macfil
	ld	_fnames(r2),r3
	ld	r7,#L128
	ld	r6,_macnam
	callr	_pperror
	ld	r2,_ifno
	add	r2,r2
	ld	r3,~L1+2(fp)
	ld	_lineno(r2),r3
	ld	r2,_ifno
	add	r2,r2
	ld	r3,~L1+4(fp)
	ld	_fnames(r2),r3
	ld	r13,r14
	ldb	@r13,#10
L20005:
	inc	r13,#1
	dec	~L1(fp),#1
	cp	~L1(fp),#0
	jpr	ge,L20007
	ld	_pend,r13
	clrb	@r13
	cp	_plvl,#0
	jpr	ge,L123
	clr	_plvl
	jpr	L123
L20007:
	ldb	@r13,#41
	jpr	L20005
L127:
	ld	_inp,r14
	callr	_dump
	ld	r7,_exfail
	callr	_exit
L126:
	ld	r7,_fin
	callr	_close
	dec	_ifno,#1
	ld	r2,_ifno
	add	r2,r2
	ld	r3,_fins(r2)
	ld	_fin,r3
	ld	r2,_ifno
	add	r2,r2
	ld	r3,_dirnams(r2)
	ld	_dirs,r3
	callr	_sayline
	jpr	L116
L10009:
	ldm	r11,6(fp),#4
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 14
	}	/* _refill */

.data

.even
L136:
.word	%0
.even
/*~~cotoken:*/

.code

_cotoken::
{
	.data
	.even
L345:
	.word	L147
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L235
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L161
	.word	L217
	.word	L145
	.word	L145
	.word	L145
	.word	L153
	.word	L217
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L145
	.word	L183
	.word	L257
	.word	L257
	.word	L257
	.word	L257
	.word	L257
	.word	L257
	.word	L257
	.word	L257
	.word	L257
	.word	L257
	.word	L145
	.word	L145
	.word	L169
	.word	L161
	.word	L169
	.word	L145
	.word	L145
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L145
	.word	L176
	.word	L145
	.word	L145
	.word	L313
	.word	L145
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L313
	.word	L145
	.word	L153
	.code
	dec	fp,#~L2
	ldm	2(fp),r12,#3
	ld	r14,r7
	test	L136
	jpr	ne,L138
L143:
	ld	r2,r14
	inc	r14,#1
	ldb	rl2,@r2
	extsb	r2
	ld	r3,_ptrtab
	add	r3,r2
	ldb	rl2,@r3
	extsb	r2
	bit	r2,#1
	jpr	eq,L143
	ld	r2,r14
	dec	r2,#1
	ld	_inp,r2
	ldb	rl2,@r2
	extsb	r2
	cp	r2,#124
	jpr	ugt,L145
	rl	r2,#1
	ld	r2,L345(r2)
	jp	@r2
L147:
	dec	r14,#1
	cp	r14,_pend
	jpr	ult,L148
	ld	r7,r14
	callr	_refill
	ld	r14,r2
	jpr	L143
L148:
	inc	r14,#1
L145:
	cp	_ptrtab,#_slotab+128
	jpr	ne,L143
L20040:
	ld	r2,r14
	jpr	L10012
L153:
	ld	r2,r14
	inc	r14,#1
	ldb	rl2,@r2
	ld	r3,_inp
	ldb	rl3,@r3
	cpb	rl2,rl3
	jpr	eq,L145
	dec	r14,#1
	cp	r14,_pend
	jpr	ult,L145
	ld	r7,r14
	callr	_refill
	ld	r14,r2
	jpr	L153
L161:
	ld	r2,r14
	inc	r14,#1
	ldb	rl2,@r2
	cpb	rl2,#61
	jpr	eq,L145
	dec	r14,#1
	cp	r14,_pend
	jpr	ult,L145
	ld	r7,r14
	callr	_refill
	ld	r14,r2
	jpr	L161
L169:
	ld	r2,r14
	inc	r14,#1
	ldb	rl2,@r2
	cpb	rl2,#61
	jpr	eq,L145
	ldb	rl2,-2(r14)
	cpb	rl2,-1(r14)
	jpr	eq,L145
	dec	r14,#1
	cp	r14,_pend
	jpr	ult,L145
	ld	r7,r14
	callr	_refill
	ld	r14,r2
	jpr	L169
L177:
	dec	r14,#1
	cp	r14,_pend
	jpr	ult,L148
	ld	r7,r14
	callr	_refill
	ld	r14,r2
L176:
	ld	r2,r14
	inc	r14,#1
	ldb	rl2,@r2
	cpb	rl2,#10
	jpr	ne,L177
	ld	r2,_ifno
	add	r2,r2
	inc	_lineno(r2),#1
	jpr	L145
L20010:
	ld	_inp,r14
	jpr	L20037
L20012:
	ld	_inp,r14
	ld	r7,r14
	callr	_refill
	ld	r14,r2
	ld	r2,_fout
	dec	2(r2),#1
	ld	r2,2(r2)
	cp	r2,#0
	jpr	ge,L10016
	ld	r7,#47
	ld	r6,_fout
	callr	__flsbuf
	jpr	L10017
L10016:
	ld	r2,_fout
	inc	@r2,#1
	ld	r2,@r2
	dec	r2,#1
	ldb	@r2,#47
	ldb	rl2,#47
	subb	rh2,rh2
L10017:
	dec	r14,#3
	ld	_inp,r14
	ld	_outp,r14
	ldb	@r14,#47
	inc	r14,#1
	ldb	@r14,#42
	inc	r14,#1
	ldb	@r14,#42
	inc	r14,#1
	jpr	L194
L20014:
	test	_passcom
	jpr	eq,L20010
	ld	r2,r14
	sub	r2,_inp
	cp	r2,#512
	jpr	ge,L20012
L20037:
	ld	r7,r14
	callr	_refill
	ld	r14,r2
L194:
	ld	r2,r14
	inc	r14,#1
	ldb	rl2,@r2
	cpb	rl2,#47
	jpr	eq,L196
	dec	r14,#1
	cp	r14,_pend
	jpr	uge,L20014
	jpr	L189
L20018:
	ld	r2,_ifno
	add	r2,r2
	inc	_lineno(r2),#1
	test	_passcom
	jpr	ne,L189
	ld	r2,_fout
	dec	2(r2),#1
	ld	r2,2(r2)
	cp	r2,#0
	jpr	ge,L10018
	ldk	r7,#10
	ld	r6,_fout
	callr	__flsbuf
	jpr	L189
L10018:
	ld	r2,_fout
	inc	@r2,#1
	ld	r2,@r2
	dec	r2,#1
	ldb	@r2,#10
	ldb	rl2,#10
	subb	rh2,rh2
	jpr	L189
L20020:
	test	_passcom
	jpr	ne,L208
	ld	_inp,r14
L20043:
	ld	r7,r14
	callr	_refill
	ld	r14,r2
	jpr	L189
L208:
	ld	r2,r14
	sub	r2,_inp
	cp	r2,#512
	jpr	lt,L20043
	ld	_inp,r14
	ld	r7,r14
	callr	_refill
	ld	r14,r2
	ld	r2,_fout
	dec	2(r2),#1
	ld	r2,2(r2)
	cp	r2,#0
	jpr	ge,L10020
	ld	r7,#42
	ld	r6,_fout
	callr	__flsbuf
	jpr	L10021
L10020:
	ld	r2,_fout
	inc	@r2,#1
	ld	r2,@r2
	dec	r2,#1
	ldb	@r2,#42
	ldb	rl2,#42
	subb	rh2,rh2
L10021:
	ld	r2,_fout
	dec	2(r2),#1
	ld	r2,2(r2)
	cp	r2,#0
	jpr	ge,L10022
	ld	r7,#47
	ld	r6,_fout
	callr	__flsbuf
	jpr	L10023
L10022:
	ld	r2,_fout
	inc	@r2,#1
	ld	r2,@r2
	dec	r2,#1
	ldb	@r2,#47
	ldb	rl2,#47
	subb	rh2,rh2
L10023:
	dec	r14,#2
	ld	_inp,r14
	ld	_outp,r14
	ldb	@r14,#47
	inc	r14,#1
	ldb	@r14,#42
	jpr	L207
L20022:
	ld	_inp,r14
	ld	_outp,r14
	dec	_flslvl,#1
	jpr	L143
L184:
	dec	r14,#1
	cp	r14,_pend
	jpr	ult,L145
	ld	r7,r14
	callr	_refill
	ld	r14,r2
L183:
	ld	r2,r14
	inc	r14,#1
	ldb	rl2,@r2
	cpb	rl2,#42
	jpr	ne,L184
	test	_passcom
	jpr	ne,L189
	ld	r2,r14
	dec	r2,#2
	ld	_inp,r2
	callr	_dump
	inc	_flslvl,#1
L189:
	ld	r2,r14
	inc	r14,#1
	ldb	rl2,@r2
	extsb	r2
	ldb	rl2,_fastab+128(r2)
	extsb	r2
	bit	r2,#3
	jpr	eq,L189
	cpb	-1(r14),#42
	jpr	eq,L194
	cpb	-1(r14),#10
	jpr	eq,L20018
	dec	r14,#1
	cp	r14,_pend
	jpr	uge,L20020
L207:
	inc	r14,#1
	jpr	L189
L196:
	test	_passcom
	jpr	eq,L20022
	jpr	L145
L217:
	ldb	rl2,-1(r14)
	ldb	~L1+1(fp),rl2
	jpr	L221
L20025:
	cpb	-1(r14),#10
	jpr	ne,L224
	dec	r14,#1
	jpr	L145
L224:
	cpb	-1(r14),#92
	jpr	eq,L228
	dec	r14,#1
	cp	r14,_pend
	jpr	ult,L233
	ld	r7,r14
	callr	_refill
	ld	r14,r2
	jpr	L221
L20024:
	ld	r7,r14
	callr	_refill
	ld	r14,r2
L228:
	ld	r2,r14
	inc	r14,#1
	ldb	rl2,@r2
	cpb	rl2,#10
	jpr	ne,L229
	ld	r2,_ifno
	add	r2,r2
	inc	_lineno(r2),#1
	ld	_sayflag,#1
	jpr	L221
L229:
	dec	r14,#1
	cp	r14,_pend
	jpr	uge,L20024
L233:
	inc	r14,#1
L221:
	ld	r2,r14
	inc	r14,#1
	ldb	rl2,@r2
	extsb	r2
	ldb	rl2,_fastab+128(r2)
	extsb	r2
	bit	r2,#4
	jpr	eq,L221
	ldb	rl2,-1(r14)
	cpb	rl2,~L1+1(fp)
	jpr	ne,L20025
	jpr	L145
L235:
	ld	r2,_ifno
	add	r2,r2
	inc	_lineno(r2),#1
	cp	_ptrtab,#_slotab+128
	jpr	ne,L138
	ld	L136,#1
	jpr	L20040
L138:
	clr	L136
	test	_sayflag
	jpr	eq,L240
	ld	_inp,r14
	callr	_dump
	callr	_sayline
	clr	_sayflag
L240:
	ld	r2,r14
	inc	r14,#1
	ldb	rl2,@r2
	cpb	rl2,#35
	jpr	eq,L20040
	dec	r14,#1
	ld	_inp,r14
	cp	r14,_pend
	jpr	ult,L143
	ld	r7,r14
	callr	_refill
	ld	r14,r2
	jpr	L240
L257:
	ld	r2,r14
	inc	r14,#1
	ldb	rl2,@r2
	extsb	r2
	ldb	rl2,_fastab+128(r2)
	extsb	r2
	bit	r2,#2
	jpr	ne,L257
	dec	r14,#1
	cp	r14,_pend
	jpr	ult,L145
	ld	r7,r14
	callr	_refill
	ld	r14,r2
	jpr	L257
L313:
	test	_flslvl
	jpr	eq,L318
	jpr	L341
L20039:
	ldb	rl2,@r14
	extsb	r2
	ld	r12,r2
	inc	r14,#1
	ldb	rl2,_fastab+128(r12)
	extsb	r2
	bit	r2,#0
	jpr	ne,L20027
L321:
	dec	r14,#1
	cp	r14,_pend
	jpr	uge,L20032
L338:
	ld	r7,_inp
	ld	r6,r14
	sub	r5,r5
	callr	_slookup
	test	_newp
	jpr	eq,L145
	ld	r14,_newp
	jpr	L143
L20027:
	ldb	rl2,_macbit+128(r12)
	extsb	r2
	bit	r2,#1
	jpr	eq,L341
	ldb	rl2,@r14
	extsb	r2
	ld	r13,r2
	inc	r14,#1
	ldb	rl2,_fastab+128(r13)
	extsb	r2
	bit	r2,#0
	jpr	eq,L321
	ldb	rl2,_macbit+128(r13)
	extsb	r2
	bit	r2,#2
	jpr	eq,L341
	ldb	rl2,@r14
	extsb	r2
	ld	r12,r2
	inc	r14,#1
	ldb	rl2,_fastab+128(r12)
	extsb	r2
	bit	r2,#0
	jpr	eq,L321
	ldb	rl2,_macbit+128(r12)
	extsb	r2
	bit	r2,#3
	jpr	eq,L341
	ldb	rl2,@r14
	extsb	r2
	ld	r13,r2
	inc	r14,#1
	ldb	rl2,_fastab+128(r13)
	extsb	r2
	bit	r2,#0
	jpr	eq,L321
	ldb	rl2,_macbit+128(r13)
	extsb	r2
	bit	r2,#4
	jpr	eq,L341
	ldb	rl2,@r14
	extsb	r2
	ld	r12,r2
	inc	r14,#1
	ldb	rl2,_fastab+128(r12)
	extsb	r2
	bit	r2,#0
	jpr	eq,L321
	ldb	rl2,_macbit+128(r12)
	extsb	r2
	bit	r2,#5
	jpr	eq,L341
	ldb	rl2,@r14
	extsb	r2
	ld	r13,r2
	inc	r14,#1
	ldb	rl2,_fastab+128(r13)
	extsb	r2
	bit	r2,#0
	jpr	eq,L321
	ldb	rl2,_macbit+128(r13)
	extsb	r2
	bit	r2,#6
	jpr	eq,L341
	ldb	rl2,@r14
	extsb	r2
	ld	r12,r2
	inc	r14,#1
	ldb	rl2,_fastab+128(r12)
	extsb	r2
	bit	r2,#0
	jpr	eq,L321
	ldb	rl2,_macbit+128(r12)
	extsb	r2
	bit	r2,#7
	jpr	eq,L341
L335:
	ld	r2,r14
	inc	r14,#1
	ldb	rl2,@r2
	extsb	r2
	ldb	rl2,_fastab+128(r2)
	extsb	r2
	bit	r2,#0
	jpr	ne,L335
	dec	r14,#1
	cp	r14,_pend
	jpr	ult,L338
L20032:
	ld	r7,r14
	callr	_refill
	ld	r2,_inp
	inc	r2,#1
	ld	r14,r2
L318:
	ldb	rl2,-1(r14)
	extsb	r2
	ld	r13,r2
	ldb	rl2,_macbit+128(r13)
	extsb	r2
	bit	r2,#0
	jpr	ne,L20039
L341:
	ld	r2,r14
	inc	r14,#1
	ldb	rl2,@r2
	extsb	r2
	ldb	rl2,_fastab+128(r2)
	extsb	r2
	bit	r2,#0
	jpr	ne,L341
	dec	r14,#1
	cp	r14,_pend
	jpr	ult,L145
	ld	r7,r14
	callr	_refill
	ld	r14,r2
	jpr	L341
L10012:
	ldm	r12,2(fp),#3
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 8
	}	/* _cotoken */

.data

/*~~skipbl:*/

.code

_skipbl::
{
	dec	fp,#~L2
	ld	0(fp),r14
	ld	r14,r7
L351:
	ld	_inp,r14
	ld	_outp,r14
	ld	r7,r14
	callr	_cotoken
	ld	r14,r2
	ld	r2,_inp
	ldb	rl2,@r2
	extsb	r2
	cpb	_toktyp+128(r2),#1
	jpr	eq,L351
	ld	r2,r14
	ld	r14,0(fp)
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 2
	}	/* _skipbl */

.data

/*~~unfill:*/

.code

_unfill::
{
	dec	fp,#~L2
	ldm	0(fp),r11,#4
	ld	r14,r7
	cp	_mactop,#14
	jpr	lt,L354
	ld	r7,#L355
	ld	r6,_macnam
	callr	_pperror
	jpr	L20047
L20053:
	dec	_fretop,#1
	ld	r2,_fretop
	add	r2,r2
	ld	r13,_bufstack(r2)
	jpr	L359
L20049:
	ld	r7,r14
	callr	_refill
L20047:
	ld	r2,_pend
	ld	_inp,r2
	ld	r14,r2
	callr	_dump
	ld	r2,_ifno
	add	r2,r2
	ld	r3,_mactop
	cp	r3,_inctop(r2)
	jpr	gt,L20049
L354:
	cp	_fretop,#0
	jpr	gt,L20053
	ld	r13,_savch
	ld	r2,r13
	add	r2,#512
	ld	_savch,r2
	cp	r2,#_sbf+16000
	jpr	ult,L360
	ld	r7,#L361
	callr	_pperror
	ld	r7,_exfail
	callr	_exit
L360:
	ld	r2,_savch
	clrb	@r2
	inc	_savch,#1
L359:
	ld	r2,_mactop
	add	r2,r2
	ld	_instack(r2),r13
	ld	r2,_pend
	sub	r2,#512
	ld	r12,r2
	cp	r2,r14
	jpr	uge,L366
	ld	r12,r14
L366:
	ld	r2,r12
	inc	r12,#1
	ld	r3,r13
	inc	r13,#1
	ldb	rl0,@r2
	ldb	@r3,rl0
	testb	rl0
	jpr	ne,L366
	cp	r12,_pend
	jpr	ult,L366
	ld	r2,_mactop
	add	r2,r2
	ld	_endbuf(r2),r13
	inc	_mactop,#1
	ld	r2,_pbuf
	add	r2,#512
	ld	r13,r2
	ld	r2,_pend
	sub	r2,#512
	ld	r12,r2
	ld	_pend,r13
	cp	r2,r14
	jpr	uge,L370
	ld	r12,r14
	jpr	L370
L20051:
	dec	r12,#1
	dec	r13,#1
	ldb	rl2,@r12
	ldb	@r13,rl2
L370:
	cp	r12,_outp
	jpr	ugt,L20051
	cp	r13,_pbeg
	jpr	ugt,L372
	ld	r7,#L373
	callr	_pperror
L372:
	ld	r2,r13
	sub	r2,_outp
	ld	r11,r2
	ld	r2,_outp
	add	r2,r11
	ld	_outp,r2
	ld	r2,_inp
	add	r2,r11
	ld	_inp,r2
	ld	r2,_macdam
	add	r2,r11
	ld	_macdam,r2
	ld	r2,r14
	add	r2,r11
	ldm	r11,0(fp),#4
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 8
	}	/* _unfill */

.data

/*~~doincl:*/

.code

_doincl::
{
	sub	fp,#~L2
	ldm	522(fp),r13,#2
	callr	_skipbl
	ld	r14,r2
	lda	r13,~L1+8(fp)
	ld	r2,_inp
	inc	_inp,#1
	cpb	@r2,#60
	jpr	ne,L376
	ld	~L1+2(fp),#1
L379:
	ld	_inp,r14
	ld	_outp,r14
	ld	r7,r14
	callr	_cotoken
	ld	r14,r2
	ld	r2,_inp
	cpb	@r2,#10
	jpr	ne,L380
	dec	r14,#1
	jpr	L20058
L20061:
	clr	~L1+2(fp)
	jpr	L386
L20055:
	ld	r2,_inp
	ldb	rl3,@r2
	ldb	@r13,rl3
	inc	_inp,#1
	inc	r13,#1
L386:
	cp	r14,_inp
	jpr	ugt,L20055
	dec	r13,#1
	ldb	rl2,@r13
	cpb	rl2,#34
	jpr	ne,L384
L20058:
	clrb	@r13
	jpr	L384
L380:
	ld	r2,_inp
	cpb	@r2,#62
	jpr	eq,L20058
L382:
	cp	r14,_inp
	jpr	ule,L379
	ld	r2,_inp
	ldb	rl3,@r2
	ldb	@r13,rl3
	inc	_inp,#1
	inc	r13,#1
	jpr	L382
L376:
	ld	r2,_inp
	cpb	-1(r2),#34
	jpr	eq,L20061
	ld	r7,#L390
	sub	r6,r6
	callr	_pperror
	ld	~L1+2(fp),#2
L384:
	inc	_flslvl,#1
L393:
	ld	_inp,r14
	ld	_outp,r14
	ld	r7,r14
	callr	_cotoken
	ld	r14,r2
	ld	r2,_inp
	cpb	@r2,#10
	jpr	ne,L393
	dec	_flslvl,#1
	ld	_inp,r14
	callr	_dump
	cp	~L1+2(fp),#2
	jpr	eq,L411
	ld	r2,_ifno
	inc	r2,#1
	cp	r2,#10
	jpr	lt,L395
	ld	r7,#L396
	sub	r6,r6
L20059:
	callr	_pperror
	jpr	L411
L395:
	ld	r2,_savch
	ld	~L1+6(fp),r2
	cp	r2,#_sbf+15488
	jpr	ule,L397
	ld	r7,#L398
	callr	_pperror
	ld	r7,_exfail
	callr	_exit
L397:
	clr	~L1(fp)
	ld	r2,~L1+2(fp)
	add	r2,r2
	add	r2,#_dirs
	ld	~L1+4(fp),r2
L401:
	ld	r2,~L1+4(fp)
	test	@r2
	jpr	eq,L400
	cpb	~L1+8(fp),#47
	jpr	eq,L10033
	ld	r2,@r2
	testb	@r2
	jpr	ne,L402
L10033:
	lda	r6,~L1+8(fp)
	ld	r7,~L1+6(fp)
	callr	_strcpy
	jpr	L404
L402:
	ld	r6,~L1+4(fp)
	ld	r6,@r6
	ld	r7,~L1+6(fp)
	callr	_strcpy
	ld	r7,~L1+6(fp)
	ld	r6,#L406
	callr	_strcat
	lda	r6,~L1+8(fp)
	ld	r7,~L1+6(fp)
	callr	_strcat
L404:
	ld	r7,~L1+6(fp)
	sub	r6,r6
	callr	_open
	ld	r3,_ifno
	inc	r3,#1
	add	r3,r3
	ld	_fins(r3),r2
	cp	r2,#0
	jpr	le,L399
	ld	~L1(fp),#1
	inc	_ifno,#1
	ld	r2,_ifno
	add	r2,r2
	ld	r3,_fins(r2)
	ld	_fin,r3
L400:
	test	~L1(fp)
	jpr	ne,L409
	lda	r6,~L1+8(fp)
	ld	r7,#L410
	jpr	L20059
L399:
	inc	~L1+4(fp),#2
	jpr	L401
L409:
	ld	r2,_ifno
	add	r2,r2
	ld	_lineno(r2),#1
	ld	r2,_ifno
	add	r2,r2
	ld	r13,~L1+6(fp)
	ld	_fnames(r2),r13
L412:
	ld	r2,r13
	inc	r13,#1
	testb	@r2
	jpr	ne,L412
	ld	_savch,r13
	ld	r7,~L1+6(fp)
	callr	_copy
	ld	~L1+520(fp),r2
	ld	r7,r2
	callr	_trmdir
	ld	_dirs,r2
	ld	r3,_ifno
	add	r3,r3
	ld	_dirnams(r3),r2
	callr	_sayline
	jpr	L414
L20057:
	ld	r7,r14
	callr	_unfill
	ld	r14,r2
L414:
	cp	r14,_pend
	jpr	ult,L20057
	ld	r2,_ifno
	add	r2,r2
	ld	r3,_mactop
	ld	_inctop(r2),r3
L411:
	ld	r2,r14
	ldm	r13,522(fp),#2
	add	fp,#~L2
	ret
	~L1 := 0
	~L2 := 526
	}	/* _doincl */

.data

/*~~equfrm:*/

.code

_equfrm::
{
	dec	fp,#~L2
	ldm	4(fp),r12,#3
	ld	r14,r7
	ld	r13,r6
	ld	r12,r5
	ldb	rl2,@r12
	ldb	~L1+1(fp),rl2
	clrb	@r12
	ld	r7,r14
	ld	r6,r13
	callr	_strcmp
	ld	~L1+2(fp),r2
	ldb	rl2,~L1+1(fp)
	ldb	@r12,rl2
	cp	~L1+2(fp),#0
	ldk	r2,#0
	tcc	eq,r2
	ldm	r12,4(fp),#3
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 10
	}	/* _equfrm */

.data

/*~~dodef:*/

.code

_dodef::
{
	sub	fp,#~L2
	ldm	594(fp),r12,#3
	ld	0(fp),r7
	cp	_savch,#_sbf+15488
	jpr	ule,L421
	ld	r7,#L422
	callr	_pperror
	jpr	L20078
L421:
	ld	r2,_savch
	ld	~L1+16(fp),r2
	inc	_flslvl,#1
	ld	r7,~L1(fp)
	callr	_skipbl
	ld	~L1(fp),r2
	ld	r14,_inp
	ldb	rl2,@r14
	extsb	r2
	cpb	_toktyp+128(r2),#2
	jpr	eq,L423
	ld	r7,#L425
	callr	_ppwarn
	jpr	L426
L20063:
	ld	r7,~L1(fp)
	callr	_skipbl
	ld	~L1(fp),r2
L426:
	ld	r2,_inp
	cpb	@r2,#10
	jpr	ne,L20063
	jpr	L20078
L423:
	ld	r7,r14
	ld	r6,~L1(fp)
	ldk	r5,#1
	callr	_slookup
	ld	~L1+12(fp),r2
	ld	r3,2(r2)
	ld	~L1+14(fp),r3
	test	r3
	jpr	eq,L428
	ld	r2,~L1+16(fp)
	ld	_savch,r2
L428:
	ld	~L1+6(fp),#1
	ld	r12,r14
	jpr	L429
L20065:
	ldb	rl2,@r12
	extsb	r2
	ld	~L1+8(fp),r2
	inc	r12,#1
	ldb	rl3,~L1+7(fp)
	orb	rl3,_macbit+128(r2)
	ldb	_macbit+128(r2),rl3
	ld	r2,~L1+6(fp)
	add	r2,r2
	and	r2,#255
	ld	~L1+6(fp),r2
	cp	r12,~L1(fp)
L429:
	cp	r12,~L1(fp)
	jpr	ult,L20065
	clr	~L1+10(fp)
	ld	r2,~L1(fp)
	ld	_inp,r2
	ld	_outp,r2
	ld	r7,~L1(fp)
	callr	_cotoken
	ld	~L1(fp),r2
	ld	r14,_inp
	cpb	@r14,#40
	jpr	ne,L433
	lda	r12,~L1+80(fp)
	lda	r2,~L1+18(fp)
	ld	~L1+2(fp),r2
L436:
	ld	r7,~L1(fp)
	callr	_skipbl
	ld	~L1(fp),r2
	ld	r14,_inp
	cpb	@r14,#10
	jpr	ne,L437
	ld	r2,_ifno
	add	r2,r2
	dec	_lineno(r2),#1
	dec	~L1(fp),#1
	ld	r6,~L1+12(fp)
	ld	r6,@r6
	ld	r7,#L438
	callr	_pperror
L435:
	test	~L1+10(fp)
	jpr	ne,L450
	dec	~L1+10(fp),#1
	jpr	L450
L437:
	cpb	@r14,#41
	jpr	eq,L435
	cpb	@r14,#44
	jpr	eq,L436
	ldb	rl2,@r14
	extsb	r2
	cpb	_toktyp+128(r2),#2
	jpr	eq,L441
	ld	r2,~L1(fp)
	ldb	rl2,@r2
	extsb	r2
	ld	~L1+8(fp),r2
	ld	r2,~L1(fp)
	clrb	@r2
	ld	r7,#L442
	jpr	L20083
L20085:
	ld	r2,~L1(fp)
	ldb	rl2,@r2
	extsb	r2
	ld	~L1+8(fp),r2
	ld	r2,~L1(fp)
	clrb	@r2
	ld	r7,#L445
L20083:
	ld	r6,r14
	callr	_pperror
	ld	r2,~L1(fp)
	ldb	rl3,~L1+9(fp)
	ldb	@r2,rl3
	jpr	L436
L441:
	lda	r2,~L1+80(fp)
	cp	r2,~L1+2(fp)
	jpr	ule,L20085
	ld	r2,~L1+2(fp)
	ld	@r2,r12
	inc	~L1+2(fp),#2
	jpr	L447
L20067:
	ldb	rl2,@r14
	ldb	@r12,rl2
	inc	r14,#1
	inc	r12,#1
L447:
	cp	r14,~L1(fp)
	jpr	ult,L20067
	clrb	@r12
	inc	r12,#1
	inc	~L1+10(fp),#1
	jpr	L436
L433:
	cpb	@r14,#10
	jpr	ne,L450
	ld	r2,_ifno
	add	r2,r2
	dec	_lineno(r2),#1
	dec	~L1(fp),#1
L450:
	ld	r13,_savch
	ld	~L1+16(fp),r13
	jpr	L454
L20068:
	ldk	r7,#10
	ld	r6,_fout
	callr	__flsbuf
	jpr	L454
L20070:
	cpb	1(r14),#10
	jpr	ne,L455
	ld	r2,_fout
	dec	2(r2),#1
	ld	r2,2(r2)
	cp	r2,#0
	jpr	lt,L20068
	ld	r2,_fout
	inc	@r2,#1
	ld	r2,@r2
	dec	r2,#1
	ldb	@r2,#10
	ldb	rl2,#10
	subb	rh2,rh2
L454:
	ld	r2,~L1(fp)
	ld	_inp,r2
	ld	_outp,r2
	ld	r7,~L1(fp)
	callr	_cotoken
	ld	~L1(fp),r2
	ld	r14,_inp
	cpb	@r14,#92
	jpr	eq,L20070
L455:
	cpb	@r14,#10
	jpr	eq,L453
	test	~L1+10(fp)
	jpr	eq,L478
	ldb	rl2,@r14
	extsb	r2
	cpb	_toktyp+128(r2),#2
	jpr	ne,L458
	ld	r2,~L1+2(fp)
	ld	~L1+4(fp),r2
L461:
	lda	r2,~L1+18(fp)
	dec	~L1+4(fp),#2
	cp	r2,~L1+4(fp)
	jpr	ugt,L478
	ld	r7,~L1+4(fp)
	ld	r7,@r7
	ld	r6,r14
	ld	r5,~L1(fp)
	callr	_equfrm
	test	r2
	jpr	eq,L461
	lda	r2,~L1+18(fp)
	ld	r3,~L1+4(fp)
	sub	r3,r2
	sra	r3,#1
	inc	r3,#1
	ldb	@r13,rl3
	inc	r13,#1
	ldb	@r13,#-2
	inc	r13,#1
	ld	r14,~L1(fp)
L478:
	cp	r14,~L1(fp)
	jpr	uge,L454
	lda	r2,1(r14)
	cp	r2,~L1(fp)
	jpr	uge,L480
	cpb	@r14,#92
	jpr	ne,L480
	cpb	1(r14),#10
	jpr	ne,L480
	lda	r2,2(r14)
	ld	r14,r2
L480:
	ldb	rl2,@r14
	ldb	@r13,rl2
	inc	r14,#1
	inc	r13,#1
	jpr	L478
L458:
	cpb	@r14,#34
	jpr	eq,L10043
	cpb	@r14,#39
	jpr	ne,L478
L10043:
	ldb	rl2,@r14
	ldb	~L1+593(fp),rl2
	ldb	rl2,@r14
	ldb	@r13,rl2
	inc	r14,#1
	inc	r13,#1
L467:
	cp	r14,~L1(fp)
	jpr	uge,L478
	ldb	rl2,@r14
	cpb	rl2,~L1+593(fp)
	jpr	ne,L468
	jpr	L478
L20072:
	ldb	rl2,@r14
	extsb	r2
	ldb	rl2,_fastab+128(r2)
	extsb	r2
	bit	r2,#0
	jpr	ne,L469
	ldb	rl2,@r14
	ldb	@r13,rl2
	inc	r14,#1
	inc	r13,#1
L468:
	cp	r14,~L1(fp)
	jpr	ult,L20072
L469:
	ld	r12,r14
	jpr	L470
L20074:
	ldb	rl2,@r12
	extsb	r2
	ldb	rl2,_fastab+128(r2)
	extsb	r2
	bit	r2,#0
	jpr	eq,L471
	inc	r12,#1
L470:
	cp	r12,~L1(fp)
	jpr	ult,L20074
L471:
	ld	r2,~L1+2(fp)
	ld	~L1+4(fp),r2
L474:
	lda	r2,~L1+18(fp)
	dec	~L1+4(fp),#2
	cp	r2,~L1+4(fp)
	jpr	ugt,L476
	ld	r7,~L1+4(fp)
	ld	r7,@r7
	ld	r6,r14
	ld	r5,r12
	callr	_equfrm
	test	r2
	jpr	eq,L474
	lda	r2,~L1+18(fp)
	ld	r3,~L1+4(fp)
	sub	r3,r2
	sra	r3,#1
	inc	r3,#1
	ldb	@r13,rl3
	inc	r13,#1
	ldb	@r13,#-2
	inc	r13,#1
	ld	r14,r12
L476:
	cp	r14,r12
	jpr	uge,L467
	ldb	rl2,@r14
	ldb	@r13,rl2
	inc	r14,#1
	inc	r13,#1
	jpr	L476
L453:
	ldb	rl2,~L1+11(fp)
	ldb	@r13,rl2
	inc	r13,#1
	clrb	@r13
	inc	r13,#1
	ld	r12,~L1+14(fp)
	test	r12
	jpr	eq,L481
	dec	r12,#1
L482:
	dec	r12,#1
	testb	@r12
	jpr	ne,L482
	inc	r12,#1
	ld	r7,r12
	ld	r6,~L1+16(fp)
	callr	_strcmp
	test	r2
	jpr	eq,L484
	ld	r2,_ifno
	add	r2,r2
	dec	_lineno(r2),#1
	ld	r6,~L1+12(fp)
	ld	r6,@r6
	ld	r7,#L485
	callr	_ppwarn
	ld	r2,_ifno
	add	r2,r2
	inc	_lineno(r2),#1
	jpr	L481
L484:
	ld	r13,~L1+16(fp)
	jpr	L487
L481:
	ld	r2,r13
	dec	r2,#1
	ld	r3,~L1+12(fp)
	ld	2(r3),r2
L487:
	dec	_flslvl,#1
	ld	_inp,r14
	ld	_savch,r13
L20078:
	ld	r2,~L1(fp)
	ldm	r12,594(fp),#3
	add	fp,#~L2
	ret
	~L1 := 0
	~L2 := 600
	}	/* _dodef */

.data

/*~~control:*/

.code

_control::
{
	dec	fp,#~L2
	ldm	0(fp),r13,#2
	ld	r14,r7
L492:
	ld	_ptrtab,#_fastab+128
	ld	r7,r14
	callr	_cotoken
	ld	r14,r2
	ld	r2,_inp
	cpb	@r2,#10
	jpr	ne,L493
	inc	_inp,#1
L493:
	callr	_dump
	ld	_ptrtab,#_slotab+128
	ld	r7,r14
	callr	_skipbl
	ld	r14,r2
	dec	_inp,#1
	ld	r2,_inp
	ldb	@r2,#35
	ld	r2,_inp
	ld	_outp,r2
	inc	_flslvl,#1
	ld	r7,_inp
	ld	r6,r14
	sub	r5,r5
	callr	_slookup
	ld	r13,r2
	dec	_flslvl,#1
	cp	r2,_defloc
	jpr	ne,L494
	test	_flslvl
	jpr	ne,L496
	ld	r7,r14
	callr	_dodef
	jpr	L20092
L20097:
	test	_flslvl
	jpr	ne,L496
	ld	r7,r14
	callr	_doincl
L20092:
	ld	r14,r2
	jpr	L492
L494:
	cp	r13,_incloc
	jpr	eq,L20097
	cp	r13,_ifnloc
	jpr	ne,L500
	inc	_flslvl,#1
	ld	r7,r14
	callr	_skipbl
	ld	r14,r2
	ld	r7,_inp
	ld	r6,r2
	sub	r5,r5
	callr	_slookup
	ld	r13,r2
	dec	_flslvl,#1
	test	_flslvl
	jpr	ne,L501
	test	2(r13)
	jpr	eq,L20093
L501:
	inc	_flslvl,#1
	jpr	L496
L20099:
	inc	_flslvl,#1
	ld	r7,r14
	callr	_skipbl
	ld	r14,r2
	ld	r7,_inp
	ld	r6,r2
	sub	r5,r5
	callr	_slookup
	ld	r13,r2
	dec	_flslvl,#1
	test	_flslvl
	jpr	ne,L501
	test	2(r13)
	jpr	eq,L501
L20093:
	inc	_trulvl,#1
	jpr	L496
L500:
	cp	r13,_ifdloc
	jpr	eq,L20099
	cp	r13,_eifloc
	jpr	ne,L508
	test	_flslvl
	jpr	eq,L509
	dec	_flslvl,#1
	test	_flslvl
	jpr	eq,L20094
	jpr	L496
L20101:
	dec	_flslvl,#1
	test	_flslvl
	jpr	ne,L501
	inc	_trulvl,#1
L20094:
	callr	_sayline
	jpr	L496
L509:
	test	_trulvl
	jpr	ne,L20095
	ld	r7,#L514
	jpr	L20087
L20103:
	inc	_flslvl,#1
L20095:
	dec	_trulvl,#1
	jpr	L496
L508:
	cp	r13,_elsloc
	jpr	ne,L516
	test	_flslvl
	jpr	ne,L20101
	test	_trulvl
	jpr	ne,L20103
	ld	r7,#L523
	jpr	L20087
L516:
	cp	r13,_udfloc
	jpr	ne,L525
	test	_flslvl
	jpr	ne,L496
	inc	_flslvl,#1
	ld	r7,r14
	callr	_skipbl
	ld	r14,r2
	ld	r7,_inp
	ld	r6,r2
	ld	r5,#254
	callr	_slookup
	dec	_flslvl,#1
	jpr	L496
L525:
	cp	r13,_ifloc
	jpr	ne,L528
	ld	_newp,r14
	test	_flslvl
	jpr	ne,L530
	callr	_yyparse
	test	r2
	jpr	eq,L530
	inc	_trulvl,#1
	jpr	L531
L530:
	inc	_flslvl,#1
L531:
	ld	r14,_newp
	jpr	L496
L528:
	cp	r13,_lneloc
	jpr	ne,L533
	test	_flslvl
	jpr	ne,L496
	test	_pflag
	jpr	ne,L496
	ld	_inp,r14
	ld	r2,r14
	dec	r2,#7
	ld	_outp,r2
	ld	r7,r2
	ld	r6,#L536
	ldk	r5,#7
	callr	_strncpy
	callr	_dump
	jpr	L537
L20089:
	ld	r7,r14
	callr	_cotoken
	ld	r14,r2
L537:
	ld	r2,_inp
	cpb	@r2,#10
	jpr	ne,L20089
	callr	_dump
	dec	_outp,#3
	ld	r7,_outp
	ld	r6,#L539
	ldk	r5,#3
	callr	_strncpy
	jpr	L492
L533:
	inc	_inp,#1
	ld	r2,_inp
	cpb	@r2,#10
	jpr	ne,L541
	ld	_outp,r2
	jpr	L496
L541:
	ld	r7,#L543
L20087:
	sub	r6,r6
	callr	_pperror
L496:
	inc	_flslvl,#1
	jpr	L544
L20091:
	ld	_inp,r14
	ld	_outp,r14
	ld	r7,r14
	callr	_cotoken
	ld	r14,r2
L544:
	ld	r2,_inp
	cpb	@r2,#10
	jpr	ne,L20091
	dec	_flslvl,#1
	jpr	L492
	~L1 := 0
	~L2 := 4
	}	/* _control */

.data

/*~~stsym:*/

.code

_stsym::
{
	sub	fp,#~L2
	ldm	512(fp),r13,#2
	ld	r14,r7
	lda	r13,~L1(fp)
L547:
	ld	r2,r14
	inc	r14,#1
	ld	r3,r13
	inc	r13,#1
	ldb	rl0,@r2
	ldb	@r3,rl0
	testb	rl0
	jpr	ne,L547
	lda	r13,~L1(fp)
L549:
	ld	r2,r13
	inc	r13,#1
	ldb	rl2,@r2
	extsb	r2
	ldb	rl2,_fastab+128(r2)
	extsb	r2
	bit	r2,#0
	jpr	ne,L549
	dec	r13,#1
	ldb	rl2,@r13
	cpb	rl2,#61
	jpr	ne,L551
	ldb	@r13,#32
	inc	r13,#1
L552:
	ld	r2,r13
	inc	r13,#1
	testb	@r2
	jpr	ne,L552
	jpr	L554
L551:
	ld	r14,#L555
L556:
	ld	r2,r14
	inc	r14,#1
	ld	r3,r13
	inc	r13,#1
	ldb	rl0,@r2
	ldb	@r3,rl0
	testb	rl0
	jpr	ne,L556
L554:
	ld	_pend,r13
	dec	r13,#1
	ldb	@r13,#10
	ld	_ptrtab,#_slotab+128
	lda	r7,~L1(fp)
	callr	_dodef
	ld	r2,_lastsym
	ldm	r13,512(fp),#2
	add	fp,#~L2
	ret
	~L1 := 0
	~L2 := 516
	}	/* _stsym */

.data

/*~~ppsym:*/

.code

_ppsym::
{
	dec	fp,#~L2
	ld	2(fp),r14
	ld	0(fp),r7
	ldb	_cinit,#35
	ld	r2,_savch
	ldb	@r2,#35
	inc	_savch,#1
	ld	r7,~L1(fp)
	callr	_stsym
	ld	r14,r2
	dec	@r14,#1
	clrb	_cinit
	ld	r2,r14
	ld	r14,2(fp)
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 4
	}	/* _ppsym */

.data

/*~~pperror:*/

.code

_pperror::
{
	dec	fp,#~L2
	ldm	0(fp),r5,#3
	ld	r2,_ifno
	add	r2,r2
	ld	r2,_fnames(r2)
	testb	@r2
	jpr	eq,L561
	ld	r2,_ifno
	add	r2,r2
	ld	r5,_fnames(r2)
	ld	r6,#L562
	ld	r7,#__iob+16
	callr	_fprintf
L561:
	ld	r2,_ifno
	add	r2,r2
	ld	r5,_lineno(r2)
	ld	r6,#L563
	ld	r7,#__iob+16
	callr	_fprintf
	ld	r7,#__iob+16
	ld	r6,~L1+4(fp)
	ld	r5,~L1+2(fp)
	ld	r4,~L1(fp)
	callr	_fprintf
	ld	r7,#__iob+16
	ld	r6,#L564
	callr	_fprintf
	inc	_exfail,#1
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 6
	}	/* _pperror */

.data

/*~~yyerror:*/

.code

_yyerror::
{
	dec	fp,#~L2
	ldm	0(fp),r5,#3
	ld	r7,~L1+4(fp)
	ld	r6,~L1+2(fp)
	ld	r5,~L1(fp)
	callr	_pperror
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 6
	}	/* _yyerror */

.data

/*~~ppwarn:*/

.code

_ppwarn::
{
	dec	fp,#~L2
	ldl	0(fp),rr6
	ld	r2,_exfail
	ld	~L1+4(fp),r2
	ld	_exfail,#-1
	ld	r7,~L1+2(fp)
	ld	r6,~L1(fp)
	callr	_pperror
	ld	r2,~L1+4(fp)
	ld	_exfail,r2
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 6
	}	/* _ppwarn */

.data

/*~~lookup:*/

.code

_lookup::
{
	dec	fp,#~L2
	ldm	6(fp),r10,#5
	ldl	0(fp),rr6
	ld	r14,r7
	clr	~L1+4(fp)
	ldb	rl2,_cinit
	extsb	r2
	ld	r11,r2
	jpr	L569
L20105:
	ld	r2,r11
	add	r2,r12
	add	r11,r2
L569:
	ld	r2,r14
	inc	r14,#1
	ldb	rl2,@r2
	extsb	r2
	ld	r12,r2
	test	r2
	jpr	ne,L20105
	ld	r3,r11
	exts	rr2
	div	rr2,#1000
	ld	r12,r2
	cp	r2,#0
	jpr	ge,L571
	add	r12,#1000
L571:
	ld	r2,r12
	sla	r2,#2
	add	r2,#_stab
	ld	r10,r2
	jpr	L572
L20107:
	ld	r14,~L1+2(fp)
L574:
	ld	r2,r13
	inc	r13,#1
	ldb	rl2,@r2
	cpb	rl2,@r14
	jpr	ne,L575
	ld	r2,r14
	inc	r14,#1
	ldb	rl2,@r2
	testb	rl2
	jpr	ne,L574
	cp	~L1(fp),#254
	jpr	ne,L582
	ld	r2,@r10
	ldb	@r2,#-2
	clr	2(r10)
	jpr	L582
L575:
	dec	r10,#4
	cp	r10,#_stab
	jpr	uge,L572
	test	~L1+4(fp)
	jpr	eq,L579
	ld	r7,#L580
	sub	r6,r6
	callr	_pperror
	ld	r7,_exfail
	callr	_exit
	jpr	L572
L579:
	inc	~L1+4(fp),#1
	ld	r10,#_stab+3996
L572:
	ld	r13,@r10
	test	r13
	jpr	ne,L20107
	cp	~L1(fp),#0
	jpr	le,L582
	ld	r2,~L1+2(fp)
	ld	@r10,r2
L582:
	ld	_lastsym,r10
	ld	r2,r10
	ldm	r10,6(fp),#5
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 16
	}	/* _lookup */

.data

/*~~slookup:*/

.code

_slookup::
{
	dec	fp,#~L2
	ldm	8(fp),r12,#3
	ld	0(fp),r5
	ld	r14,r7
	ld	r13,r6
	ldb	rl2,@r13
	ldb	~L1+3(fp),rl2
	clrb	@r13
	ld	r2,r13
	sub	r2,r14
	cp	r2,#8
	jpr	le,L584
	lda	r2,8(r14)
	ld	r12,r2
	jpr	L585
L584:
	ld	r12,r13
L585:
	ldb	rl2,@r12
	ldb	~L1+5(fp),rl2
	clrb	@r12
	test	~L1(fp)
	jpr	eq,L587
	ld	r7,r14
	callr	_copy
	ld	r14,r2
L587:
	ld	r7,r14
	ld	r6,~L1(fp)
	callr	_lookup
	ld	~L1+6(fp),r2
	ldb	rl2,~L1+5(fp)
	ldb	@r12,rl2
	ldb	rl2,~L1+3(fp)
	ldb	@r13,rl2
	ld	r2,~L1+6(fp)
	test	2(r2)
	jpr	eq,L588
	test	_flslvl
	jpr	ne,L588
	ld	r7,r13
	ld	r6,r2
	callr	_subst
	ld	_newp,r2
	jpr	L589
L588:
	clr	_newp
L589:
	ld	r2,~L1+6(fp)
	ldm	r12,8(fp),#3
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 14
	}	/* _slookup */

.data

L591:
.byte	%25
.byte	%73
.byte	%3a
.byte	%20
.byte	%61
.byte	%72
.byte	%67
.byte	%75
.byte	%6d
.byte	%65
.byte	%6e
.byte	%74
.byte	%20
.byte	%6d
.byte	%69
.byte	%73
.byte	%6d
.byte	%61
.byte	%74
.byte	%63
.byte	%68
.byte	%0
/*~~subst:*/

.code

_subst::
{
	sub	fp,#~L2
	ldm	578(fp),r11,#4
	ld	0(fp),r6
	ld	r14,r7
	ld	r2,~L1(fp)
	ld	r12,2(r2)
	test	r12
	jpr	eq,L20122
	ld	r2,r7
	sub	r2,_macforw
	cp	r2,_macdam
	jpr	gt,L594
	inc	_maclvl,#1
	cp	_maclvl,#1000
	jpr	le,L597
	test	_rflag
	jpr	ne,L597
	ld	r6,~L1(fp)
	ld	r6,@r6
	ld	r7,#L596
	callr	_pperror
	jpr	L20122
L594:
	clr	_maclvl
L597:
	ld	_macforw,r14
	clr	_macdam
	ld	r2,~L1(fp)
	ld	r3,@r2
	ld	_macnam,r3
	callr	_dump
	ld	r2,~L1(fp)
	cp	r2,_ulnloc
	jpr	ne,L598
	lda	r12,~L1+66(fp)
	clrb	@r12
	inc	r12,#1
	ld	r2,_ifno
	add	r2,r2
	ld	r5,_lineno(r2)
	ld	r6,#L600
	ld	r7,r12
	callr	_sprintf
L601:
	ld	r2,r12
	inc	r12,#1
	testb	@r2
	jpr	ne,L601
	jpr	L603
L598:
	ld	r2,~L1(fp)
	cp	r2,_uflloc
	jpr	ne,L603
	lda	r12,~L1+66(fp)
	clrb	@r12
	inc	r12,#1
	ld	r2,_ifno
	add	r2,r2
	ld	r5,_fnames(r2)
	ld	r6,#L605
	ld	r7,r12
	callr	_sprintf
L606:
	ld	r2,r12
	inc	r12,#1
	testb	@r2
	jpr	ne,L606
L603:
	dec	r12,#1
	ldb	rl2,@r12
	extsb	r2
	and	r2,#255
	ld	~L1+2(fp),r2
	test	r2
	jpr	eq,L636
	lda	r13,~L1+66(fp)
	lda	r2,~L1+4(fp)
	ld	r11,r2
	cp	~L1+2(fp),#255
	jpr	ne,L609
	ld	~L1+2(fp),#1
L609:
	ld	_ptrtab,#_slotab+128
	inc	_flslvl,#1
	ld	_plvl,#-1
L612:
	ld	r7,r14
	callr	_skipbl
	ld	r14,r2
	ld	r2,_inp
	cpb	@r2,#10
	jpr	eq,L612
	cpb	@r2,#40
	jpr	ne,L613
	ld	r2,_ifno
	add	r2,r2
	ld	r3,_lineno(r2)
	ld	_maclin,r3
	ld	r2,_ifno
	add	r2,r2
	ld	r3,_fnames(r2)
	ld	_macfil,r3
	ld	_plvl,#1
L20113:
	clrb	@r13
	inc	r13,#1
L619:
	ld	_inp,r14
	ld	_outp,r14
	ld	r7,r14
	callr	_cotoken
	ld	r14,r2
	ld	r2,_inp
	cpb	@r2,#40
	jpr	ne,L620
	inc	_plvl,#1
L620:
	ld	r2,_inp
	cpb	@r2,#41
	jpr	eq,L20110
L621:
	cp	_plvl,#1
	jpr	ne,L623
	ld	r2,_inp
	cpb	@r2,#44
	jpr	eq,L20111
	jpr	L623
L20110:
	dec	_plvl,#1
	test	_plvl
	jpr	ne,L621
L20111:
	dec	~L1+2(fp),#1
	lda	r2,~L1+66(fp)
	cp	r11,r2
	jpr	ult,L627
	ld	r6,~L1(fp)
	ld	r6,@r6
	ld	r7,#L591
	callr	_ppwarn
	jpr	L616
L20124:
	ld	r2,_inp
	ldb	rl3,@r2
	ldb	@r13,rl3
	inc	_inp,#1
	inc	r13,#1
L623:
	cp	r14,_inp
	jpr	ugt,L20124
	lda	r2,~L1+578(fp)
	cp	r13,r2
	jpr	ule,L619
	ld	r6,~L1(fp)
	ld	r6,@r6
	ld	r7,#L626
	callr	_pperror
	jpr	L619
L627:
	ld	@r11,r13
	inc	r11,#2
L616:
	test	_plvl
	jpr	ne,L20113
L613:
	test	~L1+2(fp)
	jpr	eq,L630
	ld	r6,~L1(fp)
	ld	r6,@r6
	ld	r7,#L591
	callr	_ppwarn
	jpr	L630
L20115:
	ld	@r11,#L632+1
	inc	r11,#2
L630:
	dec	~L1+2(fp),#1
	cp	~L1+2(fp),#0
	jpr	ge,L20115
	dec	_flslvl,#1
	ld	_ptrtab,#_fastab+128
	jpr	L636
L20117:
	cp	r14,_pbeg
	jpr	ugt,L638
	ld	_inp,r14
	ld	_outp,r14
	ld	r7,r14
	callr	_unfill
	ld	r14,r2
L638:
	dec	r14,#1
	ldb	rl2,@r12
	ldb	@r14,rl2
	jpr	L636
L20121:
	dec	r12,#1
	ldb	rl2,@r12
	extsb	r2
	dec	r2,#1
	add	r2,r2
	add	r2,#~L1+4
	add	r2,fp
	ld	r13,@r2
	jpr	L640
L20119:
	cp	r14,_pbeg
	jpr	ugt,L642
	ld	_inp,r14
	ld	_outp,r14
	ld	r7,r14
	callr	_unfill
	ld	r14,r2
L642:
	dec	r14,#1
	ldb	rl2,@r13
	ldb	@r14,rl2
L640:
	dec	r13,#1
	testb	@r13
	jpr	ne,L20119
L636:
	dec	r12,#1
	ldb	rl2,@r12
	extsb	r2
	ldb	rl2,_fastab+128(r2)
	extsb	r2
	bit	r2,#5
	jpr	eq,L20117
	ldb	rl2,@r12
	cpb	rl2,_warnc
	jpr	eq,L20121
	ld	_inp,r14
	ld	_outp,r14
L20122:
	ld	r2,r14
	ldm	r11,578(fp),#4
	add	fp,#~L2
	ret
	~L1 := 0
	~L2 := 586
	}	/* _subst */

.data

/*~~trmdir:*/

.code

_trmdir::
{
	dec	fp,#~L2
	ld	r1,r7
	ld	r3,r7
L645:
	ld	r2,r3
	inc	r3,#1
	testb	@r2
	jpr	ne,L645
	dec	r3,#1
L647:
	cp	r3,r1
	jpr	ule,L648
	dec	r3,#1
	ldb	rl2,@r3
	cpb	rl2,#47
	jpr	ne,L647
L648:
	cp	r3,r1
	jpr	ne,L649
	ldb	@r3,#46
	inc	r3,#1
L649:
	clrb	@r3
	ld	r2,r1
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 4
	}	/* _trmdir */

.data

/*~~copy:*/

.code

_copy::
{
	dec	fp,#~L2
	ld	r1,r7
	ld	r4,_savch
L651:
	ld	r2,r1
	inc	r1,#1
	ld	r3,_savch
	inc	_savch,#1
	ldb	rl0,@r2
	ldb	@r3,rl0
	testb	rl0
	jpr	ne,L651
	ld	r2,r4
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 4
	}	/* _copy */

.data

/*~~strdex:*/

.code

_strdex::
{
	dec	fp,#~L2
	ldl	0(fp),rr6
L654:
	ld	r2,~L1+2(fp)
	testb	@r2
	jpr	eq,L655
	inc	~L1+2(fp),#1
	ldb	rl2,@r2
	cpb	rl2,~L1+1(fp)
	jpr	ne,L654
	dec	~L1+2(fp),#1
	ld	r2,~L1+2(fp)
	jpr	L10077
L655:
	sub	r2,r2
L10077:
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 4
	}	/* _strdex */

.data

/*~~yywrap:*/

.code

_yywrap::
{
	ldk	r2,#1
	ret
	~L1 := 0
	~L2 := 0
	}	/* _yywrap */

.data

.even
.even
/*~~main:*/

.code

_main::
{
	.data
	.even
L710:
	.word	0
	.word	66
	.word	67
	.word	68
	.word	69
	.word	73
	.word	80
	.word	82
	.word	85
	.even
L711:
	.word	L683
	.word	L694
	.word	L695
	.word	L696
	.word	L683
	.word	L703
	.word	L691
	.word	L693
	.word	L700
	.code
	dec	fp,#~L2
	ldm	8(fp),r12,#3
	ldl	0(fp),rr6
	ld	r12,#L661
	ldk	r14,#0
	jpr	L662
L20126:
	ldb	rl2,_fastab+128(r13)
	orb	rl2,#7
	ldb	_fastab+128(r13),rl2
	ldb	_toktyp+128(r13),#2
L662:
	ld	r2,r12
	inc	r12,#1
	ldb	rl2,@r2
	extsb	r2
	ld	r13,r2
	test	r2
	jpr	ne,L20126
	ld	r12,#L664
	jpr	L665
L20128:
	ldb	rl2,_fastab+128(r13)
	orb	rl2,#6
	ldb	_fastab+128(r13),rl2
	ldb	_toktyp+128(r13),#3
L665:
	ld	r2,r12
	inc	r12,#1
	ldb	rl2,@r2
	extsb	r2
	ld	r13,r2
	test	r2
	jpr	ne,L20128
	ld	r12,#L667
	jpr	L668
L20130:
	setb	_fastab+128(r13),#1
L668:
	ld	r2,r12
	inc	r12,#1
	ldb	rl2,@r2
	extsb	r2
	ld	r13,r2
	test	r2
	jpr	ne,L20130
	ld	r12,#L670
	jpr	L671
L20132:
	setb	_fastab+128(r13),#4
L671:
	ld	r2,r12
	inc	r12,#1
	ldb	rl2,@r2
	extsb	r2
	ld	r13,r2
	test	r2
	jpr	ne,L20132
	ld	r12,#L673
	jpr	L674
L20134:
	setb	_fastab+128(r13),#3
L674:
	ld	r2,r12
	inc	r12,#1
	ldb	rl2,@r2
	extsb	r2
	ld	r13,r2
	test	r2
	jpr	ne,L20134
	ldb	rl2,_warnc
	extsb	r2
	setb	_fastab+128(r2),#5
	ldb	rl2,_fastab+128
	orb	rl2,#58
	ldb	_fastab+128,rl2
	ld	r14,#256
	jpr	L678
L20136:
	ldb	rl2,_fastab(r14)
	extsb	r2
	or	r2,#2
	ldb	_slotab(r14),rl2
L678:
	dec	r14,#1
	cp	r14,#0
	jpr	ge,L20136
	ld	r12,#L679
	jpr	L680
L20138:
	ldb	_toktyp+128(r13),#1
L680:
	ld	r2,r12
	inc	r12,#1
	ldb	rl2,@r2
	extsb	r2
	ld	r13,r2
	test	r2
	jpr	ne,L20138
	clr	_ifno
	sub	r2,r2
	add	r2,r2
	ld	_fnames(r2),#L682
	ldk	r14,#1
L685:
	cp	r14,~L1+2(fp)
	jpr	ge,L684
	ld	r2,r14
	add	r2,r14
	ld	r3,~L1(fp)
	add	r3,r2
	ld	r2,@r3
	ldb	rl2,@r2
	extsb	r2
	cp	r2,#45
	jpr	ne,L712
	ld	r2,r14
	add	r2,r14
	ld	r3,~L1(fp)
	add	r3,r2
	ld	r2,@r3
	ldb	rl2,1(r2)
	extsb	r2
	ld	r3,#L710
	ld	r4,#9
	cpir	r2,@r3,r4,eq
	jpr	ne,L708
	ld	r2,16(r3)
	jp	@r2
L691:
	inc	_pflag,#1
	jpr	L683
L20140:
	ld	r2,r14
	add	r2,r14
	ld	r6,~L1(fp)
	add	r6,r2
	ld	r6,@r6
	ld	r7,#L698
L20141:
	callr	_pperror
L683:
	inc	r14,#1
	jpr	L685
L693:
	inc	_rflag,#1
	jpr	L683
L694:
	inc	_bflag,#1
	jpr	L683
L695:
	inc	_passcom,#1
	jpr	L683
L696:
	cp	_predef,#_prespc+40
	jpr	ugt,L20140
	ld	r2,r14
	add	r2,r14
	ld	r3,~L1(fp)
	add	r3,r2
	ld	r2,@r3
	testb	2(r2)
	jpr	eq,L683
	ld	r2,r14
	add	r2,r14
	ld	r3,~L1(fp)
	add	r3,r2
	ld	r2,@r3
	inc	r2,#2
	ld	r3,_predef
	ld	@r3,r2
	inc	_predef,#2
	jpr	L683
L700:
	cp	_prund,#_punspc+40
	jpr	ule,L701
	ld	r2,r14
	add	r2,r14
	ld	r6,~L1(fp)
	add	r6,r2
	ld	r6,@r6
	ld	r7,#L702
	jpr	L20141
L701:
	ld	r2,r14
	add	r2,r14
	ld	r3,~L1(fp)
	add	r3,r2
	ld	r2,@r3
	inc	r2,#2
	ld	r3,_prund
	ld	@r3,r2
	inc	_prund,#2
	jpr	L683
L703:
	cp	_nd,#8
	jpr	le,L704
	ld	r2,r14
	add	r2,r14
	ld	r6,~L1(fp)
	add	r6,r2
	ld	r6,@r6
	ld	r7,#L705
	jpr	L20141
L704:
	ld	r2,r14
	add	r2,r14
	ld	r3,~L1(fp)
	add	r3,r2
	ld	r2,@r3
	inc	r2,#2
	ld	r3,_nd
	add	r3,r3
	ld	_dirs(r3),r2
	inc	_nd,#1
	jpr	L683
L708:
	ld	r2,r14
	add	r2,r14
	ld	r6,~L1(fp)
	add	r6,r2
	ld	r6,@r6
	ld	r7,#L709
	jpr	L20141
L712:
	test	_fin
	jpr	ne,L713
	ld	r2,r14
	add	r2,r14
	ld	r7,~L1(fp)
	add	r7,r2
	ld	r7,@r7
	sub	r6,r6
	callr	_open
	ld	_fin,r2
	cp	r2,#0
	jpr	ge,L714
	ld	r2,r14
	add	r2,r14
	ld	r6,~L1(fp)
	add	r6,r2
	ld	r6,@r6
	ld	r7,#L715
	callr	_pperror
	ldk	r7,#8
	callr	_exit
L714:
	ld	r2,r14
	add	r2,r14
	ld	r7,~L1(fp)
	add	r7,r2
	ld	r7,@r7
	callr	_copy
	ld	r3,_ifno
	add	r3,r3
	ld	_fnames(r3),r2
	ld	r2,r14
	add	r2,r14
	ld	r7,~L1(fp)
	add	r7,r2
	ld	r7,@r7
	callr	_trmdir
	ld	r3,_ifno
	add	r3,r3
	ld	_dirnams(r3),r2
	ld	_dirs,r2
	jpr	L683
L713:
	cp	_fout,#__iob+8
	jpr	ne,L717
	ld	r2,r14
	add	r2,r14
	ld	r7,~L1(fp)
	add	r7,r2
	ld	r7,@r7
	ld	r6,#L718
	callr	_fopen
	ld	_fout,r2
	test	r2
	jpr	ne,L719
	ld	r2,r14
	add	r2,r14
	ld	r6,~L1(fp)
	add	r6,r2
	ld	r6,@r6
	ld	r7,#L720
	callr	_pperror
	ldk	r7,#8
	callr	_exit
	jpr	L683
L719:
	ld	r7,#__iob+8
	callr	_fclose
	ld	r7,_fout
	ld	r6,#__sobuf
	callr	_setbuf
	jpr	L683
L717:
	ld	r2,r14
	add	r2,r14
	ld	r6,~L1(fp)
	add	r6,r2
	ld	r6,@r6
	ld	r7,#L725
	jpr	L20141
L684:
	ld	r2,_ifno
	add	r2,r2
	ld	r3,_fin
	ld	_fins(r2),r3
	clr	_exfail
	ld	r2,_nd
	add	r2,r2
	ld	_dirs(r2),#L726
	inc	_nd,#1
	ld	r2,_nd
	add	r2,r2
	clr	_dirs(r2)
	inc	_nd,#1
	ld	r7,#L727
	callr	_ppsym
	ld	_defloc,r2
	ld	r7,#L728
	callr	_ppsym
	ld	_udfloc,r2
	ld	r7,#L729
	callr	_ppsym
	ld	_incloc,r2
	ld	r7,#L730
	callr	_ppsym
	ld	_elsloc,r2
	ld	r7,#L731
	callr	_ppsym
	ld	_eifloc,r2
	ld	r7,#L732
	callr	_ppsym
	ld	_ifdloc,r2
	ld	r7,#L733
	callr	_ppsym
	ld	_ifnloc,r2
	ld	r7,#L734
	callr	_ppsym
	ld	_ifloc,r2
	ld	r7,#L735
	callr	_ppsym
	ld	_lneloc,r2
	ld	r14,#267
	jpr	L738
L20143:
	clrb	_macbit(r14)
L738:
	dec	r14,#1
	cp	r14,#0
	jpr	ge,L20143
	ld	r7,#L739
	callr	_stsym
	ld	_ysysloc,r2
	ld	r7,#L740
	callr	_stsym
	ld	_varloc,r2
	ld	r7,#L741
	callr	_stsym
	ld	_ulnloc,r2
	ld	r7,#L742
	callr	_stsym
	ld	_uflloc,r2
	ld	r2,_ifno
	add	r2,r2
	ld	r3,_fnames(r2)
	ld	~L1+4(fp),r3
	ld	r2,_ifno
	add	r2,r2
	ld	_fnames(r2),#L743
	ld	r2,_ifno
	add	r2,r2
	ld	_lineno(r2),#1
	ld	~L1+6(fp),#_prespc
	jpr	L744
L20145:
	ld	r7,~L1+6(fp)
	inc	~L1+6(fp),#2
	ld	r7,@r7
	callr	_stsym
L744:
	ld	r2,~L1+6(fp)
	cp	r2,_predef
	jpr	ult,L20145
	ld	~L1+6(fp),#_punspc
	jpr	L746
L20147:
	ld	r7,~L1+6(fp)
	ld	r7,@r7
	ld	r6,#61
	callr	_strdex
	ld	r12,r2
	test	r2
	jpr	eq,L748
	clrb	@r12
	inc	r12,#1
L748:
	ld	r7,~L1+6(fp)
	inc	~L1+6(fp),#2
	ld	r7,@r7
	ld	r6,#254
	callr	_lookup
L746:
	ld	r2,~L1+6(fp)
	cp	r2,_prund
	jpr	ult,L20147
	ld	r2,_ifno
	add	r2,r2
	ld	r3,~L1+4(fp)
	ld	_fnames(r2),r3
	ld	_pbeg,#_buffer+8
	ld	r2,_pbeg
	add	r2,#512
	ld	_pbuf,r2
	add	r2,#512
	ld	_pend,r2
	clr	_trulvl
	clr	_flslvl
	ld	_lineno,#1
	callr	_sayline
	ld	r2,_pend
	ld	_inp,r2
	ld	_outp,r2
	ld	r7,_pend
	callr	_control
	ld	r2,_exfail
	ldm	r12,8(fp),#3
	inc	fp,#~L2
	ret
	~L1 := 0
	~L2 := 14
	}	/* _main */

.data

.even
L97:
.byte	%23,%20,%25,%64,%20,%22,%25,%73
.byte	%22,%a,%0
L99:
.byte	%9,%4c,%49,%4e,%45,%20,%25,%64
.byte	%20,%22,%25,%73,%22,%a,%0
L111:
.byte	%74,%6f,%6b,%65,%6e,%20,%74,%6f
.byte	%6f,%20,%6c,%6f,%6e,%67,%0
L128:
.byte	%25,%73,%3a,%20,%75,%6e,%74,%65
.byte	%72,%6d,%69,%6e,%61,%74,%65,%64
.byte	%20,%6d,%61,%63,%72,%6f,%20,%63
.byte	%61,%6c,%6c,%0
L355:
.byte	%25,%73,%3a,%20,%74,%6f,%6f,%20
.byte	%6d,%75,%63,%68,%20,%70,%75,%73
.byte	%68,%62,%61,%63,%6b,%0
L361:
.byte	%6e,%6f,%20,%73,%70,%61,%63,%65
.byte	%0
L373:
.byte	%74,%6f,%6b,%65,%6e,%20,%74,%6f
.byte	%6f,%20,%6c,%6f,%6e,%67,%0
L390:
.byte	%62,%61,%64,%20,%69,%6e,%63,%6c
.byte	%75,%64,%65,%20,%73,%79,%6e,%74
.byte	%61,%78,%0
L396:
.byte	%55,%6e,%72,%65,%61,%73,%6f,%6e
.byte	%61,%62,%6c,%65,%20,%69,%6e,%63
.byte	%6c,%75,%64,%65,%20,%6e,%65,%73
.byte	%74,%69,%6e,%67,%0
L398:
.byte	%6e,%6f,%20,%73,%70,%61,%63,%65
.byte	%0
L406:
.byte	%2f,%0
L410:
.byte	%43,%61,%6e,%27,%74,%20,%66,%69
.byte	%6e,%64,%20,%69,%6e,%63,%6c,%75
.byte	%64,%65,%20,%66,%69,%6c,%65,%20
.byte	%25,%73,%0
L422:
.byte	%74,%6f,%6f,%20,%6d,%75,%63,%68
.byte	%20,%64,%65,%66,%69,%6e,%69,%6e
.byte	%67,%0
L425:
.byte	%69,%6c,%6c,%65,%67,%61,%6c,%20
.byte	%6d,%61,%63,%72,%6f,%20,%6e,%61
.byte	%6d,%65,%0
L438:
.byte	%25,%73,%3a,%20,%6d,%69,%73,%73
.byte	%69,%6e,%67,%20,%29,%0
L442:
.byte	%62,%61,%64,%20,%66,%6f,%72,%6d
.byte	%61,%6c,%3a,%20,%25,%73,%0
L445:
.byte	%74,%6f,%6f,%20,%6d,%61,%6e,%79
.byte	%20,%66,%6f,%72,%6d,%61,%6c,%73
.byte	%3a,%20,%25,%73,%0
L485:
.byte	%25,%73,%20,%72,%65,%64,%65,%66
.byte	%69,%6e,%65,%64,%0
L514:
.byte	%49,%66,%2d,%6c,%65,%73,%73,%20
.byte	%65,%6e,%64,%69,%66,%0
L523:
.byte	%49,%66,%2d,%6c,%65,%73,%73,%20
.byte	%65,%6c,%73,%65,%0
L536:
.byte	%2f,%2a,%20,%6c,%69,%6e,%65,%0
L539:
.byte	%20,%2a,%2f,%0
L543:
.byte	%75,%6e,%64,%65,%66,%69,%6e,%65
.byte	%64,%20,%63,%6f,%6e,%74,%72,%6f
.byte	%6c,%0
L555:
.byte	%20,%31,%0
L562:
.byte	%25,%73,%3a,%20,%0
L563:
.byte	%25,%64,%3a,%20,%0
L564:
.byte	%a,%0
L580:
.byte	%74,%6f,%6f,%20,%6d,%61,%6e,%79
.byte	%20,%64,%65,%66,%69,%6e,%65,%73
.byte	%0
L596:
.byte	%25,%73,%3a,%20,%6d,%61,%63,%72
.byte	%6f,%20,%72,%65,%63,%75,%72,%73
.byte	%69,%6f,%6e,%0
L600:
.byte	%25,%64,%0
L605:
.byte	%22,%25,%73,%22,%0
L626:
.byte	%25,%73,%3a,%20,%61,%63,%74,%75
.byte	%61,%6c,%73,%20,%74,%6f,%6f,%20
.byte	%6c,%6f,%6e,%67,%0
L632:
.byte	%0
L661:
.byte	%5f,%41,%42,%43,%44,%45,%46,%47
.byte	%48,%49,%4a,%4b,%4c,%4d,%4e,%4f
.byte	%50,%51,%52,%53,%54,%55,%56,%57
.byte	%58,%59,%5a,%61,%62,%63,%64,%65
.byte	%66,%67,%68,%69,%6a,%6b,%6c,%6d
.byte	%6e,%6f,%70,%71,%72,%73,%74,%75
.byte	%76,%77,%78,%79,%7a,%30,%31,%32
.byte	%33,%34,%35,%36,%37,%38,%39,%0
L664:
.byte	%30,%31,%32,%33,%34,%35,%36,%37
.byte	%38,%39,%2e,%0
L667:
.byte	%a,%22,%27,%2f,%5c,%0
L670:
.byte	%a,%22,%27,%5c,%0
L673:
.byte	%2a,%a,%0
L679:
.byte	%20,%9,%b,%c,%d,%0
L682:
.byte	%0
L698:
.byte	%74,%6f,%6f,%20,%6d,%61,%6e,%79
.byte	%20,%2d,%44,%20,%6f,%70,%74,%69
.byte	%6f,%6e,%73,%2c,%20,%69,%67,%6e
.byte	%6f,%72,%69,%6e,%67,%20,%25,%73
.byte	%0
L702:
.byte	%74,%6f,%6f,%20,%6d,%61,%6e,%79
.byte	%20,%2d,%55,%20,%6f,%70,%74,%69
.byte	%6f,%6e,%73,%2c,%20,%69,%67,%6e
.byte	%6f,%72,%69,%6e,%67,%20,%25,%73
.byte	%0
L705:
.byte	%65,%78,%63,%65,%73,%73,%69,%76
.byte	%65,%20,%2d,%49,%20,%66,%69,%6c
.byte	%65,%20,%28,%25,%73,%29,%20,%69
.byte	%67,%6e,%6f,%72,%65,%64,%0
L709:
.byte	%75,%6e,%6b,%6e,%6f,%77,%6e,%20
.byte	%66,%6c,%61,%67,%20,%25,%73,%0
L715:
.byte	%4e,%6f,%20,%73,%6f,%75,%72,%63
.byte	%65,%20,%66,%69,%6c,%65,%20,%25
.byte	%73,%0
L718:
.byte	%77,%0
L720:
.byte	%43,%61,%6e,%27,%74,%20,%63,%72
.byte	%65,%61,%74,%65,%20,%25,%73,%0
L725:
.byte	%65,%78,%74,%72,%61,%6e,%65,%6f
.byte	%75,%73,%20,%6e,%61,%6d,%65,%20
.byte	%25,%73,%0
L726:
.byte	%2f,%75,%73,%72,%2f,%69,%6e,%63
.byte	%6c,%75,%64,%65,%0
L727:
.byte	%64,%65,%66,%69,%6e,%65,%0
L728:
.byte	%75,%6e,%64,%65,%66,%0
L729:
.byte	%69,%6e,%63,%6c,%75,%64,%65,%0
L730:
.byte	%65,%6c,%73,%65,%0
L731:
.byte	%65,%6e,%64,%69,%66,%0
L732:
.byte	%69,%66,%64,%65,%66,%0
L733:
.byte	%69,%66,%6e,%64,%65,%66,%0
L734:
.byte	%69,%66,%0
L735:
.byte	%6c,%69,%6e,%65,%0
L739:
.byte	%75,%6e,%69,%78,%0
L740:
.byte	%7a,%38,%30,%30,%30,%0
L741:
.byte	%5f,%5f,%4c,%49,%4e,%45,%5f,%5f
.byte	%0
L742:
.byte	%5f,%5f,%46,%49,%4c,%45,%5f,%5f
.byte	%0
L743:
.byte	%63,%6f,%6d,%6d,%61,%6e,%64,%20
.byte	%6c,%69,%6e,%65,%0
.even

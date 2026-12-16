/*
 * oldcc.h - the switches of the old code generators (host/OLDCC.md). A version Makefile names only its version
 * (OLD_V0, OLD_V0P): the native cc takes about 160 characters of -D options (more overwrite the name of its
 * temporary file: "Can't create /tmp/cc.../lib/cpp"). Without a version nothing is set: the shipped codgen.
 */
#if defined(OLD_V1J) || defined(OLD_V1L)
/* v1j, the compiler of the acct programs of 01/04/83, and v1l, that of lex and regcmp (01/14/83) and of the users of the
   former v1q (host/OLDCC.md, v1j, v1l; here, as the command line of the shipped cc is too short for them). Each switch
   has witnesses in its version (host/OLDCC_SWITCHES_ccv1j.md, _ccv1l.md) */
#define OLD_D65		/* x - x is not folded to 0 (optim): no such rule yet */
#define OLD_D2X		/* a long result of a binary operator (not a shift) into the pair of its left operand first */
#define OLD_D14Q	/* the value of a ?: through a temporary of the parameter area */
#define OLD_D3		/* the registers at the join label of && and || keep their contents */
#define OLD_D14L	/* the value of && and || through a temporary */
#define OLD_D62		/* a float compare with memory without rounding (v1l: units convr, init) */
#define OLD_D69		/* a float argument and a float right side first (v1l: units main) */
#ifdef OLD_V1J
#define OLD_D1R		/* no temporary for the value of a return */
#define OLD_D63		/* a float widened to double stays a conversion */
#define OLD_D70		/* the register of the name a statement assigns to is free at its start */
#define OLD_D72		/* no save of rr4 for its own left operand */
#define OLD_D73		/* the temporaries lie behind the stack part of the arguments */
#define OLD_D74		/* the copy of a temporary keeps it */
#define OLD_D75		/* a store to a member of a global does not forget a float register that holds another member */
#endif
#ifdef OLD_V1L
#define OLD_D67		/* an idle parameter word goes back before a word is taken */
#define OLD_D3O		/* behind a || the idle registers go back (lex mn2) */
#define OLD_D67S	/* the switch value stays taken in the dispatch (lex space) */
#define OLD_D76		/* the increment of a parameter does not forget its register (acctcom __getrnge) */
#define OLD_D77		/* a float operator does the side of the larger float need first (units getflt) */
#endif
#endif

#ifdef OLD_VL
/* vl, the code generator of libc.a and slibc.a (08/83, 09/83): the shipped one with the switches below (codgen and scodgen;
   cparse and popt are the shipped ones, scparse has OLD_D25). Found by measuring on the members of the two libraries (host/OLDCC.md section 2) */
#define OLD_D53		/* no temporary for the value of a return in a function with more than 10000 bits of automatic variables */
#define OLD_D57		/* a register parameter used as memory (its address taken): its entry store is written off(fp), also at offset 0 */
#define OLD_D24		/* a long cast to a pointer is masked through a copy (with OLD_D25 of scparse): realloc of slibc malloc */
#endif

#ifdef OLD_VK
/* vk, the code generator of the kernel objects (scodgen with the shipped scparse and spopt, host/OLDCC.md section 2) */
#define OLD_D3		/* the registers at the join label of && and || keep their contents */
#define OLD_D24		/* a conversion between a pointer and a non-pointer of the same size stays; (long)x & 0x7f00ffff under a pointer conversion drops the AND (optim) */
#endif

#ifdef OLD_VC
/* vc, the working compiler of cas (scodgen; scparse and spopt: the segvc rules of their Makefiles): v0p compiled for segmented
   code, without OLD_D3KC (the block of v0p leaves it out for vc), and with the switches below. Found by measuring on /bin/cas
   (host/OLDCC.md section 2, The old scc of cas); not proven to be the compiler of cas */
#define OLD_V0P
#define OLD_D13		/* a constant address stays on the left of a + (mip/optim.2.5), host/OLDCC.md D13 */
#define OLD_D6J		/* a dense jump table (segmented): the target into the pair of the value */
#define OLD_D24		/* a long cast to a pointer is masked through a copy (with OLD_D25 of scparse): yylex, igetaddr of cas */
#define OLD_D2S		/* a word in r3 widened to long takes the pair rr2 (allo3.c; cas symtype, one witness) */
#define OLD_D2FA	/* an automatic pointer or long is found in the pair an assignment named with its frame place (regforsym; gopt) */
#define OLD_D2XP	/* OLD_D2X not into the pair of a parameter (allo3.c; gopt nodeno) */
#define OLD_DNR		/* the register records of gopt (F R S T: -O3, -O5) are not read, their code is left out (room: the text is near 64 KiB) */
#define OLD_D14T	/* the temporaries of the arguments of a call are free again behind them (local3.c gencall; gopt initopts) */
#define OLD_D2TC	/* rbusy takes a free word register instead of stopping (reclaim of gopt operand: p->in.sname - symtab) */
#endif

#ifdef OLD_V0Z
/* v0z, the compiler of Zilog (1981: uimage, plz, the overlay loader of /bin/as): v0 and */
#define OLD_V0
#define OLD_D2Z		/* a parameter already in the register it is wanted in is still moved there: ld r7,r7 (match) */
#endif

#ifdef OLD_V0A
/* v0a, the compiler of ex (10/82): v0 and OLD_D3AW, OLD_D3AC, OLD_D2NS (host/OLDCC_PARAMREGS.md); the programs of 07/82 and the libraries
   linked into ex follow v0 */
#define OLD_V0
#define OLD_D3AW	/* OLD_D3A only for a parameter that is a whole argument or an address in it (argplace) */
#define OLD_D3AC	/* an int parameter converted to a char is taken from its frame home (its low byte; delay) */
#define OLD_D2NS	/* a word stored to a global is not remembered in its register (rnassign) */
#define OLD_D18A	/* OLD_D18 not for the stores of the parameters at offset 0: @fp (regargs; ex) */
#endif

#ifdef OLD_V0P
/* v0p, the compiler of the passes: v0 and */
#define OLD_V0
#define OLD_D2PO	/* OLD_D2P: an idle odd word whose even half is free is given back for a pair */
#define OLD_D3J		/* at a label named by jumps only the parameters known at all of them; behind a jump those of its one jump */
#ifndef OLD_VC		/* vc takes a parameter wanted in its register as it is (cas copyfile), as v0 */
#define OLD_D3KC	/* a parameter is copied also when wanted in its register (v0: taken as it is); && and || keep only word parameters */
#define OLD_D63		/* a float widened to double stays a conversion (prof, sprof: actime += np->time) */
#define OLD_D78		/* a float register goes back to the free list in the order of its number (prof, sprof) */
#define OLD_D79		/* a float operator with a left side that needs registers does that side first (prof: lowpc + scale*i) */
#endif
#define OLD_D23		/* a zero addend stays: x + 0 (optim) */
#define OLD_D3AW	/* before the arguments of a call forget the register of a parameter, only for a parameter that is a whole argument or an address in it (argplace) */
#define OLD_D2A		/* the value of a long assignment copied into a new pair, which keeps the name (match) */
#define OLD_D2PT	/* OLD_D2P takes the registers of a TEMP (the value of a switch) too */
#define OLD_D2QO	/* OLD_D2Q also when an odd word register is wanted (the low half: an argument) */
#define OLD_D2O		/* a long loaded through an odd address register into the pair below it (allocreg) */
#define OLD_D16A	/* ++ of a frame slot by a constant, value to a temporary: load, increment, store (match) */
#define OLD_D12K	/* a double constant goes into the data at its statement (rddata, d12kout) */
#define OLD_D22		/* a double argument, parameter and result in rq4 (r4..r7); a floating compare without rounding */
#define OLD_D2U		/* the right operand of a long multiplication wants no register (rallo) */
#define OLD_D2W6	/* a pair asked for when rr2 and rr0 are taken: rr6 before rr4 (getreg) */
#endif

#ifdef OLD_V0
/* v0, the programs of 1982 */
#define OLD_D65		/* x - x is not folded to 0 (optim): no such rule yet */
#define OLD_D2X		/* a long result of a binary operator (not a shift) into the pair of its left operand first */
#define OLD_D6S		/* an assignment of a register to itself prints nothing (match) */
#define OLD_D2MO	/* OLD_D2M for an odd left register but r1: the pair below it when its even half is free or idle */
#define OLD_D2R		/* a load through a pointer (UNARY MUL, OREG) into the register of its address first (allocreg) */
#define OLD_D18		/* the frame operand at offset 0 written as 0(fp), never @fp */
#define OLD_D1R		/* no temporary for the value of a return (r2 stays taken while a delayed x++ runs) */
#define OLD_D2W		/* the free registers: r0 early (rweight), the pairs rr2 rr0 rr4 rr6 at the start (rsbuild) */
#define OLD_D10		/* a long shifted by a constant through a register (ld A1,#n; sdal) */
#define OLD_D3P		/* a name in a register is taken from it also when another register is wanted (regforsym) */
#define OLD_D4O		/* the parameters taken in the order of their declaration (the copies of register parameters) */
#define OLD_D2C		/* a name (not a parameter) found in a scratch register is that register; a copy holds no name */
#define OLD_D2F		/* a free word register only when it weighs no more than the first free pair */
#ifndef OLD_VC		/* vc takes it (gopt: ld r2,r3) */
#define OLD_D2LP	/* OLD_D2L not for a word that holds a parameter (chkout wfprintf: r0, not the parameter in r2) */
#endif
#define OLD_D2L		/* an idle scratch word that only holds a name counts as free when it weighs less (getreg) */
#define OLD_D2N		/* a name loaded into a word register (a global, an auto) or a global into a pair is not remembered there */
#define OLD_D6T		/* a cpir switch: the values in front of the targets (record V), the target from the cpir pointer */
#define OLD_D2T		/* the register of a TEMP (the value of a switch) counts as free for OLD_D2L between its uses */
#define OLD_D6R		/* the count register of cpir in neither half of rr0 (gswitch) */
#define OLD_D3K		/* a parameter stays known in its register at a label a jump has named, and behind && and || */
#define OLD_D88		/* a string constant as a condition is true (cbranch) */
#define OLD_D3KR	/* in a function with register parameters the parameter in r4, r5 is forgotten at every label (d3klabel) */
#define OLD_D3SL	/* the label of a static local counts as a label no jump has named: the parameters are forgotten at the start of the body */
#define OLD_D2V		/* OLD_D2R only when no lighter register is free (the address register competes by weight) */
#define OLD_D2M		/* a word multiplied through a pair: the pair of its even register (allocreg) */
#define OLD_D2P		/* OLD_D2L for pairs: an idle pair (rr0, rr2) that holds a name is free when it weighs less */
#define OLD_D2G		/* OLD_D2L: an idle word of the same weight as the free one wins */
#define OLD_D5S		/* an element of a local array: (index + offset) + fp, the frame pointer added last (fixfld); so the address array + variable (mapregs) */
#define OLD_D5T		/* a member of an element of a local array: its offset beside that of the array (mapregs, rallo) */
#define OLD_D2Q		/* a long loaded through a pointer into the pair of its even address register, also when wanted (v0: chkout, libc ctime of 07/82) */
#ifndef OLD_V0P
#define OLD_D2QI	/* OLD_D2Q also when the odd partner is idle (given back; chkout getat) */
#endif
#define OLD_D5A		/* the address of a local array element whose value goes to a given register: no preference (rallo) */
#define OLD_D5G		/* an element of a global array of arrays: (column + row) + address, the address last; behind a pointer: pointer + (row + column) (fixfld) */
#endif

#if defined(OLD_V0) && !defined(OLD_V0P)
/* v0 and v0a, not v0p (codgen notoff keeps its fourth parameter, an unused pointer) */
#define OLD_D5GR	/* OLD_D5G with the outer index first: (row + column) + address (fixfld; cb, join) */
#define OLD_D3K2	/* at a label and behind && and || only the first two parameters stay known (d3klabel, cbranch) */
#define OLD_D3AR	/* an argument that needs a scratch register is evaluated in its place also when the three register pairs are taken (argplace) */
#define OLD_D3J		/* at a label named by jumps only the parameters known at all of them; behind a jump those of its one jump */
#define OLD_D66		/* the base copied from r0 for a structure copy: the even half of the pair a pair request would take (zzzcode ZS, getreg) */
#ifndef OLD_V0A		/* v0 only: no witness in v0a (matrix 2026-12-08) */
#define OLD_D3KQ	/* behind the ?: the first parameter, the second unless the statement names it outside the ?:, and those the ?: names stay known (eqn) */
#define OLD_D2NW	/* a word register keeps no name after an assignment (OLD_D2NS for every store; eqn shift2, bshiftb) */
#define OLD_D2W6	/* v0 too: a pair asked for when rr2 and rr0 are taken, rr6 before rr4 (eqn funny, paren, shift2) */
#define OLD_D2PT	/* v0 too: OLD_D2P takes the registers of the TEMP of a switch value (zmprint main, m4 yyparse) */
#define OLD_D2WS	/* a word that splits a pair: rr6 before rr4, not in a switch dispatch; the free mate of an address register does not count (getreg, d2vfirst) */
#define OLD_D2U		/* v0 too: the right operand of a long multiplication wants no register (troff atoi1: the factor in rr2) */
#define OLD_D84		/* the value of !(r & 2^n) of a register variable: bit, ldk, tcc ne, not negated (troff ptps) */
#endif
#endif

/* d2qfree (allo3.c) serves OLD_D2Q and OLD_D2M */
#ifdef OLD_D2Q
#define OLD_D2QF
#endif
#ifdef OLD_D2M
#ifndef OLD_D2QF
#define OLD_D2QF
#endif
#endif

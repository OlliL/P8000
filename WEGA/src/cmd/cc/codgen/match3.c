/*
 * match3.c - the template matcher
 */
#include "mfile3"

#ifdef OLD_D75
extern long symuseoff;
#endif

#ifdef OLD_D2C
extern void d2cforget();
#endif
#ifdef OLD_D2FA
extern int d2facopy, d2faltype;
#endif
extern int opclass[];
extern struct optab *opptr[];
extern struct optab *rwdefault;
static char sccsid[] = "@[$]match3.c\t2.4  08/24/83 13:18:24 Copr. 1981 87wega3.2.";
int opclass[] = {
	SIMPFLG, SIMPFLG|ASGFLG, COMMFLG, COMMFLG|ASGFLG, MULFLG, MULFLG|ASGFLG, DIVFLG, DIVFLG|ASGFLG,
	UTYPE, TYFLG, LTYPE, TYFLG, 0, ASGOPFLG|ASGFLG, LOGFLG, TYFLG,
	LTYFLG, LTYFLG|ASGFLG, SHFFLG, SHFFLG|ASGFLG, BITFLG, BITFLG|ASGFLG, FLOFLG, FLOFLG|ASGFLG, SPFLG, TYFLG,
};
char *ocnames[] = {
	"OPSIMP",
	"ASG OPSIMP",
	"OPCOMM",
	"ASG OPCOMM",
	"OPMUL",
	"ASG OPMUL",
	"OPDIV",
	"ASG OPDIV",
	"OPUNARY",
	"ASG OPUNARY",
	"OPLEAF",
	"ASG OPLEAF",
	"OPANY",
	"ASG OPANY",
	"OPLOG",
	"ASG OPLOG",
	"OPLONG",
	"ASG OPLONG",
	"OPSHFT",
	"ASG OPSHFT",
	"OPBIT",
	"ASG OPBIT",
	"OPFLOAT",
	"ASG OPFLOAT",
	"OPLTYPE",
	"ASG OPLTYPE",
};


#define SCONV	110

#if defined(OLD_D3K) && !defined(OLD_D3KC)
int d3kplus;	/* match: the left operand of a + or - is tested (tshape) */
#endif

/* does the node p fit the shape? */
int
tshape(p, shape)
	register NODE *p;
	int shape;
{
	register int o = p->in.op;
	register int r;

	if (shape == SANY)
		return 1;
	if (shape & SPECIAL) {
		switch (shape) {
		case SZERO:		/* the constant 0 without a name */
			if (o != ICON || p->in.sname != 0 || p->tn.rval < 0)
				return 0;
			return p->tn.lval == 0;
		default:
			return special(p, shape);
		}
	}
	if ((shape & INTEMP) && shtemp(p))
		return 1;
	if ((shape & SWADD) && (o == NAME || o == OREG) && BYTEOFF(p->tn.lval))
		return 0;			/* a word address must be even */
	switch (o) {
	case NAME:
		return shape & SNAME;
	case ICON:
		return shape & SCON;
	case FLD:
		if (!(shape & SFLD) || !ltypeop(p->in.left))
			return 0;
		o = p->tn.rval;
		fldsz = UPKFSZ(o);
		fldoff = UPKFOFF(o);
		fldshf = SZINT - fldsz - UPKFOFF(o);
		return 1;
	case CCODES:
		return shape & SCC;
	case REG:
		r = isbreg(p->tn.rval) ? SBREG : SAREG;
#ifdef OLD_D3K
		/* v0: the register of a parameter is not a scratch one for the tree (it is copied first) */
#ifdef OLD_D3KC
		if (istreg(p->tn.rval) && !(p->in.sname && p->in.sname->sclass == PARAM))
#else
		/* wanted in its own register: not a scratch one as the left operand of a + or - worked on in place (d3kplus:
		   neqn setsize `atoi(p+1)`: lda r7,1(r7), not inc r7,#1; an address (SAREG too) or the whole argument (MUSTDO) is) */
		if (istreg(p->tn.rval) && !(p->in.sname && p->in.sname->sclass == PARAM && ((p->in.rall & ~MUSTDO) != p->tn.rval ||
		    d3kplus && !((shape & SAREG) || (p->in.rall & MUSTDO)))))
#endif
#else
		if istreg(p->tn.rval)
#endif
			r = r == SBREG ? (SBREG | STBREG) : (SAREG | STAREG);
		return shape & r;
	case OREG:
		return shape & SOREG;
	case UNARY MUL:
		return shumul(p->in.left) & shape;
	}
	return 0;
}

/* does the type fit the type word of a table entry? */
int
ttype(t, tword)
	register int t;
	register int tword;
{
	if ((tword & TANY) || tword == TSAME || tword == TFIT)
		return 1;
	if (t == UNDEF)
		t = TINT;		/* FARG / undefined: an int */
	if (ISPTR(t) && (tword & TPTRTO)) {
		do
			t = UDECREF(t);	/* strip one level of pointer */
		while (ISARY(t));
		return ttype(t, tword & ~TPTRTO);
	}
	if (t != BTYPE(t))		/* a pointer, array or function type */
		return tword & TPOINT;
	if (tword & TPTRTO)
		return 0;
	switch (t) {
	case CHAR:	return tword & TCHAR;
	case SHORT:	return tword & TSHORT;
	case STRTY: case UNIONTY:	return tword & TSTRUCT;
	case INT:	return tword & TINT;
	case UNSIGNED:	return tword & TUNSIGNED;
	case USHORT:	return tword & TUSHORT;
	case UCHAR:	return tword & TUCHAR;
	case ULONG:	return tword & TULONG;
	case LONG:	return tword & TLONG;
	case FLOAT:	return tword & TFLOAT;
	case DOUBLE:	return tword & TDOUBLE;
	}
	return 0;			/* ENUMTY, MOETY, FARG */
}

/*
 * The operator classes of the table: an entry whose op is OPSIMP + k stands for every operator whose dope flags
 * match opclass[k] (OPSIMP, ASG OPSIMP, OPCOMM, ... in pairs). Data at 0x3530 of /lib/codgen.
 */

/* build opptr[] */
void
setrew()
{
	register struct optab *q;
	register int op, mask;

	for (q = table; q->op != FREE; q++)
		if (q->needs == REWRITE) {
			rwdefault = q;
			goto more;
		}
	cerror("bad setrew");
more:
	for (op = 0; op < 129; op++)
		if (dope[op]) {
			for (q = table; q->op != FREE; q++) {
				if (q->op < OPSIMP) {
					if (q->op == op)
						break;
				} else if ((mask = opclass[q->op - OPSIMP]) & SPFLG) {
					if (op == NAME || op == ICON || op == OREG)
						break;
					else if (shltype(op, (NODE *)0))
						break;
				} else if ((dope[op] & (mask | ASGFLG)) == mask)
					break;
			}
			opptr[op] = q;
		}
}

/*
 * Find a table entry for the tree p and the cookie, generate the code and rewrite the tree.
 * Returns MDONE, NOMATCH, or (REWRITE entries) the rewrite request of the entry.
 */
#ifdef OLD_D76
extern int d76keep;
#endif

int
match(p, cookie)
	register NODE *p;
	register int cookie;
{
	register struct optab *q;
	register NODE *r, *l;
	register int spare;
	int x = 0;
	int t;
	int y;
#ifdef OLD_D2C
	int d2creg;
#endif

	rcount();
	switch optype(p->in.op) {
	case BITYPE:
		if (p->in.left->in.op == NAME && optype(p->in.right->in.op) == LTYPE) {
			if asgop(p->in.op)
				goto asg;
			fixname(p->in.left);
		}
		goto rgt;
	elsq:
		q = opptr[p->in.op];
		goto top;
	fxl:
		fixname(p->in.left);
	cont:
		if (cookie != FORREW)
			goto elsq;
		q = rwdefault;
		goto top;
	case LTYPE:
#if defined(OLD_D2C) && defined(OLD_D3K) && !defined(OLD_D3KC)
		/* v0: a parameter already in the register the value is wanted in, under an indirection (ldb rl7,@r7): taken as it is */
		if (p->in.op == REG && (cookie & STAREG) && (rstatus[p->tn.rval] & STAREG) && p->in.type != LONG && p->in.type != ULONG &&
		    p->in.sname && p->in.sname->sclass == PARAM && (p->in.rall & ~MUSTDO) == p->tn.rval) {
			symdrop(p->tn.rval);
			/* the node is the value now, no parameter: an operator works on it in place (troff storeline findr(c>>BYTE):
			   ldb rl7,rh7; extsb r7; setbin asked for a scratch node again and again: "expression causes compiler loop") */
			p->in.sname = 0;
			return MDONE;
		}
#endif
		if (p->in.op != NAME)
			goto cont;
#ifdef OLD_D2FA
		d2faltype = 1;	/* only a name matched alone (an address, a value) is found by its frame place, not an operand */
		fixname(p);
		d2faltype = 0;
#else
		fixname(p);
#endif
#ifdef OLD_D2C
		/* v0: a name (not a parameter) found in a scratch register is that register, which then loses the name */
		if (p->in.op == REG && (cookie & STAREG) && (rstatus[p->tn.rval] & STAREG) && p->in.type != LONG && p->in.type != ULONG &&
#ifdef OLD_D3KC
		    p->in.sname && p->in.sname->sclass != PARAM &&
#else
		    p->in.sname && (p->in.sname->sclass != PARAM ? (p->in.rall & MUSTDO) || d2vfirst(p->tn.rval) : (p->in.rall & ~MUSTDO) == p->tn.rval) &&
#endif
		    (!(p->in.rall & MUSTDO) || (p->in.rall & ~MUSTDO) == p->tn.rval)) {
#ifdef OLD_D2Z
			/* v0z (the compiler of Zilog, 1981: uimage readn, plz addobj, as overlay): a parameter that is already in the
			   register it is wanted in is still moved there (ld r7,r7) */
			if (p->in.sname->sclass == PARAM)
				printf("\tld\t%s,%s\n", rnames[p->tn.rval], rnames[p->tn.rval]);
#endif
			symdrop(p->tn.rval);
			return MDONE;
		}
#endif
		goto cont;
	case UTYPE:
		if (p->in.left->in.op == NAME)
			goto fxl;
		if (p->in.left->in.op == SCONV && p->in.left->in.left->in.op == NAME)
			fixname(p->in.left->in.left);
		goto cont;
	asg:		/* an assignment: the target must stay in memory */
		t = (int)p->in.left;
#ifdef OLD_D75
		symuseoff = ((NODE *)t)->in.op == NAME ? ((NODE *)t)->tn.lval : -1L;
#endif
#ifdef OLD_D76
		/* v1l: the increment of a parameter (k++) does not forget the register it came in (acctcom __getrnge:
		   *i = (*k++&0377); if (*k == -1) tests the old k in r5, a bug of the original); its copies are forgotten */
		d76keep = p->in.op == INCR || p->in.op == DECR;
#endif
		symuse(((NODE *)t)->in.sname);
#ifdef OLD_D76
		d76keep = 0;
#endif
#ifdef OLD_D75
		symuseoff = -1L;
#endif
		oregfix((NODE *)t);
	rgt:
		if (p->in.right->in.op == NAME) {
			if ((p->in.type == LONG || p->in.type == ULONG) && ((dope[p->in.op] & MULFLG) || (dope[p->in.op] & DIVFLG))) {
				register int rv;

				rv = p->in.right->tn.rval;
				/* mult and div use r4..r7: a right operand in r6 (or r4 for div) goes to memory */
				if (rv == R6 || ((dope[p->in.op] & DIVFLG) && rv == R4)) {
					oregfix(p->in.right);
					goto cont;
				}
			}
#ifdef OLD_D3AW
			/* v0p: a parameter added to an address constant is not taken from its register */
			if (p->in.op == PLUS && p->in.left->in.op == ICON && p->in.left->in.sname && p->in.right->in.sname->sclass == PARAM)
				oregfix(p->in.right);
			else
#endif
			if (optype(p->in.left->in.op) == LTYPE || p->in.left->in.op == FLD)
				fixname(p->in.right);
		}
		goto cont;
	}
	goto cont;
aa:
	if (q->op == p->in.op)
		goto cand;
	goto next;
zz:
	if (p->in.op == NAME)
		goto cand;
	if (p->in.op == ICON)
		goto cand;
	if (p->in.op == OREG)
		goto cand;
	if (shltype(p->in.op, p))
		goto cand;
next:
	++q;
top:
	if (q->op == FREE)
		goto nom;
	if (q->op < OPSIMP)
		goto aa;
	{
		register int opmtemp;

		if ((opmtemp = opclass[q->op - OPSIMP]) & SPFLG)
			goto zz;
		if ((dope[p->in.op] & (opmtemp | ASGFLG)) == opmtemp) {
cand:
		if (!(q->visit & cookie))
			goto next;
		l = r = getlr(p, 'L');
#if defined(OLD_D3K) && !defined(OLD_D3KC)
		d3kplus = p->in.op == PLUS || p->in.op == MINUS;
		if (!tshape(r, q->lshape)) {
			d3kplus = 0;
			goto next;
		}
		d3kplus = 0;
#else
		if (!tshape(r, q->lshape))
			goto next;
#endif
		if (!ttype(r->in.type, q->ltype))
			goto next;
#ifdef OLD_D10
		/* the old codgen v0 shifts a long by a constant through a register (ld A1,#n; sdal): no OIZB AL,#n */
		if (q->lshape == (SAREG|STAREG) && q->rshape == SCON && q->op == ASG OPSHFT && (r->in.type == LONG || l->in.type == ULONG) &&
		    (p->in.op == LS || p->in.op == RS || p->in.op == ASG LS || p->in.op == ASG RS)
#ifdef SEG
		    && !(p->in.right->in.op == ICON && p->in.right->tn.lval == 1 && (p->in.op == RS || p->in.op == ASG RS) &&
			 !(p->in.left->in.op == REG && p->in.left->tn.rval >= R8))
			/* vc: a right shift by one of a scratch register stays immediate (cas asmrel); a left shift and the shift
			   of a register variable go through a register (gopt lpow2, ispow2) */
#endif
		    )
			goto next;
#endif
		r = getlr(p, 'R');
		if (!tshape(r, q->rshape))
			goto next;
		if (!ttype(r->in.type, q->rtype))
			goto next;
#ifdef OLD_D16A
		/* v0p: a frame slot incremented by a constant whose value may go to a temporary is loaded, incremented in
		   the register and stored (ld A1,AL; Zi A1,AR; ld AL,A1), not incremented in memory */
		if (p->in.op == ASG PLUS && (cookie & INTEMP) && l->in.op == OREG && l->tn.rval == FP &&
		    r->in.op == ICON && r->in.sname == 0) {
			if (q->rshape == SSCON)
				goto next;
			if (q->needs == 1 && q->rewrite == 0x804 && allo(p, q)) {
				expand(p, cookie, "\tldZB\tA1,AL\n\tZi\tA1,AR\n\tldZB\tAL,A1\n");
				reclaim(p, q->rewrite, cookie);
				return MDONE;
			}
		}
#endif
		if (q->ltype == TSAME || q->rtype == TSAME) {		/* both operands of the same type */
			if (r->in.type != l->in.type)
				goto next;
		} else if (q->ltype == TFIT || q->rtype == TFIT) {	/* of the same size */
			t = bsize(l->in.type);
			if (bsize(r->in.type) != t)
				goto next;
		}
		if ((p->in.type == FLOAT || p->in.type == DOUBLE) && q->ltype == TFIT && q->rtype == TFIT)
			goto next;
		if (q->needs & REWRITE)
			return q->rewrite;
#ifdef OLD_D2FA
		/* vc (gopt): a store to a frame place: no register holds its old value any more (before allo: rnassign names the new one) */
		d2facopy = p->in.op == ASSIGN && (p->in.right->in.op == NAME || p->in.right->in.op == REG ||
		    (p->in.right->in.op == OREG && p->in.right->tn.rval == FP));
		if (asgop(p->in.op) && p->in.left->in.op == OREG && p->in.left->tn.rval == FP &&
		    (p->in.left->in.sname == fpsym1 || p->in.left->in.sname == fpsym2)) {
			register struct rs *o;

			for (o = rsuse; o; o = o->next)
				if (o->sym == p->in.left->in.sname && o->off == p->in.left->tn.lval)
					o->sym = 0;
		}
#endif
		if (!allo(p, q))
			goto next;
#ifdef OLD_D2A
		t = p->in.op;
#endif
#ifdef OLD_D6S
		/* v0p: an assignment of a register to itself (the value of a switch into its register) prints nothing */
		if (p->in.op == ASSIGN && p->in.left->in.op == REG && p->in.right->in.op == REG && p->in.left->tn.rval == p->in.right->tn.rval &&
		    p->in.left->in.type == p->in.right->in.type) {
			reclaim(p, q->rewrite, cookie);
			return MDONE;
		}
#endif
#ifdef OLD_D2C
		/* a store through a scratch register (*p = x, p->m = x at offset 0) makes it forget the name it holds, as the tree takes
		   it over (vc gopt addallist, initallist) */
		d2creg = -1;
		if (p->in.op == ASSIGN && p->in.left->in.op == OREG && p->in.left->tn.rval >= 0 && p->in.left->tn.rval < R8)
			d2creg = p->in.left->tn.rval;
#endif
#ifdef OLD_D22
		/* v0p: a floating compare with memory without the rounding fld of the left operand */
		if (q->op == OPLOG && q->lshape == (SBREG|STBREG) && q->rshape == (SNAME|SCON|SOREG)) {
			expand(p, cookie, "\tfcpZfZ>\tAL,AR\n\tfldctlb\tcmpflg\nZI");
			/* the left register forgets its name, as with the rounding fld of the table (prof, sprof: if (ftime > maxtime)
			   maxtime = ftime; loads ftime again) */
			if (p->in.left->in.op == REG) {
				register struct rs *d22n;

				for (d22n = rsuse; d22n; d22n = d22n->next)
					if (d22n->cls == RCFLOAT && d22n->reg == p->in.left->tn.rval) {
						d22n->sym = 0;
						d22n->off = 0;
					}
			}
		} else
#endif
		expand(p, cookie, q->cstring);
		reclaim(p, q->rewrite, cookie);
#ifdef OLD_D2C
		if (d2creg >= 0)
			d2cforget(d2creg);
#endif
#ifdef OLD_D2A
		/* v0p: the value of an assignment wanted in a register for a test is copied into a new pair, which keeps the
		   name (not for an inner assignment of a chain, not when the value goes to a register wanted for it): a long;
		   segmented (vc) a pointer in rr0, which cannot address (gopt orderbl; not a long: ceval) */
#ifdef SEG
#define D2APAIR(p)	(ISPTR((p)->in.type) && (p)->tn.rval == 0)
#else
#define D2APAIR(p)	(((p)->in.type == LONG || (p)->in.type == ULONG) && (p)->tn.rval < R8)
#endif
		if (t == ASSIGN && !(cookie & 01) && (cookie & INTAREG) && p->in.op == REG && D2APAIR(p) &&
		    !(p->in.rall & MUSTDO)) {	/* (not when the value goes to a register wanted for it: an argument) */
			register int nr;

			nr = getreg(RCPAIR, -1, RJAM, (struct sym *)0);
			if (nr >= 0 && nr != p->tn.rval) {
				rmove(nr, p->tn.rval, p->in.type);
				rfree(nr, p->in.type);
			}
		}
#endif
		return MDONE;
		}
		goto next;
	}
nom:
	return NOMATCH;
}

/* expand the template cp for the tree p */
int rtyflg = 0;

void
expand(p, cookie, cp)
	register NODE *p;
	register int cookie;
	register char *cp;
{
	/* generate code by interpreting table entry */
	register long val;
	register NODE *r;
	register struct rs *n;

	rtyflg = 0;
	for (; *cp; ++cp) {
		switch (*cp) {
		default:
			putchar(*cp);
			continue;	/* this is the usual case... */
		case 'A':		/* address of */
			adrput(getlr(p, *++cp));
			continue;
		case 'B':		/* byte offset in word */
			val = getlr(p, *++cp)->tn.lval;
			val = BYTEOFF(val);
			printf(CONFMT, val);
			continue;
		case 'C':		/* for constant value only */
			/* the result register of a call holds the value of the right operand: note it */
			r = getlr(p, *++cp);
			n = rfind(resc[0].tn.rval, rclass(p->in.type, resc[0].tn.rval));
			if (p->in.op == UNARY CALL)
				n->sym = 0;
			else {
				n->off = r->tn.lval;
				n->sym = fpsym1;
				n->flags |= RSCONST;
			}
			conput(r);
			continue;
		case 'F':		/* this line deleted if FOREFF is active */
			if (cookie & FOREFF)
				while (*++cp != '\n')
					;
			continue;
		case 'H':		/* field shift */
			printf("%d", fldshf);
			continue;
		case 'I':		/* in instruction */
			insput(getlr(p, *++cp));
			continue;
		case 'L':		/* output special label field */
			printf("%d", p->bn.label);
			continue;
		case 'M':		/* field mask */
		case 'N':		/* complement of field mask */
			val = 1;
			val <<= fldsz;
			--val;
			val <<= fldshf;
			prlong(*cp == 'M' ? val : ~val);
			continue;
		case 'O':		/* opcode string */
			hopcode(p);
			cp++;
			continue;
		case 'S':		/* field size */
			printf("%d", fldsz);
			continue;
		case 'T':		/* rewrite register type is suppressed */
			rtyflg = 1;
			continue;
		case 'U':		/* for upper half of address, only */
			upput(getlr(p, *++cp));
			continue;
		case 'V':
			rmode++;
			continue;
		case 'W':
			rlmode++;
			continue;
		case 'X':
			rlmode = 0;
			rmode = 0;
			continue;
		case 'Y':
			r = getlr(p, 'R');
			if (r->in.op == FLD)
				r = r->in.left;
			if (r->in.op == ICON)
				acon(r);
			else
				adrput(getlr(p, 'R'));
			continue;
		case 'Z':		/* special machine dependent operations */
			zzzcode(p, *++cp);
			continue;
		}
	}
	nosuffix = 0;
	rlmode = 0;
	rmode = 0;
}

/* ---- match() ----------------------------------------------------------------------------------------- */

/* the node an operand letter of a template stands for */
NODE *
getlr(p, c)
	register NODE *p;
	char c;
{
	switch (c) {
	case '1': case '2': case '3':
		return &resc[c - '1'];
	case 'L': case 'l':
		return optype(p->in.op) == LTYPE ? p : p->in.left;
	case 'R': case 'r':
		return optype(p->in.op) == BITYPE ? p->in.right : p;
	}
	cerror("bad getlr: %c", c);
}

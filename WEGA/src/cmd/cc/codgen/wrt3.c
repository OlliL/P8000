/*
 * wrt3.c - text of the head of a function, its parameters
 */
#include "mfile3"
#ifdef OLD_D3KR
int d3kregs;		/* the register parameters of the function */
#endif

extern int mcountlab;
extern int structlab;
extern long structsz;
static char sccsid[] = "@[$]wrt3.c\t2.4  08/24/83 14:01:53 Copr. 1981 87wega3.2.";

#ifdef OLD_D3P
#define D3PWORD(t)	((t) == INT || (t) == UNSIGNED || ISPTR(t))
#endif

/* the header of the assembler text */
void
hdrout()
{
#ifdef SEG
	printf("\t.seg\n\t.psec data\n\t.data\n\n");
	printf("\n\tfp\t\t:= r15;\n");
	printf("\tsp\t\t:= rr14;\n");
#else
	printf("\n\tfp\t\t:= r15;\n");
	printf("\tsp\t\t:= r15;\n");
#endif
}

void
endrun()
{
	endline();
}

/* with -l: the line directive for a source file with the extension .c */
void
endline()
{
	register int n;
	register char *cp;

	if (lflag) {
		n = strlen(ftitle);
		if (*(cp = &ftitle[n - 1]) == '"')
			cp--;
		if (*cp-- == 'c' && *cp == '.')
			printf("\t.line\t%d\t%s\t\n", lineno, ftitle);
	}
}

/* a formal parameter of the function: into its register, or noted for the entry code */
void
parminit(p)
	register NODE *p;
{
	register int n, r, cls, t2, sz;
	register struct rs *q;
	struct sym *s;

	if (p->in.op != NAME)
		return;
	mapsym(p);
	sz = argsize(p);
	s = p->in.sname;
	n = s->sbyte5;
	r = s->stype;
	if (r == FLOAT || r == DOUBLE)
#ifdef SEG
		n -= 6;
#else
		n -= 5;
#endif
	else
		n -= 7;
	if (rflag && s->sclass == REGISTER && regvar[n].sym != s)
		s->sclass = 9;
	if (p->tn.lval < 0 && s->sclass != REGISTER && s->sclass != MOS)
		s->sbyte5 = -p->tn.lval;
	r = s->sbyte5;
	if (p->in.type == STRTY || p->in.type == UNIONTY) {
		if (sz == 1)
			t2 = 4;
		else if (sz == 2)
			t2 = 5;
		else
			t2 = p->in.type;
	} else
		t2 = p->in.type;
	cls = rclass(t2, r);
#ifdef OLD_D22
	if (s->sclass == PARAM && p->tn.lval < 0 && (t2 == FLOAT || t2 == DOUBLE) && r < R8) {	/* v0p: a double parameter in rq4 */
		if (nparmtab > 9)
			cerror("rinit: formal paramter array overflow");
		parmtab[nparmtab].reg = s->sbyte5;
		parmtab[nparmtab].sym = s;
		nparmtab++;
		parmtab[nparmtab].sym = 0;
		s->sflags &= ~SFPMEM;
		return;
	}
#endif
	if ((s->sclass == PARAM && p->tn.lval < 0) || s->sclass == REGISTER) {
		for (q = rsuse; q; q = q->next)
			if (q->reg == r) {
				q->busy = 0;
				goto got;
			}
		getreg(cls, r, RJAM, s);
		rfree(r, t2);
	got:
		if (s->sclass == REGISTER) {
			if (s->stype == DOUBLE || (s->stype == FLOAT && p->tn.lval < 0))
				printf("\tfldd\t%s,", rnames[r]);
			else if (s->stype == FLOAT)
				printf("\tflds\t%s,", rnames[r]);
			else {
				if (sz == 1)
					printf("\tld\t");
				else if (sz == 2)
					printf("\tldl\tr");
				printf("%s,", rnames[r]);
			}
			if (p->tn.lval < 0) {
#ifdef OLD_D3KR
				d3kregs++;
#endif
				if (sz == 2)
					putchar('r');
				printf("%s\n", rnames[-p->tn.lval]);
				return;
			}
#ifdef SEG
				printf("_stkseg+~L2+%ld(fp)\n", p->tn.lval);
#else
				printf("~L2+%ld(fp)\n", p->tn.lval);
#endif
			return;
		}
		if (s->stype == STRTY) {
			if (sz == 1)
#ifdef SEG
				printf("\tld\t|_stkseg+~L1+%ld|(fp),%s\n", s->soffset / SZCHAR, rnames[r]);
#else
				printf("\tld\t~L1+%ld(fp),%s\n", s->soffset / SZCHAR, rnames[r]);
#endif
			else if (sz == 2)
#ifdef SEG
				printf("\tldl\t|_stkseg+~L1+%ld|(fp),r%s\n", s->soffset / SZCHAR, rnames[r]);
#else
				printf("\tldl\t~L1+%ld(fp),r%s\n", s->soffset / SZCHAR, rnames[r]);
#endif
			else
				cerror("structure argument too long");
			s->sflags &= ~SFPMEM;
			return;
		}
		if (nparmtab > 9)
			cerror("rinit: formal paramter array overflow");
		parmtab[nparmtab].reg = s->sbyte5;
		parmtab[nparmtab].sym = s;
		nparmtab++;
		parmtab[nparmtab].sym = 0;
		s->sflags &= ~SFPMEM;
		return;
	}
	if (s->sclass == PARAM && p->tn.lval >= 0)
		s->sflags |= SFPMEM;
	else if (s->sclass != PARAM)
		cerror("illegal class in PROC tree");
}

/* the exit of a function that returns a structure: copy it to the place the caller gave */
void
structretcode()
{
	if (structret) {
#ifdef SEG
		printf("\tldl\trr4,#L%d\n", structlab);
		printf("\tld\tr1,#%ld\n", structsz);
		printf("\tldir\t@rr4,@r%s,r1\n", rnames[callreg(0)]);
		printf("\tldl\tr%s,#L%d\n", rnames[callreg(0)], structlab);
#else
		printf("\tld\tr4,#L%d\n", structlab);
		printf("\tld\tr1,#%ld\n", structsz);
		printf("\tldir\t@r4,@%s,r1\n", rnames[callreg(0)]);
		printf("\tld\t%s,#L%d\n", rnames[callreg(0)], structlab);
#endif
	}
}

/* the head of a function: the label and the jumps to the entry code */
void
fbegin(s)
	struct sym *s;
{
	register int spare1;		/* unused: the original reserves these registers */
	register int t;
	register int spare2;
	register char *cp, *np;
	char b[8];

	endline();
	cp = fname;
	*cp++ = '_';
	for (np = ascii + s->nameoff; *cp++ = *np++; )
		;
	if (s->sclass == EXTDEF)
		printf("/*~~%s:*/\n", ascii + s->nameoff);
#ifdef SEG
	printf("\n\t.psec\n\t.code\n\n");
#else
	printf("\n\t.code\n\n");
#endif
	printf("\t%s:", fname);
	if (s->sclass == EXTDEF)
		printf(":");
	printf("\n\t{\n\n");
	t = s->stype;
	t = DECREF(t);
	structret = t == STRTY || t == UNIONTY;
	if (structret) {
		structlab = s->sx6;
		structsz = s->ssize / SZINT;
	}
	retlab = getlab();
	if (pflag) {
		mcountlab = s->soffset;
#ifdef SEG
		printf("\tpushl\t@sp,rr2\n\tldl\trr2,#L%d\n", mcountlab);
		printf("\tpushl\t@sp,rr2\n");
		printf("\tcall\tmcount\n\tinc\tfp,#4\n");
		printf("\tpopl\trr2,@sp\n");
#else
		printf("\tpush\t@sp,#L%d\n", mcountlab);
		printf("\tcall\tmcount\n\tinc\tsp,#2\n");
#endif
	}
	entlab = getlab();
	jlab = getlab();
	printf("\tjpr\tL%d\n", entlab);
	printf("L%d:\n", jlab);
}

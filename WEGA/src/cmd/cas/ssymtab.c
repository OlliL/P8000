static char sccsid[] = "@[$]ssymtab.c\t1.3 05/06/83 13:26:37 - 87wega3.2";

/*
 * ssymtab - the symbol tables of the user symbols
 *
 * They live in three segments that grow by ssgbrk: the symbol table (segment 7, the
 * entries of struct sym, addressed by their offset), the information table (8, the
 * values) and the name table (9).  The first 0x30 bytes of each segment are not
 * used, and an index is the offset in the segment less 0x30, so that 0 means
 * "no symbol".  hashtab holds the first symbol of the chain of each hash value, blkstack
 * the list of the local symbols of each block level.
 */
#include "cas.h"

#define STAB	0x87000030L
#define ITAB	0x88000030L
#define NTAB	0x89000030L

int blklevel = 1;			/* nesting level of { } */
unsigned stoff = 2;			/* used part of the segments, and their size */
unsigned stlim = 0x400;
unsigned itoff = 2;
unsigned itlim = 0x400;
unsigned ntoff = 2;
unsigned nmlim = 0x400;

unsigned blkstack[10];
unsigned hashtab[1000];

#ifdef OLD_CAS
/*
 * The symbol table of the assembler of the old compilers (host/OLDCC.md D17): the object lists the symbols in the order
 * of the slots of the hash table of the PLZ assembler /bin/as (read from its pass 1; host/recon/asorder.py): 2039 slots,
 * the hash of the length byte and the characters (folded to upper case, less 0xda, alternately into the low and the high
 * byte of k; h += k), open addressing with the step 47, the permanent names of as entered first. A name of a module
 * counts with its first 8 characters (a permanent one whole). Every name but ~L1, ~L2 gets an entry in the order cas enters it
 * (stenter). Only with -H (hflag, main.c): without it the symbols stay in the order of entry, as in /bin/cas.
 */
#include "plzperm.h"
#define PLZN	2039
#define PLZSTEP	47

int plzslot[PLZN];		/* the entry in a slot + 1; a permanent name: -1 */
int plzidx[PLZN];		/* the symbol table index of an entry */
int plzdup[PLZN];		/* the next entry of the same slot + 1 */
int nplz;			/* entries */
extern int hflag;
char plzover[PLZN];		/* an entry without a slot */
static int plzon;

/* the length of a name: at most 8 characters, a permanent name (perm) whole */
static
plzlen(s, perm)
char *s;
{
	register int n;

	for (n = 0; (perm || n < 8) && s[n]; n++)
		;
	return (n);
}

static
plzhash(s, perm)
register char *s;
{
	register unsigned h, k, c;
	register int n, low;

	n = plzlen(s, perm);
	h = 0;
	k = 0;
	c = ((n & 0x5f) - 0xda) & 0xff;
	k = c;
	h = k;
	for (low = 0; n > 0; n--, s++) {
		c = ((*s & 0x5f) - 0xda) & 0xff;
		if (low)
			k = (k & 0xff00) | c;
		else
			k = (k & 0x00ff) | (c << 8);
		low = !low;
		h += k;
	}
	return (h % PLZN);
}

static
plzeq(a, pa, b, pb)
register char *a, *b;
{
	register int n;

	n = plzlen(a, pa);
	if (n != plzlen(b, pb))
		return (0);
	for (; n > 0; n--, a++, b++)
		if (pa && pb ? (*a & 0x5f) != (*b & 0x5f) : *a != *b)	/* the names of a module: exact (_bflag, _Bflag) */
			return (0);
	return (1);
}

/* the slot of name: the one that holds it, or the free one it goes into */
static
plzlook(name, perm)
char *name;
{
	register int i, n;
	register int e;

	i = plzhash(name, perm);
	for (n = 0; (e = plzslot[i]) != 0; n++) {
		if (n == PLZN)
			return (-1);	/* the table is full */
		/* a name of the module that is a permanent one (a register, a mnemonic) gets a slot of its own: it is written */
		if (e < 0 ? perm && plzeq(plzperm[-e - 1], 1, name, perm) : plzeq((char *)stabp(plzidx[e - 1])->s_name, 0, name, perm))
			break;
		i = (i + PLZSTEP) % PLZN;
	}
	return (i);
}

/* a new symbol: its entry, in the slot of its name */
plzadd(idx, name)
int idx;
char *name;
{
	register int i, e;

	if (!plzon) {
		plzon = 1;
		for (e = 0; plzperm[e]; e++) {
			if (hflag < 2 && plzperm[e + 1] == 0)	/* the name in slot 1861: only -HH */
				break;
			i = plzlook(plzperm[e], 1);
			if (i >= 0 && plzslot[i] == 0)
				plzslot[i] = -e - 1;
		}
	}
	if (nplz >= PLZN)
		error(4, "symbol table full\n");
	plzidx[nplz] = idx;
	/* the frame constants of codgen (~L1, ~L2) get no slot (troff: _oline in slot 429; host/OLDCC.md D17) */
	i = *name == '~' ? -1 : plzlook(name, 0);
	if (i < 0)	/* no slot left (more names than as could hold: old_max.s of the casold corpus; what the old assembler did
			   then is not known): written behind the others, in the order of entry */
		plzover[nplz] = 1;
	else if (plzslot[i] == 0)
		plzslot[i] = nplz + 1;
	else if ((e = plzslot[i]) > 0) {	/* the name again (another block, or another case): behind the others */
		while (plzdup[e - 1])
			e = plzdup[e - 1];
		plzdup[e - 1] = nplz + 1;
	}
	nplz++;
}
#endif

/* room for n bytes in the symbol table */
struct sym *
stalloc(n)
int n;
{
	register struct sym *p;
	register int seg;
	char *base;

	if (stoff + n > stlim) {
		base = (char *)STAB;
		seg = *(char *)&base & 0xF;
		if (ssgbrk(seg, 0x400) == -1L) {
			perror("symtab");
			done(-1);
		}
		stlim += 0x400;
	}
	p = (struct sym *)TABADDR(STAB, stoff);
	stoff += n;
	return (p);
}

/* room for n bytes in the information table */
struct sym *
italloc(n)
int n;
{
	register struct sym *p;
	register int seg;
	char *base;

	if (itoff + n > itlim) {
		base = (char *)ITAB;
		seg = *(char *)&base & 0xF;
		if (ssgbrk(seg, 0x400) == -1L) {
			perror("infotab");
			done(-1);
		}
		itlim += 0x400;
	}
	p = (struct sym *)TABADDR(ITAB, itoff);
	itoff += n;
	return (p);
}

/* a copy of the string in the name table */
char *
namalloc(s)
char *s;
{
	register char *p;
	register int seg;
	char *base;

	if (strlen(s) + ntoff + 1 > nmlim) {
		base = (char *)NTAB;
		seg = *(char *)&base & 0xF;
		if (ssgbrk(seg, 0x400) == -1L) {
			perror("namtab");
			done(-1);
		}
		nmlim += 0x400;
	}
	p = TABADDR(NTAB, ntoff);
	strcpy(p, s);
	ntoff += strlen(s) + 1;
	return (p);
}

/* the entry of a symbol table index */
struct sym *
stabp(idx)
int idx;
{
	if (idx)
		return ((struct sym *)(TABADDR(STAB, idx)));
	return (0);
}

/* the entry of the information table */
struct sym *
itabp(idx)
int idx;
{
	if (idx)
		return ((struct sym *)(TABADDR(ITAB, idx)));
	return (0);
}

/* enter a name that is not in the table yet; returns the index of the new entry */
stenter(name, mode)
char *name;
unsigned char mode;
{
	register int h;
	register struct sym *p;
	register struct sym *p2;

	if (*name != 0) {
		h = hash(1000, name);
		if (hashtab[h] == 0L && (mode & 6) != 6) {
			p = stalloc(10);
			p->s_2 = (long)namalloc(name);
			p->s_type = 0;
			p->s_7 = 0;
			p->s_8 = 0;
			hashtab[h] = ((char *)p - (char *)STAB);
#ifdef OLD_CAS
			if (hflag)
				plzadd(hashtab[h], name);
#endif
			return (hashtab[h]);
		}
	} else {
		p = stalloc(10);
		p->s_2 = 0;
		p->s_type = 0;
		p->s_7 = 0;
		p->s_8 = 0;
		return (((char *)p - (char *)STAB));
	}
	p2 = stalloc(16);
	p2->s_2 = (long)namalloc(name);
	p2->s_type = 0;
	p2->s_8 = 0;
	if (hashtab[h] != 0L) {
		p2->s_14 = hashtab[h];
		p2->s_7 = 8;
	}
	if ((mode & 6) == 6) {
		p2->s_10 = blkstack[blklevel - 1];
		blkstack[blklevel - 1] = ((char *)p2 - (char *)STAB);
		p2->s_7 = p2->s_7 | 6;
		p2->s_12 = blklevel;
	}
	hashtab[h] = ((char *)p2 - (char *)STAB);
#ifdef OLD_CAS
	if (hflag)
		plzadd(hashtab[h], name);
#endif
	return (hashtab[h]);

}

/* set the type and the kind of a symbol and give it an entry in the information table */
setsym(idx, type, kind)
int idx;
unsigned char type;
unsigned char kind;
{
	register struct sym *sp;

	sp = stabp(idx);
	sp->s_type = type;
	sp->s_7 = sp->s_7 | kind;
	switch (type) {
	case 1:
	case 3:
	case 4:
		sp->s_8 = (char *)italloc(6) - (char *)ITAB;
		break;
	case 2:
		sp->s_8 = (char *)italloc(12) - (char *)ITAB;
		break;
	}
}

/* the index of the symbol with this name, or 0 */
stlook(name, mode)
char *name;
unsigned char mode;
{
	register int i;
	register int h;
	register struct sym *p;
	register struct sym *q;

	h = hash(1000, name);
	i = hashtab[h];
	for (;;) {
		if ((p = stabp(i)) == 0)
			return (0);
		if (strcmp(name, p->s_name) == 0)
			return (i);
		if ((p->s_7 & 8) == 8) {
			q = p;
			i = q->s_14;
		} else
			i = 0;
	}
}

/* { */
blkopen()
{
#ifdef OLD_CAS
	if (lcaux[cursec][cursub].la_0 >= OLD_ENTBLK)
		earlyopt();
#endif
	if (blklevel == 10)
		error(2, "Nesting too deep\n");
	else
		blklevel++;
}

/* }: the local symbols of the block are taken out of the hash chains */
blkclose()
{
	register struct sym *sp;
	register struct sym *q;
	register int h;
	register int i;
	unsigned n;
	unsigned a;
	unsigned b;

	blklevel--;
	if (blkstack[blklevel] != 0L) {
		n = blkstack[blklevel];
		blkstack[blklevel] = 0;
		while (n != 0L) {
			sp = stabp(n);
			a = 0;
			b = 0;
			if ((sp->s_7 & 6) == 6) {
				q = sp;
				a = q->s_10;
				sp->s_10 = 0;
			}
			if ((sp->s_7 & 8) == 8) {
				q = sp;
				b = q->s_14;
				sp->s_14 = 0;
			}
			h = hash(1000, sp->s_name);
			i = hashtab[h];
			if (i == n)
				hashtab[h] = b;
			else {
				while (i != n) {
					q = stabp(i);
					i = q->s_14;
				}
				q->s_14 = b;
			}
			n = a;
		}
	}
}

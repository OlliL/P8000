/*
host2.c - gopt (host): the functions of the port that the original does not have (the words of the Z8000 formats, the
bits of betatbl, the zero vectors of brecinit).
*/
#include "mfile2.h"

/* host: the double of the four words of fconsttbl[i] (big endian, IEEE 754 as the Z8070) and back */
double fcget(int i)
{
	uint64_t u = 0;
	double x;
	int k;

	for (k = 0; k < 4; k++)
		u = u << 16 | (fconsttbl[i].d[k] & 0xffff);
	memcpy(&x, &u, sizeof x);
	return x;
}

void fcput(int i, double x)
{
	uint64_t u;
	int k;

	memcpy(&u, &x, sizeof u);
	for (k = 3; k >= 0; k--, u >>= 16)
		fconsttbl[i].d[k] = (int)(u & 0xffff);
}

/* host: bit n of the flag word of betatbl[j] (the original reads the word at 8 and shifts) */
int bbit(int j, int n)
{
	struct bt *t = &betatbl[j];

	switch (n) {
	case 15: return t->f.b.f15;
	case 14: return t->f.b.f14;
	case 13: return t->f.b.bopt;
	case 12: return t->f.b.b12;
	case 11: return t->f.b.fl;
	case 10: return t->f.b.b10;
	}
	return (t->f.b.rest >> n) & 1;
}

/* host: the words of the symbol table file, big endian (the original reads them with fread and getw) */
int rd16(FILE *f)
{
	int h = getc(f), l = getc(f);

	return (int16_t)((h & 0xff) << 8 | (l & 0xff));
}

long rd32(FILE *f)
{
	long h = rd16(f) & 0xffff;

	return (int32_t)(h << 16 | (rd16(f) & 0xffff));
}

/* host: n symbol records of 22 bytes; the number of the records read */
int rdsyms22(struct sym *tab, int n, FILE *f)
{
	int k;

	for (k = 0; k < n; k++, tab++) {
		tab->nameoff = rd16(f);
		tab->stype = (unsigned)rd16(f) & 0xffff;
		tab->sclass = getc(f);
		tab->sbyte5 = getc(f);
		tab->sx6 = rd16(f);
		tab->soffset = rd32(f);
		tab->ssize = rd32(f);
		tab->sflags = rd16(f);
		tab->sx12 = rd16(f);
		tab->sx14 = rd16(f);
		if (feof(f))
			break;
	}
	return k;
}

/* host: "rw" of the original libc is "a+" there: read and write, at the end, the writes where the position is */
FILE *fopenrw(char *name)
{
	FILE *f = fopen(name, "r+");

	if (f == 0)
		f = fopen(name, "w+");
	if (f != 0)
		fseek(f, 0L, 2);
	return f;
}

/* host: segment 0 of the original, where a vector pointer of a block record that is not set (0) leads: z8k-emu gives
   a segment of zeros that the run reads and writes (a preheader of lpinv2.c has f0 and f4 only; buildgraph() reads f18) */
unsigned zseg0[32768];

void brecinit(struct brec *r)
{
	r->f0 = r->f4 = r->f8 = r->fc = r->f10 = r->f14 = r->f18 = zseg0;
}

/*
 * plzsym.c - draft (2026-11-29, not built): the symbol table of the PLZ assembler /bin/as, as read from its pass 1
 * (hash 0x532c, lookup 0x5644, next slot 0x53e8, table at 0x46f2 of the data). The same order of the symbols in the
 * object is what the assembler of the old C compilers (v0, v0a, v0p; vc?) wrote: the bss of their programs follows it
 * (OLDCC_LOG.md, 2026-11-29). Meant for the old cas (a switch that writes the symbol table in this order) and for the
 * rebuild of as (increment 170). The model and its measurements: ../asorder.py, README.md.
 *
 * A name is kept with its length in front: name[0] = length, name[1..] the characters.
 */

#define NSLOT	2039		/* the table: 2039 slots of one word (a pointer to the symbol record; 0 is free) */
#define STEP	47		/* the next slot after a collision */

char *slot[NSLOT];

/* the hash: the length byte and the characters, each folded to upper case and lowered by 0xda, go alternately into
 * the low and the high byte of k (the low byte first); the sum of the k is the hash */
unsigned
plzhash(name)
char *name;
{
	unsigned h, k;
	int n, low;
	char *p;

	n = (name[0] & 0x7f) + 1;
	h = 0;
	k = 0;
	low = 1;
	for (p = name; n > 0; n--, p++) {
		unsigned c;

		c = ((*p & 0x5f) - 0xda) & 0xff;
		if (low)
			k = (k & 0xff00) | c;
		else
			k = (k & 0x00ff) | (c << 8);
		low = !low;
		h += k;
	}
	return ((h & 0xffff) % NSLOT);
}

/* the names equal, the case folded (as compares the folded names) */
static int
plzeq(a, b)
char *a, *b;
{
	int n;

	if ((a[0] & 0x7f) != (b[0] & 0x7f))
		return (0);
	for (n = a[0] & 0x7f; n > 0; n--)
		if ((*++a & 0x5f) != (*++b & 0x5f))
			return (0);
	return (1);
}

/* the slot of name: the one that holds it, or the free one it goes into */
int
plzlookup(name)
char *name;
{
	int i;

	i = plzhash(name);
	while (slot[i] != 0 && !plzeq(slot[i], name))
		i = (i + STEP) % NSLOT;
	return (i);
}

/* enter name (once); the permanent names of as are entered first, in the order of its data, the EPU ones only with
 * -f (asorder.py, EPU_RANGES): their slots shape the probe chains of the names of a module */
int
plzenter(name)
char *name;
{
	int i;

	i = plzlookup(name);
	if (slot[i] == 0)
		slot[i] = name;
	return (i);
}

/* the symbols of the object are written by walking the slots 0 .. NSLOT-1 (the permanent names are not written) */

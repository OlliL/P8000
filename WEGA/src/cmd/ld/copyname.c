
static char sccsid[] = "@[$]copyname.c\t1.3  03/11/83 10:28:51 - 87wega3.2";
int spare05d6 = 0;	/* unused word after the stamp in the data of the original (0x05d6); guess: a variable of copyname.c */

/* unpack_run: copy a symbol name in the table form (8 bytes, or a long name with its continuation entries) to dst,
   zero padded; the number of continuation entries (sld unpack_run, Plexus cp8c; 0x22e8..0x2360 of /bin/ld) */
unpack_run(src, dst)
char *src;
char *dst;
{
	int n;
	register char *s;
	register char *d;
	char ch;

	n = 0;
	s = src;
	d = dst;
	if ((ch = *s) & 0x80) {
		ch &= 0x7f;
		n = (ch + 5) / 14;
		ch = n * 14 + 8;
	} else
		ch = 8;
	while (ch-- != 0) {
		if ((*d++ = *s) != 0)
			s++;
	}
	return n;
}

/* cp8c: build the table form of a C string: up to 8 characters zero padded, a longer name with the length byte
   and continuation entries (sld cp8c; 0x2360..0x23e2 of /bin/ld) */
cp8c(from, to)
char *from;
char *to;
{
	register char *q;
	register char *t;
	register char *f;
	char cnt;

	f = from;
	q = from;
	t = to;
	cnt = 0;
	while (*f++)
		cnt++;
	if (cnt <= 8)
		unpack_run(q, t);
	else {
		*t++ = cnt | 0x80;
		f--;
		while (q < f)
			*t++ = *q++;
		cnt -= 8;
		while (cnt > 0)
			cnt -= 14;
		while (cnt-- != 0)
			*t++ = 0;
	}
}


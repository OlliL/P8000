/*
 * symcut file: cut the names of the symbol table of a linked s.out file to 8 characters, as the symbol tables of
 * zmenu and zmprint of WEGA 3.1 have them (their ld wrote no longer names). A name of more than 8 characters takes
 * several 14 byte entries (first name byte 0x80 | length + 1); it becomes one entry with its first 8 characters, value,
 * type and the byte behind them kept. The file has no relocation (SF_STRIP): no entry number is referenced. The size
 * of the symbol table in the header is set anew. A host tool of the build, run by $(RUN).
 */

#include <stdio.h>

#define HDR	24
#define ENT	14
#define MAXF	40000

char	buf[MAXF];	/* the entries are moved down in place */

main(argc, argv)
int argc;
char **argv;
{
	int fd, n, segt, syms, off, i, o, ln, used;
	long imsize;

	if (argc != 2) {
		fprintf(stderr, "usage: symcut file\n");
		exit(2);
	}
	if ((fd = open(argv[1], 0)) < 0 || (n = read(fd, buf, MAXF)) <= HDR || n == MAXF) {
		fprintf(stderr, "symcut: cannot read %s\n", argv[1]);
		exit(1);
	}
	close(fd);
	imsize = ((long)(buf[2] & 0377) << 24) | ((long)(buf[3] & 0377) << 16) | ((buf[4] & 0377) << 8) | (buf[5] & 0377);
	segt = ((buf[10] & 0377) << 8) | (buf[11] & 0377);
	syms = ((buf[12] & 0377) << 8) | (buf[13] & 0377);
	if ((buf[19] & 1) == 0) {
		fprintf(stderr, "symcut: %s has relocation\n", argv[1]);
		exit(1);
	}
	off = HDR + segt + (int)imsize;
	if (off + syms != n) {
		fprintf(stderr, "symcut: %s: bad symbol table\n", argv[1]);
		exit(1);
	}
	o = off;
	for (i = off; i + ENT <= off + syms; ) {
		if (buf[i + 6] & 0200) {
			ln = buf[i + 6] & 0177;
			used = 6 + ln;
			for (n = 0; n < 6; n++)
				buf[o + n] = buf[i + n];
			for (n = 0; n < 8; n++)
				buf[o + 6 + n] = n < ln - 1 ? buf[i + 7 + n] : 0;
			i += (used + ENT - 1) / ENT * ENT;
		} else {
			for (n = 0; n < ENT; n++)
				buf[o + n] = buf[i + n];
			i += ENT;
		}
		o += ENT;
	}
	syms = o - off;
	buf[12] = syms >> 8;
	buf[13] = syms;
	if ((fd = creat(argv[1], 0666)) < 0 || write(fd, buf, o) != o) {
		fprintf(stderr, "symcut: cannot write %s\n", argv[1]);
		exit(1);
	}
	exit(0);
}

static char sccsid[] = "@[$]LOAD.c	                                  ";

/*
 * LOAD: sends an s.out file (N_MAGIC1, X_MAGIC1, X_MAGIC3) to the in-circuit emulator in the standard T format:
 * records "/AAAA LL SS data CC\r" on the standard output, each answered by the emulator with 0 (ack), 7 (nak,
 * the record again, at most 10 times) or 9 (abort); a message of LOAD is "9\r" and a line "//...".
 */

#include <s.out.h>

static char dbuf[30];
static char line[80];
static int lcnt;
static unsigned addr[3];
static unsigned cur;
static int magic;
static unsigned tsize;
static unsigned dsize;
static unsigned bsize;
static int unused;
static unsigned entry;

struct s_exec hdr;
struct segt seg;
int type;
extern int swap_flg;

puthex(n, digits, base)
register unsigned n;
int digits, base;
{
	register int d;

	if (digits == 0)
		return;
	puthex(n / base, --digits, base);
	d = n % base;
	line[lcnt++] = (d < 10 ? '0' : 'A' - 10) + d;
}

rdword(fd)
register int fd;
{
	int w;

	read(fd, &w, 2);
	return(w);
}

error(fmt, arg)
register char *fmt;
register int arg;
{
	printf("9\r");
	printf(fmt, arg);
	exit(1);
}

getack()
{
	register int c, c2;

	c = getchar() & 0177;
	c2 = getchar();
	if (c2 != '\r' && c2 != '\n')
		error("//bad ack sequence\r", 0);
	return(c);
}

cksum(a, n)
register unsigned a, n;
{
	int i, sum, x;

	sum = 0;
	for (i = 0; i <= 12; i += 4)
		sum += ((a >> i) & 017) + ((n >> i) & 017);
}

dsum(buf, n)
register char *buf;
int n;
{
	register int i, sum;
	int j;

	sum = 0;
	for (i = 0; i < n; i++)
		sum += ((buf[i] << 0) & 017) + ((buf[i] >> 4) & 017);
	return(sum);
}

gettype(fd)
register int fd;
{
	switch (magic) {
	case N_MAGIC1:
		type = 0;
		break;
	case S_MAGIC1:
	case S_MAGIC3:
		type = 1;
		break;
	case X_MAGIC1:
		type = 2;
		break;
	case X_MAGIC3:
		type = 3;
		break;
	default:
		error("//not U8000 pure object file\r", 0);
		break;
	}
	read(fd, &hdr, sizeof hdr);
	if (swap_flg)
		swab(&hdr, &hdr, sizeof hdr);
	switch (type) {
	case 2:
		if (hdr.s_flag & SF_Z8)
			type = 4;
		else
			type = 6;
		break;
	case 3:
		if (hdr.s_flag & SF_Z8)
			type = 5;
		else
			type = 7;
		break;
	}
}

putrec(a, n)
register unsigned a;
register int n;
{
	register int i;
	char *p;
	int s;

	i = n;
	p = dbuf;
	line[lcnt++] = '/';
	puthex(a, 4, 16);
	puthex(n, 2, 16);
	s = cksum(a, n);
	puthex(s, 2, 16);
	while (i--)
		puthex(*p++, 2, 16);
	if (n) {
		s = dsum(dbuf, n);
		puthex(s, 2, 16);
	}
	line[lcnt++] = '\r';
	write(1, line, lcnt);
	lcnt = 0;
}

char
sendrec(a, n)
register unsigned a;
int n;
{
	register int tries;
	char c;

	tries = 1;
	do {
		putrec(a, n);
		c = getack();
		if (c == '9')
			error("//ABORT -%c-\r", c);
	} while (tries++ <= 10 && c == '7');
	return(c);
}

getsegs(fd)
register int fd;
{
	int nseg, i;

	switch (magic) {
	case N_MAGIC1:
	case S_MAGIC1:
	case S_MAGIC3:
	case X_MAGIC1:
	case X_MAGIC3:
		entry = hdr.s_entry;
		nseg = hdr.s_segt / sizeof(struct segt);
		tsize = dsize = bsize = 0;
		addr[0] = 0;
		for (i = 0; i < nseg; i++) {
			read(fd, &seg, sizeof seg);
			if (swap_flg)
				swapsegt(&seg);
			tsize += seg.sg_code;
			dsize += seg.sg_data;
			if (type != 4 && type != 5)
				bsize += seg.sg_bss;
			if (seg.sg_atr & SG_OCODE)
				addr[0] = (seg.sg_coff & 0377) << 8;
			if (seg.sg_atr & SG_ODATA)
				addr[1] = (seg.sg_doff & 0377) << 8;
			else
				addr[1] = addr[0] + tsize;
			if (seg.sg_atr & SG_OBSS)
				addr[2] = (seg.sg_boff & 0377) << 8;
			else
				addr[2] = addr[1] + dsize;
		}
	}
}

check()
{
	if (entry < addr[0])
		error("//entry point too low\r", 0);
	if (addr[0] + tsize > addr[1] && addr[1] + dsize + bsize > addr[0])
		error("//data and text overlap\r", 0);
}

getblk(fd, s)
int fd, s;
{
	register int len;
	register unsigned *sp;
	int n;

	n = 0;
	switch (s) {
	case 0:
		sp = &tsize;
		break;
	case 1:
		sp = &dsize;
		break;
	case 2:
		sp = &bsize;
		break;
	default:
		error("//LOAD: internal error getrec\r", 0);
	}
	len = *sp / 30 ? 30 : *sp;
	*sp -= len;
	if (s != 2)
		n = read(fd, dbuf, len);
	else
		n = len;
	if (len != n)
		error("//file read error\r", 0);
	return(n);
}

clrbuf()
{
	register int i;

	for (i = 0; i < 30; i++)
		dbuf[i] = 0;
}

main(argc, argv)
int argc;
char *argv[];
{
	register int i, n;
	int fd, c;

	if ((fd = open(argv[1], 0)) < 0)
		error("//can't open file %s\r", argv[1]);
	if (access(argv[1], 1) < 0)
		error("//%s not executable\r", argv[1]);
	read(fd, &magic, 2);
	if (!goodmagic(magic))
		error("//illegal file type\r", 0);
	if (swap_flg)
		swab(&magic, &magic, 2);
	lseek(fd, 0L, 0);
	gettype(fd);
	getsegs(fd);
	check();
	printf("0\r");
	for (i = 0; i <= 2; i++) {
		cur = addr[i];
		if (i == 2)
			clrbuf();
		if (type == 5 && i == 1)
			continue;
		while ((n = getblk(fd, i)) > 0) {
			c = sendrec(cur, n);
			if (c != '0')
				error("//ABORT -%c-\r", c);
			cur += n;
		}
	}
	c = sendrec(entry, 0);
	if (c != '0')
		error("//ABORT -%c-\r", c);
	close(fd);
	if (swap_flg)
		execl("/usr/bin/SYS", "SYS", 0);
}

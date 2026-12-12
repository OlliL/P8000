static char sccsid[] = "@[$]ztoc.1.c\t1.5 11/09/81 11:52:20 - 87wega3.2c.";
char copyright[] = "uimage 3.2,  Copyright 87wega3.2. 81 10 16";

/*
 * uimage: a zobj module of the PLZ code generator (t.out) to an a.out object (s.out format).
 * Written from the binary /usr/bin/uimage (no source known; the names are guesses), increment 170.
 */

struct sect {			/* a section of the module while it is read */
	int	s_size;		/* its size */
	int	s_pc;		/* the location counter */
	int	s_fd;		/* the temporary file of its bytes */
	int	s_rfd;		/* the temporary file of its relocation words */
};

struct segtab {			/* an entry of the segment table */
	char	g_no, g_coff, g_doff, g_boff;
	unsigned g_code, g_data, g_bss;
	int	g_atr;
	long	g_unused;
};

struct header {			/* the s.out header */
	int	h_magic;
	long	h_imsize;
	long	h_bss;
	unsigned h_segt;
	unsigned h_syms;
	long	h_entry;
	unsigned h_flag;
	long	h_unused;
};

struct rel {
	int	r_sec;
	int	r_off;
};

struct sym {			/* a symbol entry of the s.out file (14 bytes) */
	long	y_val;
	char	y_type;
	char	y_seg;
	char	y_name[8];
};

char	*infile = (char *)-1;
char	*outfile = (char *)-1;
int	modsize = 0;		/* bytes of the module table */
int	nsyms = 0;		/* symbol entries of 14 bytes */
int	nsegref = 0;
unsigned nmods = 0;
int	codesec = -1;
int	datasec = -1;
int	bsssec = -1;
int	linksec = -1;
int	minfosec = -1;
int	segflag = 0;
int	fshort = 0;
int	fsegm = 0;
int	foffs = 0;
int	skipb = 0;
int	skipw = 0;
int	stkmod = -1;
int	vflag = 0;
int	relmod = 0;
int	entryflag = 0;
int	nsect = 0;
int	nrel = 0;
int	fdslot[20] = {
	-1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
	-1, -1, -1, -1, -1, -1, -1, -1, -1, -1
};
int	nslot = 0;
static char inbuf[512];
static int inpos;
static int inlen;

int	dfd, drfd;
unsigned datasize;
int	symfd;
char	bufs[10][512];
unsigned minfosize;
int	outfd;
struct sect lsect;
char	namebuf[256];
struct sect csect;
int	bcnt[9];
struct sect bsect;
int	rfd, rrfd;
struct sect dsect;
unsigned entry;
unsigned bsssize;
int	modtab[200];
int	bfd, brfd;
struct segtab seg;
char	*progname;
int	tmpfd;
int	infd;
unsigned linksize;
int	symsize;
int	cfd;
unsigned codesize;
struct header hdr;
struct rel reltab[200];

addfd(fd)
register int fd;
{
	fdslot[fd] = nslot++;
}

flushall()
{
	register int i, s;

	for (i = 0; i < 20; i++)
		if ((s = fdslot[i]) != -1)
			write(i, bufs[s], bcnt[s]);
}

mkf(name)
register char *name;
{
	register char *p;
	register int fd;

	p = mktemp(name);
	fd = creat(p, 0644);
	if (fd == -1)
		error(52);
	close(fd);
	fd = open(p, 2);
	if (fd == -1)
		error(52);
	addfd(fd);
	return(fd);
}

bwrite(fd, buf, n)
char *buf;
register int n;
{
	register int s = fdslot[fd];
	register char *p = buf;
	int cnt = n;

	while (n--) {
		bufs[s][bcnt[s]] = *p++;
		++bcnt[s];
		if (bcnt[s] == 512) {
			write(fd, bufs[s], 512);
			bcnt[s] = 0;
		}
	}
	return(cnt);
}

readn(fd, buf, n)
char *buf;
{
	register char *p = buf;
	register int k = n;

	if (fd != infd)
		return(read(fd, p, n));
	while (k--)
		*p++ = getb();
	return(n);
}

getb()
{
	if (inpos == inlen) {
		inlen = read(infd, inbuf, 512);
		inpos = 0;
	}
	return(inbuf[inpos++] & 0377);
}

getw()
{
	static char w[2];
	register int *p = (int *)w;

	w[0] = getb();
	w[1] = getb();
	return(*p);
}

putw(fd, w)
register int fd;
{
	bwrite(fd, &w, 2);
}

putb(fd, c)
register int fd;
char c;
{
	c &= 0377;
	bwrite(fd, &c, 1);
}

ungetb()
{
	if (inpos == 0)
		fatal("internal error - UB on empty buffer\n");
	inpos--;
}

ungetw()
{
	if (inpos == 0 || inpos == 1)
		fatal("internal error - UW on empty buffer\n");
	inpos -= 2;
}

putsym(len, name, type, val, segno)
char *name;
char type;
long val;
char segno;
{
	register int n;
	struct sym y;

	y.y_type = type;
	y.y_val = val;
	y.y_seg = segno;
	bwrite(symfd, &y, 6);
	if (len > 8) {
		putb(symfd, (char)(++len | 0200));
		while (*name)
			putb(symfd, *name++);
		n = (len + 6) % 14;
		if (n != 0)
			n = 14 - n;
		while (n--)
			putb(symfd, 0);
	} else
		bwrite(symfd, name, 8);
	nsyms += (len + 6) / 14;
	if ((len + 6) % 14 != 0)
		nsyms++;
}

char	*tnames[9] = {
	"/tmp/ttXXXXXX",
	"/tmp/trtXXXXXX",
	"/tmp/tdXXXXXX",
	"/tmp/trdXXXXXX",
	"/tmp/tmXXXXXX",
	"/tmp/trmXXXXXX",
	"/tmp/tbXXXXXX",
	"/tmp/trbXXXXXX",
	"/tmp/tsXXXXXX"
};

init()
{
	umask(0);
	tmpfd = outfd;
	addfd(tmpfd);
	lseek(tmpfd, 24L, 0);
	lseek(tmpfd, segflag ? 48L : 16L, 1);
	cfd = mkf(tnames[1]);
	dfd = mkf(tnames[2]);
	drfd = mkf(tnames[3]);
	rfd = mkf(tnames[4]);
	rrfd = mkf(tnames[5]);
	bfd = mkf(tnames[6]);
	brfd = mkf(tnames[7]);
	symfd = mkf(tnames[8]);
}

cleanup()
{
	register int i;

	for (i = 1; i < 9; i++)
		unlink(tnames[i]);
}

fatal(s, a)
char *s;
{
	printf("%s: ", progname);
	printf(s, a);
	putchar('\n');
	flushall();
	exit(1);
}

warning(s, a)
char *s;
{
	printf("%s: ", progname);
	printf("warning ");
	printf(s, a);
	putchar('\n');
}

error(n)
{
	printf("%s: error #%u: ", progname, n);
	switch (n) {
	case 20:
		printf("begin section expected\n");
		break;
	case 21:
		printf("module definition expected\n");
		break;
	case 22:
		printf("illegal section name\n");
		break;
	case 23:
		printf("segmented modules not supported\n");
		break;
	case 25:
		printf("invalid opcode encountered\n");
		break;
	case 26:
		printf("warning: symbol name truncated to 8 chars\n");
		return;
	case 27:
		printf("bad stuff after disp\n");
		break;
	case 28:
		printf("ldword expected after rel, reldata or relprog\n");
		break;
	case 29:
		printf("ldbyte expected in pairs\n");
		break;
	case 31:
		printf("section declared more than once\n");
		break;
	case 32:
		printf("only one data section permitted\n");
		break;
	case 34:
		printf("abs entrypt not permitted\n");
		break;
	case 36:
		printf("ldbyte, ldword, or ldlong expected after sequence\n");
		break;
	case 37:
		printf("locnt is only meaningful if it increases the pc\n");
		break;
	case 38:
		printf("abs locnt not permitted\n");
		break;
	case 39:
		printf("nop's not permitted\n");
		break;
	case 40:
		printf("secref is not wega compatible\n");
		break;
	case 41:
		printf("this secaddr is not wega compatible\n");
		break;
	case 42:
		printf("nonaligned zref's are not wega compatible\n");
		break;
	case 43:
		printf("lobyte and hibyte can only modify ldword\n");
		break;
	case 44:
		printf("short, segment and offset are not wega compatible\n");
		break;
	case 45:
		printf("rep is only supported for ldbyte, ldword, and ldlong\n");
		break;
	case 48:
		printf("mismatch between expected and actual section sizes\n");
		break;
	case 49:
		printf("mismatch in module reference table size\n");
		break;
	case 50:
		printf("end of file encountered before expected\n");
		break;
	case 51:
		printf("too many module definitions\n");
		break;
	case 52:
		printf("can't create file\n");
		break;
	default:
		printf("internal error\n", n);
		break;
	}
	flushall();
	exit(1);
}

eq(a, b)
register char *a, *b;
{
	while ((*a | 040) == (*b | 040)) {
		if (*a++ == 0)
			return(1);
		b++;
	}
	return(0);
}

suffix(a, b)
register char *a, *b;
{
	register char *q = b;

	while (*a++)
		;
	while (*q++)
		;
	while ((*--a | 040) == (*--q | 040))
		if (q == b)
			return(1);
	return(0);
}

kind(s)
register char *s;
{
	if (eq(s, "code") || suffix(s, "_p"))
		return(1);
	if (eq(s, "data") || suffix(s, "_d"))
		return(2);
	if (eq(s, "bss") || eq(s, "_b"))
		return(3);
	if (eq(s, "LOCAL_STACK"))
		return(6);
	if (eq(s, "_linkage_info_table"))
		return(4);
	if (eq(s, "_module_info_table"))
		return(5);
	return(-1);
}

readhdr()
{
	register int tag, len, size, n, x, y;
	int secno;

	secno = len = size = n = x = y = 0;
	tag = getb();
	switch (tag) {
	case 2:
		len = getb();
		size = getw();
		readn(infd, namebuf, len - 2);
		if (vflag) {
			namebuf[len - 2] = 0;
			printf("module %s: size = %u (nonsegmented)\n", namebuf, size);
		}
		break;
	case 1:
		segflag = 1;
		len = getb();
		size = getw();
		y = getw();
		readn(infd, namebuf, len - 4);
		if (vflag) {
			namebuf[len - 2] = 0;
			printf("module %s: size = %u (segmented)\n", namebuf, size);
		}
		break;
	default:
		error(21);
		break;
	}
	tag = getb();
	if (tag != 12)
		fatal("no message tag\n");
	len = getb();
	y = getb();
	readn(infd, namebuf, len - 1);
	relmod = y == 0237 ? 1 : 0;
	for (tag = getb(); tag == 4; tag = getb()) {
		len = getb();
		n = getb();
		size = getw();
		readn(infd, namebuf, len - 3);
		namebuf[len - 3] = 0;
		switch (kind(namebuf)) {
		case 1:
			if (codesec == -1) {
				codesize = size;
				codesec = secno++;
				nsect++;
			} else
				error(31);
			break;
		case 2:
			if (datasec == -1) {
				datasize = size;
				datasec = secno++;
				nsect++;
			} else
				error(31);
			break;
		case 3:
			if (bsssec == -1) {
				bsssize = size;
				bsssec = secno++;
				nsect++;
			} else
				error(31);
			break;
		case 6:
			nsect++;
			break;
		case 4:
			if (linksec == -1) {
				linksize = size;
				linksec = secno++;
				nsect++;
			} else
				error(31);
			break;
		case 5:
			if (minfosec == -1) {
				minfosize = size;
				minfosec = secno++;
			} else
				error(31);
			break;
		default:
			error(22);
			break;
		}
	}
	ungetb();
}

addrel(sec, off, a, b)
{
	int addr, type;

	modsize += 6;
	if (sec == codesec) {
		addr = off;
		type = 2;
	} else if (sec == datasec) {
		addr = codesize + linksize + off;
		type = 4;
	} else if (sec == bsssec) {
		addr = codesize + linksize + datasize + off;
		type = 6;
	} else if (sec == 5) {
		addr = 0;
		type = modtab[off] << 4 | 8;
	} else
		error(54);
	if (nrel >= 200)
		error(51);
	reltab[nrel].r_sec = sec;
	reltab[nrel].r_off = off;
	nrel++;
	bwrite(rfd, &addr, 2);
	bwrite(rfd, &a, 2);
	bwrite(rfd, &b, 2);
	bwrite(rrfd, &type, 2);
	type = 0;
	bwrite(rrfd, &type, 2);
	bwrite(rrfd, &type, 2);
}

addmod()
{
	if (nmods < 200)
		modtab[nmods++] = nsyms;
	else
		error(55);
}

putentry()
{
	struct sym y;
	char *name;

	if (entryflag) {
		name = "plzentry";
		y.y_type = '"';
		y.y_val = entry;
		putsym(8, name, y.y_type, y.y_val, 0);
	}
	symsize = nsyms * 14;
}

struct sect *sects[4] = { (struct sect *)-1, (struct sect *)-1, (struct sect *)-1, (struct sect *)-1 };

setsects()
{
	csect.s_size = codesize;
	csect.s_pc = 0;
	csect.s_fd = tmpfd;
	csect.s_rfd = cfd;
	lsect.s_size = linksize;
	lsect.s_pc = 0;
	lsect.s_fd = tmpfd;
	lsect.s_rfd = cfd;
	dsect.s_size = datasize;
	dsect.s_pc = 0;
	dsect.s_fd = dfd;
	dsect.s_rfd = drfd;
	bsect.s_size = bsssize;
	bsect.s_pc = 0;
	bsect.s_fd = bfd;
	bsect.s_rfd = brfd;
	if (codesec != -1)
		sects[codesec] = &csect;
	if (datasec != -1)
		sects[datasec] = &dsect;
	if (linksec != -1)
		sects[linksec] = &lsect;
	if (bsssec != -1)
		sects[bsssec] = &bsect;
	if (segflag) {
		stkmod = nsyms;
#ifdef SHIPPED
		putsym(7, "_stkseg", (char)'`', 0L, (char)0);
#else
		putsym(7, "_stkseg", (char)'`', 0, 0);
#endif
	}
}

process()
{
	static long sval;
	static char stype;
	static char sname[256];
	static int keep;
	static struct sect *cur;
	static int nsec = -1;
	static int osec = -1;
	static int op;
	static int t1;
	static int t2;
	static int a3;
	static int mod;
	static int w2;
	static int sec;
	static int styp2;
	static unsigned loc;
	static unsigned off;
	static unsigned val;
	static int len;
	static int rbits;
	static int left;
	static unsigned pc;
	static int disp;
	static int base;
	register int fd, rfd;
	int i, x, v, xa, xb;

	cur = (struct sect *)-1;
	rbits = 0;
	base = 0;
	disp = 0;
	keep = 0;
	pc = 0;
	left = fd = rfd = 0;
	while ((op = getb()) != 3) {
		switch (op) {
		case 32:
			val = getb();
			putb(fd, val);
			if (skipb)
				skipb = 0;
			else {
				putb(rfd, 0);
				pc++;
				left--;
			}
			break;
		case 33:
			if (pc & 1)
				fatal("ldword at odd address, locnt = %x\n", pc);
			val = getw() + disp + base;
			putw(fd, val);
			if (skipw)
				skipw = 0;
			else
				putw(rfd, rbits);
			pc += 2;
			left -= 2;
			break;
		case 34:
			if (pc & 1)
				fatal(" ldlong at odd address. locnt = %x\n", pc);
			val = getw() + disp + base;
			w2 = getw();
			putw(fd, val);
			putw(fd, w2);
			putw(rfd, rbits);
			putw(rfd, rbits);
			pc += 4;
			left -= 4;
			break;
		case 66:
			sec = getb();
			keep = 1;
			if (sec == codesec) {
				rbits = segflag ? 3 : 2;
				base = 0;
			} else if (sec == linksec) {
				rbits = 2;
				base = codesize;
			} else if (sec == datasec) {
				rbits = segflag ? 0x105 : 4;
				base = segflag ? 0 : codesize + linksize;
			} else if (sec == bsssec) {
				rbits = segflag ? 0x207 : 6;
				if (modsize != minfosize)
					error(60);
				base = segflag ? 0 : codesize + linksize + datasize + modsize;
			} else
				fatal("bad section after rel\n");
			break;
		case 67:
			base = segflag ? 0 : codesize + linksize;
			rbits = segflag ? 0x105 : 4;
			keep = 1;
			break;
		case 68:
			base = 0;
			rbits = segflag ? 3 : 2;
			keep = 1;
			break;
		case 69:
			disp = getw();
			keep = 1;
			break;
		case 8:
			sec = getb();
			off = getw();
			entry = off;
			entryflag++;
			if (sec == linksec)
				entry += codesize;
			else if (sec != codesec)
				fatal("entry point not in code space\n");
			break;
		case 9:
			sec = getb();
			off = getw();
			error(34);
			break;
		case 13:
		case 14:
			sec = getb();
			break;
		case 10:
		case 11:
			len = getb();
			readn(infd, namebuf, len);
			break;
		case 16:
			loc = getw();
			while (pc < loc) {
				putb(fd, 0);
				putb(rfd, 0);
				left--;
				pc++;
			}
			break;
		case 17:
			loc = getw();
			error(38);
			break;
		case 18:
			sec = getw();
			off = getw();
			a3 = getw();
			w2 = getw();
			addrel(sec, off, a3, w2);
			break;
		case 19:
			val = getw();
			val = val * 6 + codesize + linksize + datasize;
			putw(fd, val);
			putw(rfd, 4);
			pc += 2;
			left -= 2;
			break;
		case 35:
			mod = getw();
			if (segflag) {
				if (fshort) {
					rbits = modtab[mod] << 4 | 10;
					fsegm = 0;
					foffs = 0;
					fshort = 0;
				} else {
					if (fsegm == 0) {
						rbits = modtab[mod] << 4 | 9;
						putw(fd, 0x8000);
						putw(rfd, rbits);
						pc += 2;
						left -= 2;
					}
					if (foffs == 0) {
						rbits = modtab[mod] << 4 | 8;
						fsegm = 0;
					}
				}
			} else
				rbits = modtab[mod] << 4 | 8;
			if (foffs)
				foffs = 0;
			else {
				putw(fd, disp);
				putw(rfd, rbits);
				pc += 2;
				left -= 2;
			}
			break;
		case 36:
			sec = getb();
			if (segflag) {
				if (sec == codesec) {
					putw(rfd, 0x13);
					putw(fd, 0x8000);
				} else if (sec == datasec) {
					putw(rfd, 0x115);
					putw(fd, 0x8100);
				} else if (sec == bsssec) {
					putw(rfd, 0x217);
					putw(fd, 0x8200);
				}
				pc += 2;
				left += 2;
			} else
				error(40);
			break;
		case 37:
			sec = getb();
			v = val = getw() + disp;
			if (sec == codesec) {
				x = 0;
				rbits = 2;
			} else if (sec == linksec) {
				rbits = 2;
				val = val + codesize;
			} else if (sec == datasec) {
				x = 0x100;
				rbits = 4;
				val = codesize + linksize + val;
			} else {
				x = 0x200;
				rbits = 6;
				val = codesize + datasize + linksize + val;
			}
			if (pc & 1)
				fatal("secaddr at odd address, locnt = %u\n", pc);
			if (segflag) {
				rbits = x | rbits | 1;
				if (fshort) {
					if (foffs) {
						putb(fd, (char)'\0');
						skipb = 1;
						foffs = 0;
						rbits = stkmod << 4 | 10;
					} else {
						putw(fd, v & 0377 | x);
						rbits = rbits | 040;
					}
					fshort = 0;
				} else {
					if (fsegm == 0) {
						if (foffs && sec == 2) {
							putw(fd, v | 0x8000);
							putw(rfd, stkmod << 4 | 9);
							putw(rfd, stkmod << 4 | 8);
							skipw = 1;
						} else {
							putw(fd, x | 0x8000);
							putw(rfd, rbits | 020);
						}
						pc += 2;
						left -= 2;
					}
					if (foffs == 0) {
						rbits = rbits | 0;
						putw(fd, v);
						fsegm = 0;
					}
				}
			} else
				putw(fd, val);
			if (foffs)
				foffs = 0;
			else {
				putw(rfd, rbits);
				left -= 2;
				pc += 2;
			}
			break;
		case 38:
			mod = getw();
			nsegref++;
			if (pc & 1)
				error(42);
			val = modsize + codesize + datasize + linksize;
			putw(fd, val);
			putw(rfd, 4);
			putw(fd, 0);
			putw(rfd, 0);
			addrel(5, mod, 0, 0);
			pc += 4;
			left -= 4;
			break;
		case 64:
			val = getb();
			op = getb();
			switch (op) {
			case 32:
				xa = getb();
				for (i = val; i > 0; i--) {
					putb(fd, xa);
					putb(rfd, 0);
					left--;
					pc++;
				}
				break;
			case 33:
				xa = getw();
				if (pc & 1)
					fatal("ldword at odd address, locnt = %u\n", pc);
				for (i = val; i > 0; i--) {
					putw(fd, xa);
					putw(rfd, 0);
					pc += 2;
					left -= 2;
				}
				break;
			case 34:
				xa = getw();
				xb = getw();
				for (i = val; i > 0; i--) {
					putw(fd, xa);
					putw(fd, xb);
					putw(rfd, 0);
					pc += 4;
					left -= 4;
				}
				break;
			default:
				error(36);
				break;
			}
			break;
		case 65:
			val = getb();
			op = getb();
			switch (op) {
			case 32:
				for (i = val; i > 0; i--) {
					xa = getb();
					putb(fd, xa);
					putb(rfd, 0);
					left--;
					pc++;
				}
				break;
			case 33:
				for (i = val; i > 0; i--) {
					xa = getw();
					putw(fd, xa);
					putw(rfd, 0);
					pc += 2;
					left -= 2;
				}
				break;
			case 34:
				for (i = val; i > 0; i--) {
					xa = getw();
					putw(fd, xa);
					xa = getw();
					putw(fd, xa);
					putw(rfd, 0);
					pc += 4;
					left -= 4;
				}
				break;
			default:
				error(36);
				break;
			}
			break;
		case 70:
			rbits = 0;
			op = getb();
			if (op != 33)
				error(43);
			val = getw();
			val = val & 0377;
			putb(fd, val);
			putb(rfd, 0);
			pc++;
			left--;
			break;
		case 71:
			op = getb();
			if (op != 33)
				error(43);
			val = getw();
			val = (val & 0177400) >> 8;
			putb(fd, val);
			putb(rfd, 0);
			pc++;
			left--;
			break;
		case 5:
			len = getb();
			sec = getw();
			off = getw();
			t1 = getb();
			t2 = getw();
			if (relmod) {
				val = sec;
				sec = reltab[val].r_sec;
				off = off + reltab[val].r_off;
			}
			val = len - 7;
			readn(infd, sname, val);
			sname[val] = 0;
			if (val < 8)
				for (i = val; i < 8; i++)
					sname[i] = 0;
			if (sec == codesec) {
				stype = '"';
				styp2 = 0;
				sval = off;
			} else if (sec == datasec) {
				stype = '#';
				styp2 = 1;
				sval = off + (segflag ? 0x1000000L : (long)(codesize + linksize));
			} else if (sec == bsssec) {
				stype = '$';
				styp2 = 2;
				if (modsize != minfosize)
					error(60);
				sval = off + (segflag ? 0x2000000L : (long)(codesize + linksize) + (long)(datasize + modsize));
			} else
				fatal("bad section tag for global\n");
			putsym(val, sname, stype, sval, styp2);
			break;
		case 7:
			len = getb();
			t2 = getw();
			val = len - 2;
			readn(infd, sname, val);
			sname[val] = 0;
			if (val < 8)
				for (i = val; i < 8; i++)
					sname[i] = 0;
			stype = ' ';
			sval = 0;
			addmod();
			putsym(val, sname, stype, sval, 0);
			break;
		case 15:
			nsec = getb();
			if (nsec == osec)
				break;
			if (cur != (struct sect *)-1)
				cur->s_pc = pc;
			cur = sects[nsec];
			osec = nsec;
			nsec = -1;
			pc = cur->s_pc;
			left = cur->s_size - pc;
			fd = cur->s_fd;
			rfd = cur->s_rfd;
			break;
		case 72:
			if (segflag)
				fshort = 1;
			else
				error(44);
			break;
		case 73:
			if (segflag)
				fsegm = 1;
			else
				error(44);
			break;
		case 74:
			if (segflag)
				foffs = 1;
			else
				error(44);
			break;
		case 0:
			error(39);
			break;
		default:
			error(25);
			break;
		}
		if (keep == 0) {
			rbits = 0;
			base = 0;
			disp = 0;
		} else
			keep = 0;
	}
	cur->s_pc = pc;
}

writesegt()
{
	lseek(outfd, 24L, 0);
	if (segflag == 0) {
		seg.g_no = 0;
		seg.g_coff = 0;
		seg.g_doff = 0;
		seg.g_boff = 0;
		seg.g_unused = 0;
		seg.g_data = datasize + modsize;
		seg.g_bss = bsssize;
		seg.g_code = codesize + linksize;
		seg.g_atr = 7;
		write(outfd, &seg, 16);
	} else {
		seg.g_no = 0;
		seg.g_coff = 0;
		seg.g_doff = 0;
		seg.g_boff = 0;
		seg.g_unused = 0;
		seg.g_data = 0;
		seg.g_bss = 0;
		seg.g_code = codesize;
		seg.g_atr = 1;
		write(outfd, &seg, 16);
		seg.g_no = 1;
		seg.g_coff = 0;
		seg.g_doff = 0;
		seg.g_boff = 0;
		seg.g_unused = 0;
		seg.g_data = datasize;
		seg.g_bss = 0;
		seg.g_code = 0;
		seg.g_atr = 2;
		write(outfd, &seg, 16);
		seg.g_no = 2;
		seg.g_coff = 0;
		seg.g_doff = 0;
		seg.g_boff = 0;
		seg.g_unused = 0;
		seg.g_data = 0;
		seg.g_bss = bsssize;
		seg.g_code = 0;
		seg.g_atr = 4;
		write(outfd, &seg, 16);
	}
}

writehdr()
{
	hdr.h_magic = 0xE807;
	hdr.h_magic = segflag ? 0xE611 : 0xE707;
	hdr.h_imsize = (long)(codesize + linksize) + (long)(datasize + modsize);
	hdr.h_bss = (long)bsssize;
	hdr.h_segt = segflag ? 48 : 16;
	hdr.h_syms = symsize;
	hdr.h_entry = (long)entry;
	hdr.h_flag = 0;
	hdr.h_unused = 0;
	if (vflag) {
		printf(" image size: %6D\n", hdr.h_imsize);
		printf("   bss size: %6D\n", hdr.h_bss);
		printf("segtbl size: %6u\n", hdr.h_segt);
		printf("  syms size: %6u\n", hdr.h_syms);
		printf("entry point: %6D\n", hdr.h_entry);
	}
	lseek(outfd, 0L, 0);
	write(outfd, &hdr, 24);
}

copyto(n, fd)
register unsigned n;
register int fd;
{
	static char buf[512];
	register int k, rest;

	lseek(fd, 0L, 0);
	k = n >> 9;
	rest = n & 0777;
	while (k--) {
		read(fd, buf, 512);
		write(outfd, buf, 512);
	}
	read(fd, buf, rest);
	write(outfd, buf, rest);
}

args(argc, argv)
register char **argv;
register int argc;
{
	register char **p;

	if (argc < 2) {
		printf("%s: usage %s infile [-o outfile]\n", *argv, *argv);
		exit(1);
	}
	for (p = argv + 1; p < argv + argc; p++) {
		switch (**p) {
		case '-':
			switch ((*p)[1]) {
			case 'v':
				vflag = 1;
				break;
			case 'o':
				p++;
				outfile = *p;
				break;
			default:
				fatal("illegal option\n");
				break;
			}
			break;
		default:
			infile = *p;
			break;
		}
	}
	if (infile == (char *)-1) {
		printf("%s: no input file specified\n");
		exit(1);
	}
	if (outfile == (char *)-1)
		outfile = "a.out";
}

copyall()
{
	lseek(outfd, (long)(codesize + linksize) + 24, 0);
	lseek(outfd, segflag ? 48L : 16L, 1);
	copyto(datasize, dfd);
	copyto(modsize, rfd);
	copyto(codesize + linksize, cfd);
	copyto(datasize, drfd);
	copyto(modsize, rrfd);
	copyto(symsize, symfd);
}

padsects()
{
	register int k, n, i, pc, fd, rfd;

	for (i = 0; i < 4; i++) {
		if (sects[i] != (struct sect *)-1) {
			fd = sects[i]->s_fd;
			rfd = sects[i]->s_rfd;
			pc = sects[i]->s_pc;
			n = sects[i]->s_size - pc;
			for (k = n; k > 0; k--) {
				putb(fd, 0);
				putb(rfd, 0);
				n--;
				pc++;
			}
			if (n == 0 && (pc & 1)) {
				putb(fd, 0);
				putb(rfd, 0);
			}
		}
	}
}

main(argc, argv)
char **argv;
{
	if ((progname = rindex(*argv, '/')) != 0)
		progname++;
	else
		progname = *argv;
	args(argc, argv);
	if (vflag)
		printf("%s %s\t%s -> %s\n", progname, "3.2", infile, outfile);
	if ((infd = open(infile, 0)) < 0)
		fatal("can't open %s\n", infile);
	if ((outfd = creat(outfile, 0644)) < 0)
		fatal("can't creat %s\n", outfile);
	close(outfd);
	outfd = open(outfile, 2);
	readhdr();
	init();
	setsects();
	process();
	padsects();
	putentry();
	flushall();
	writehdr();
	writesegt();
	copyall();
	cleanup();
	if (nmods == 0 && nsegref == 0)
		chmod(outfile, 0755);
	exit(0);
}

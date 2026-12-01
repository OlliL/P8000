static char sccsid[] = "@[$]qparse.c\t2.1  09/12/83 22:12:19 - 87wega3.2";

/*
 * qparse.c: the configuration file /usr/spool/queuer/config parsed into the active configuration file: a line
 * "Q name status priority selection" for a queue (a device class), a line "D name status special backend options" for
 * a device of the queue before it, "#" a comment; the status files of the queues and devices are made in the status
 * directory. No source is known: written from the binary.
 */

#include <stdio.h>
#include "queuer.h"

extern int errno;
extern int acffd;

static FILE *cfp;
static char *prog;
static int flags;
static char line[512];
static char *lp;
static int state;
static int lineno;
static long off;
static long coff;
static long doff;
static int more;
static char curq[10];

long lseek();
char *strcpy(), *strcat(), *fgets();
char nextc();

/* a message: on stderr (flags 1), to the log (flags 2) */
#define ERR(code)	{ \
		if (flags & 1) \
			fprintf(stderr, "%s\n", buf); \
		if (flags & 2) \
			qlog(code, buf, WARN); \
		return (-1); \
	}

parse(fp, name, seq, count, fl)
FILE *fp;
char *name;
int seq, count, fl;
{
	struct acfhdr h;
	char buf[100];

	cfp = fp;
	prog = name;
	flags = fl;
	lineno = 0;
	if (openacf())
		return (-1);
	fseek(cfp, 0L, 0);
	lseek(acffd, 0L, 0);
	h.h_magic = AMAGIC;
	h.h_pid = 0;
	h.h_seq = seq;
	h.h_count = count;
	h.h_class.off = 0L;
	h.h_other.off = 0L;
	if (write(acffd, &h, sizeof(h)) != sizeof(h)) {
		sprintf(buf, "%s: error on write of acf", prog);
		ERR(82)
	}
	getline();
	if (more == 0) {
		sprintf(buf, "%s: configuration file is empty", prog);
		ERR(83)
	}
	off = (long)sizeof(h);
	coff = (long)OFF(h, h_class);
	doff = 0L;
	state = 1;
	while (more) {
		switch (*lp++) {
		case '#':
			break;
		case 'Q':
		case 'q':
			if (queue())
				return (-1);
			break;
		case 'D':
		case 'd':
			if (device())
				return (-1);
			break;
		default:
			lp--;
			sprintf(buf, "%s: invalid character at beginning of line %d: '%c' (hex %x)", prog, lineno, *lp, *lp);
			ERR(84)
		}
		getline();
	}
	if (!(state & 4)) {
		sprintf(buf, "%s: end of file not expected after line %d", prog, lineno - 1);
		ERR(85)
	}
	return (0);
}

queue()
{
	struct class cl;
	struct cstat cs;
	int fd;
	char c, lc;
	char *p;
	char buf[100];

	if (!(state & 1)) {
		sprintf(buf, "%s: queue entry misplaced, line %d", prog, lineno);
		ERR(86)
	}
	if (getword(cl.c_name, 9) == 0) {
		sprintf(buf, "%s: queue name invalid on line %d", prog, lineno);
		ERR(87)
	}
	for (p = cl.c_name; *p; )
		if (*p++ == ':') {
			sprintf(buf, "%s: queue name invalid on line %d (':' not allowed)", prog, lineno);
			ERR(88)
		}
	strcpy(curq, cl.c_name);
	if ((c = nextc()) == 0) {
		if (errno == 1)
			sprintf(buf, "%s: no status for queue %s on line %d", prog, cl.c_name, lineno);
		else
			sprintf(buf, "%s: invalid status for queue %s on line %d", prog, cl.c_name, lineno);
		ERR(89)
	}
	if ((lc = c | 040) != 'r' && lc != 'd') {
		sprintf(buf, "%s: invalid status ('%c') for queue %s on line %d", prog, c, cl.c_name, lineno);
		ERR(90)
	}
	cs.cs_state = lc == 'r' ? 6 : 3;
	if ((c = nextc()) == 0) {
		if (errno == 1)
			sprintf(buf, "%s: no priority for queue %s on line %d", prog, cl.c_name, lineno);
		else
			sprintf(buf, "%s: invalid priority for queue %s on line %d", prog, cl.c_name, lineno);
		ERR(91)
	}
	if ((lc = c | 040) != 'r' && lc != 'n' && lc != 'd') {
		sprintf(buf, "%s: invalid priority ('%c') for queue %s on line %d", prog, c, cl.c_name, lineno);
		ERR(92)
	}
	cs.cs_prio = lc == 'n' ? 1 : c == 'r' ? 0 : 2;
	if ((c = nextc()) == 0) {
		if (errno == 1)
			sprintf(buf, "%s: no selection for queue %s on line %d", prog, cl.c_name, lineno);
		else
			sprintf(buf, "%s: invalid selection for queue %s on line %d", prog, cl.c_name, lineno);
		ERR(93)
	}
	if ((lc = c | 040) != 'f' && lc != 's') {
		sprintf(buf, "%s: invalid selection ('%c') for queue %s on line %d", prog, c, cl.c_name, lineno);
		ERR(94)
	}
	cs.cs_select = lc == 'f' ? 0 : 1;
	if (c = nextc()) {
		sprintf(buf, "%s: extra characters on line for queue %s on line %d", prog, lineno);
		ERR(95)
	}
	if (errno != 2) {
		sprintf(buf, "%s: extra characters on line for queue %s on line %d", prog, lineno);
		ERR(96)
	}
	strcpy(cl.c_stat, STATDIR);
	strcat(cl.c_stat, cl.c_name);
	if (access(cl.c_stat, 0)) {
		if ((fd = creat(cl.c_stat, 0644)) == -1) {
			sprintf(buf, "%s: unable to create status file for queue %s", prog, cl.c_name);
			ERR(97)
		}
		if (write(fd, &cs, sizeof(cs)) != sizeof(cs)) {
			sprintf(buf, "%s: error on write of status file %s", prog, cl.c_stat);
			ERR(98)
		}
		close(fd);
	}
	cl.c_next.off = 0L;
	cl.c_dev.off = 0L;
	lseek(acffd, off, 0);
	if (write(acffd, &cl, sizeof(cl)) != sizeof(cl)) {
		sprintf(buf, "%s: i/o error on write of acf for queue %s", prog, cl.c_name);
		return (-1);
	}
	lseek(acffd, coff, 0);
	if (write(acffd, &off, 4) != 4) {
		sprintf(buf, "%s: i/o error on write of acf for queue %s", prog, cl.c_name);
		ERR(100)
	}
	coff = (long)OFF(cl, c_next) + off;
	doff = (long)OFF(cl, c_dev) + off;
	off += sizeof(cl);
	state |= 2;
	state &= ~5;
	return (0);
}

device()
{
	struct device d;
	struct Dstat ds;
	int fd;
	char c;
	char *p;
	char lc;
	char buf[100];
	int n;

	if (!(state & 2)) {
		sprintf(buf, "%s: device entry misplaced, line %d", prog, lineno);
		ERR(101)
	}
	if (getword(d.d_name, 9) == 0) {
		sprintf(buf, "%s: device name invalid on line %d", prog, lineno);
		ERR(102)
	}
	if ((c = nextc()) == 0) {
		if (errno == 1)
			sprintf(buf, "%s: no status for device %s on line %d", prog, d.d_name, lineno);
		else
			sprintf(buf, "%s: invalid status for queue %s on line %d", prog, d.d_name, lineno);
		ERR(103)
	}
	if ((lc = c | 040) != 'r' && lc != 'd') {
		sprintf(buf, "%s: invalid status ('%c') for device %s on line %d", prog, c, d.d_name, lineno);
		ERR(104)
	}
	ds.Dstatus = lc == 'r' ? 6 : 3;
	if (getword(d.d_dev, 65) == 0) {
		sprintf(buf, "%s: device special file name invalid on line %d", prog, lineno);
		ERR(105)
	}
	if (getword(d.d_back, 65) == 0) {
		sprintf(buf, "%s: device backend name invalid on line %d", prog, lineno);
		ERR(106)
	}
	n = 0;
	for (p = d.d_opts; *lp; lp++, p++, n++) {
		if (*lp == '\n')
			break;
		if (*lp == '\r')
			break;
		if (n >= 65)
			break;
		*p = *lp;
	}
	if (n == 65) {
		sprintf(buf, "%s: device backend option list too long on line %d", prog, lineno);
		ERR(107)
	}
	*p = 0;
	ds.Dform[0] = 0;
	strcpy(d.d_stat, STATDIR);
	strcat(d.d_stat, curq);
	strcat(d.d_stat, ":");
	strcat(d.d_stat, d.d_name);
	if (access(d.d_stat, 0)) {
		if ((fd = creat(d.d_stat, 0644)) == -1) {
			sprintf(buf, "%s: unable to create status file for device %s on line %d", prog, d.d_name, lineno);
			ERR(108)
		}
		if (write(fd, &ds, sizeof(ds)) != sizeof(ds)) {
			sprintf(buf, "%s: error on write of status file %s", prog, d.d_stat);
			ERR(109)
		}
		close(fd);
	}
	d.d_next.off = 0L;
	lseek(acffd, off, 0);
	if (write(acffd, &d, sizeof(d)) != sizeof(d)) {
		sprintf(buf, "%s: i/o error on write of acf for device %s", prog, d.d_name);
		ERR(110)
	}
	lseek(acffd, doff, 0);
	if (write(acffd, &off, 4) != 4) {
		sprintf(buf, "%s: i/o error on write of acf for device %s", prog, d.d_name);
		ERR(111)
	}
	doff = (long)OFF(d, d_next) + off;
	off += sizeof(d);
	state |= 7;
	return (0);
}

getline()
{
	lineno++;
	lp = line;
	more = fgets(line, sizeof(line), cfp) ? 1 : 0;
}

getword(buf, max)
register char *buf;
register int max;
{
	int n;

	n = 0;
	while (*lp == ' ' || *lp == '\t' || *lp == '\n' || *lp == '\r' || *lp == ',')
		lp++;
	if (*lp == 0)
		return (0);
	while (*lp && *lp != ' ' && *lp != '\t' && *lp != '\n' && *lp != '\r' && *lp != ',' && max > n) {
		n++;
		*buf++ = *lp++;
	}
	if (max == n || n == 0)
		return (0);
	*buf = 0;
	return (1);
}

char
nextc()
{
	char c;

	while (*lp == ' ' || *lp == '\t' || *lp == '\n' || *lp == '\r' || *lp == ',')
		lp++;
	if (*lp == 0) {
		errno = 2;
		return (0);
	}
	c = *lp++;
	if (*lp && *lp != ' ' && *lp != '\t' && *lp != '\n' && *lp != '\r' && *lp != ',') {
		errno = 1;
		return (0);
	}
	return (c);
}

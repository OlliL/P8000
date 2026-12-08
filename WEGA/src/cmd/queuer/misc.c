#ifdef NQXQ
/* the get of 11/18/83 in nq and xq */
static char sccsid[] = "@[$]misc.c\t2.4  11/18/83 16:25:10 - 87wega3.2";
#else
static char sccsid[] = "@[$]misc.c\t2.4  09/12/83 22:21:46 - 87wega3.2";
#endif

/*
 * misc.c: the active configuration file (openacf, closeacf), a destination "class:device" (parsedest, finddest),
 * abbreviations (abbrev), the scan of the request directory (findreq, countreq), a bad request file moved aside
 * (movebad), a sleep that an interrupt ends (qsleep). No source is known: written from the binary.
 */

#include <signal.h>
#include <setret.h>
#include <sys/types.h>
#include <sys/dir.h>
#include "queuer.h"

extern int errno;

int acffd = -1;

char *strcpy(), *strcat();
long lseek();
int (*signal())();

openacf()
{
	int fd;

	if (acffd == -1 && (acffd = open(ACF, 2)) == -1)
		return (-1);
	if (acffd != 6) {
		fd = dup2(acffd, 6);
		close(acffd);
		acffd = fd;
	}
	return (0);
}

closeacf()
{
	if (acffd != -1) {
		close(acffd);
		acffd = -1;
	}
}

parsedest(s, rq)
char *s;
struct request *rq;
{
	char *p;
	int n;

	if (s == 0) {
		rq->rq_cls[0] = 0;
		errno = 1;
		return (-1);
	}
	p = rq->rq_cls;
	while (*s == ' ' || *s == '\t' || *s == '\n' || *s == '\r')
		s++;
	for (n = 0; *s; s++, p++, n++) {
		if (*s == ':' || n >= 9)
			break;
		*p = *s;
	}
	if (n == 9) {
		rq->rq_cls[0] = 0;
		errno = 1;
		return (-1);
	}
	*p = 0;
	if (*s == 0) {
		rq->rq_dev[0] = 0;
		return (0);
	}
	if (*s++ != ':')
		return (0);
	p = rq->rq_dev;
	for (n = 0; *s; s++, p++, n++) {
		if (*s == ' ' || *s == '\t' || *s == '\n' || *s == '\r' || n >= 9)
			break;
		*p = *s;
	}
	if (n == 9) {
		rq->rq_dev[0] = 0;
		errno = 2;
		return (-1);
	}
	*p = 0;
	return (0);
}

finddest(hp, rq)
struct acfhdr *hp;
struct request *rq;
{
	struct class *cp;
	struct device *dp;
	int nf;

	cp = hp->h_class.p;
	if (rq->rq_cls[0]) {
		for (nf = 1; cp && nf; )
			if (strcmp(cp->c_name, rq->rq_cls) == 0)
				nf = 0;
			else
				cp = cp->c_next.p;
		if (nf) {
			errno = 1;
			return (-1);
		}
		if (*(int *)cp->c_sp == 3) {
			errno = 2;
			return (-1);
		}
	} else
		strcpy(rq->rq_cls, cp->c_name);
	if (rq->rq_dev[0]) {
		dp = cp->c_dev.p;
		for (nf = 1; dp && nf; )
			if (strcmp(dp->d_name, rq->rq_dev) == 0)
				nf = 0;
			else
				dp = dp->d_next.p;
		if (nf) {
			errno = 3;
			return (-1);
		}
	}
	return (0);
}

abbrev(a, b, min)
char *a, *b;
int min;
{
	int n;

	n = 0;
	for (n = 0; *a; a++, b++, n++) {
		if (*b == 0)
			break;
		if (*a != *b)
			break;
	}
	if (*a == 0 && *b == 0)
		return (0);
	if (*a)
		return (-1);
	if (n < min)
		return (-1);
	return (0);
}

static int *sfdp;
static int sseq;
static int *scount;
static int *smax;
static long *soffp;
static char *sname;
static char *sdir;
static struct request srq;
struct request *scan();

struct request *
findreq(seq, fdp, offp, name, dir)
int seq;
int *fdp;
long *offp;
char *name, *dir;
{
	sseq = seq;
	soffp = offp;
	sfdp = fdp;
	sname = name;
	sdir = dir;
	return (scan());
}

countreq(max, count)
int *max, *count;
{
	sseq = 0;
	scount = count;
	smax = max;
	scan();
}

struct request *
scan()
{
	int dfd, fd;
	struct direct dbuf;
	long off;
	int n, cnt, max;
	char path[130];

	cnt = max = 0;
	if ((dfd = open(REQDIR, 0)) == -1)
		qlog(54, "cannot open request directory", FATAL);
	strcpy(sdir, REQDIR);
	lseek(dfd, 0L, 0);
	if ((n = read(dfd, &dbuf, sizeof(dbuf))) != sizeof(dbuf) && n != 0)
		qlog(55, "error reading the request directory", FATAL);
	while (n) {
		if (dbuf.d_ino && dbuf.d_name[0] == 'R') {
			strcpy(path, REQDIR);
			strcat(path, dbuf.d_name);
			strcpy(sname, dbuf.d_name);
			if ((fd = open(path, 2)) == -1) {
				qlog(56, "trying to open a req file", WARN);
				movebad(dbuf.d_name, REQDIR);
			}
			lseek(fd, 0L, 0);
			if (read(fd, &off, 4) != 4) {
				qlog(57, "trouble reading first off_t in a reqfl", WARN);
				movebad(dbuf.d_name, REQDIR);
			}
			while (off) {
				lseek(fd, off, 0);
				if (read(fd, &srq, sizeof(srq)) != sizeof(srq)) {
					qlog(58, "error while reading req in reqfl", WARN);
					movebad(dbuf.d_name, REQDIR);
				}
				cnt++;
				if (sseq) {
					if (srq.rq_seq == sseq) {
						*sfdp = fd;
						*soffp = off;
						return (&srq);
					}
				}
				if (max < srq.rq_seq)
					max = srq.rq_seq;
				off = srq.rq_next;
			}
			close(fd);
		}
		if ((n = read(dfd, &dbuf, sizeof(dbuf))) != sizeof(dbuf) && n != 0)
			qlog(59, "error reading the request directory", FATAL);
	}
	*scount = cnt;
	*smax = max;
	return (0);
}

movebad(name, dir)
char *name, *dir;
{
	char bad[130], new[130];

	strcpy(bad, dir);
	strcat(bad, name);
	strcpy(new, dir);
	strcat(new, "B");
	strcat(new, name);
	if (link(bad, new) == -1)
		qlog(131, "error linking out a bad file", WARN);
	if (unlink(bad) == -1)
		qlog(132, "error unlinking a bad file", WARN);
}

static ret_buf senv;

qsleep(n)
int n;
{
	int (*osig)();
	int wakeup();

	osig = 0;
	if (n) {
		alarm(1000);
		if (setret(senv) == 0) {
			osig = signal(SIGALRM, wakeup);
			alarm(n);
			pause();
			alarm(0);
		}
		signal(SIGALRM, osig);
	}
}

static
wakeup()
{
	longret(senv, 1);
}

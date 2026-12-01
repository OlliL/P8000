static char sccsid[] = "@[$]acfdigest.c\t2.3  09/12/83 22:09:34 - 87wega3.2";

/*
 * acfdigest.c: the active configuration file in memory (digest, freeacf), the sequence number of the requests and the
 * pid of the running dqueuer (seqno, getlkpid, signalq). Errors are returned in errno. No source is known: written from
 * the binary.
 */

#include <signal.h>
#include <setret.h>
#include <sys/lockblk.h>
#include "queuer.h"

extern int errno;
extern int acffd;

static int (*osigill)();
static int (*osigsegv)();
static ret_buf acfenv;

char *malloc();
long lseek();
int (*signal())();
int catch();

struct acfhdr *
digest(running)
int running;
{
	struct acfhdr *hp;
	struct class *cp;
	struct class **cpp;
	struct device *dp;
	struct device **dpp;
	long coff, doff;
	int fd;

	if (setret(acfenv)) {
		errno = 6;
		goto out;
	}
	osigill = signal(SIGILL, catch);
	osigsegv = signal(SIGSEGV, catch);
	if (openacf() == -1) {
		errno = 5;
		goto out;
	}
	if ((hp = (struct acfhdr *)malloc(sizeof(struct acfhdr))) == 0) {
		errno = 1;
		goto out;
	}
	lseek(acffd, 0L, 0);
	if (read(acffd, hp, sizeof(struct acfhdr)) != sizeof(struct acfhdr)) {
		errno = 3;
		goto out;
	}
	if (hp->h_magic != AMAGIC) {
		errno = 3;
		goto out;
	}
	if (running == 0 && hp->h_pid == 0) {
		errno = 2;
		goto out;
	}
	coff = hp->h_class.off;
	cpp = &hp->h_class.p;
	while (coff) {
		if ((cp = (struct class *)malloc(sizeof(struct class))) == 0) {
			errno = 1;
			goto out;
		}
		*cpp = cp;
		cpp = &cp->c_next.p;
		lseek(acffd, coff, 0);
		if (read(acffd, cp, sizeof(struct class)) != sizeof(struct class)) {
			errno = 3;
			goto out;
		}
		if ((fd = open(cp->c_stat, 0)) == -1)
			cp->c_sp = 0;
		else {
			if ((cp->c_sp = malloc(6)) == 0) {
				errno = 1;
				goto out;
			}
			if (read(fd, cp->c_sp, 6) != 6) {
				close(fd);
				errno = 4;
				goto out;
			}
			close(fd);
		}
		doff = cp->c_dev.off;
		dpp = &cp->c_dev.p;
		while (doff) {
			if ((dp = (struct device *)malloc(sizeof(struct device))) == 0) {
				errno = 1;
				goto out;
			}
			*dpp = dp;
			dpp = &dp->d_next.p;
			lseek(acffd, doff, 0);
			if (read(acffd, dp, sizeof(struct device)) != sizeof(struct device)) {
				errno = 3;
				goto out;
			}
			if ((fd = open(dp->d_stat, 0)) == -1)
				dp->d_sp = 0;
			else {
				if ((dp->d_sp = (struct devstat *)malloc(sizeof(struct devstat))) == 0) {
					errno = 1;
					goto out;
				}
				if (read(fd, dp->d_sp, sizeof(struct devstat)) != sizeof(struct devstat)) {
					close(fd);
					errno = 4;
					goto out;
				}
				close(fd);
			}
			doff = dp->d_next.off;
		}
		coff = cp->c_next.off;
	}
	signal(SIGILL, osigill);
	signal(SIGSEGV, osigsegv);
	return (hp);
out:
	signal(SIGILL, osigill);
	signal(SIGSEGV, osigsegv);
	return (0);
}

freeacf(hp)
struct acfhdr *hp;
{
	struct class *cp, *ncp;
	struct device *dp, *ndp;
	struct class *op, *nop;

	cp = hp->h_class.p;
	op = hp->h_other.p;
	free((char *)hp);
	for (; cp; cp = ncp) {
		for (dp = cp->c_dev.p; dp; dp = ndp) {
			ndp = dp->d_next.p;
			free(dp);
		}
		ncp = cp->c_next.p;
		free(cp);
	}
	for (; op; op = nop) {
		nop = op->c_next.p;
		free(op);
	}
}

catch()
{
	signal(SIGILL, osigill);
	signal(SIGSEGV, osigsegv);
	longret(acfenv, 1);
}

seqno(n)
int n;
{
	struct acfhdr h;
	struct lockblk lk;

	if (openacf()) {
		errno = 1;
		return (-1);
	}
	lk.lklen = 2L;
	lk.lkoff = (long)OFF(h, h_seq);
	lk.lkwhnce = 0;
	if (lkdata(acffd, LKEXCLUSIVE | LKEXP, &lk) == -1L) {
		errno = 2;
		return (-1);
	}
	lk.lklen = 2L;
	lk.lkoff = (long)OFF(h, h_count);
	lk.lkwhnce = 0;
	if (lkdata(acffd, LKEXCLUSIVE | LKEXP, &lk) == -1L) {
		errno = 2;
		return (-1);
	}
	lseek(acffd, (long)OFF(h, h_seq), 0);
	if (read(acffd, &h.h_seq, 2) != 2) {
		errno = 2;
		return (-1);
	}
	lseek(acffd, (long)OFF(h, h_count), 0);
	if (read(acffd, &h.h_count, 2) != 2) {
		errno = 2;
		return (-1);
	}
	h.h_seq += n == 1 ? 1 : 0;
	h.h_count += n;
	if (h.h_count <= 0)
		countreq(&h.h_seq, &h.h_count);
	lseek(acffd, (long)OFF(h, h_seq), 0);
	if (write(acffd, &h.h_seq, 2) != 2) {
		errno = 2;
		return (-1);
	}
	lseek(acffd, (long)OFF(h, h_count), 0);
	if (write(acffd, &h.h_count, 2) != 2) {
		errno = 2;
		return (-1);
	}
	lk.lklen = 2L;
	lk.lkoff = (long)OFF(h, h_count);
	lk.lkwhnce = 0;
	unlk(acffd, LKEXP, &lk);
	lk.lklen = 2L;
	lk.lkoff = (long)OFF(h, h_seq);
	lk.lkwhnce = 0;
	unlk(acffd, LKEXP, &lk);
	return (h.h_seq);
}

getlkpid(fd, off, lkoff)
int fd;
long off, lkoff;
{
	int pid, n;
	struct lockblk lk, lk2;
	int ret;

	lk2.lklen = 2L;
	lk2.lkoff = lkoff;
	lk2.lkwhnce = 0;
	if (lkdata(fd, LKEXCLUSIVE | LKEXP, &lk2) == -1L) {
		errno = 1;
		return (0);
	}
	ret = 0;
	lk.lklen = 2L;
	lk.lkoff = off;
	lk.lkwhnce = 0;
	if (lkdata(fd, LKEXCLUSIVE | LKNOBLOCK | LKEXP, &lk) == -1L) {
		if (errno != 13)
			ret = 2;
		else {
			lseek(fd, off, 0);
			if (read(fd, &pid, 2) != 2)
				ret = 3;
			else if (pid == 0)
				ret = 5;
		}
	} else {
		unlk(fd, LKEXP, &lk);
		ret = 6;
	}
	unlk(fd, LKEXP, &lk2);
	if (errno = ret)
		return (0);
	return (pid);
}

signalq(hp)
struct acfhdr *hp;
{
	struct acfhdr h;

	if (openacf()) {
		errno = 1;
		return (-1);
	}
	if (hp->h_pid = getlkpid(acffd, (long)OFF(h, h_pid), (long)OFF(h, h_lock))) {
		if (kill(hp->h_pid, SIGEMT)) {
			errno = 4;
			return (-1);
		}
		errno = 0;
	}
	if (errno)
		return (-1);
	return (0);
}

#ifdef NQXQ
/* the get of 11/18/83 in nq and xq */
static char sccsid[] = "@[$]acfdigest.c\t2.3  11/18/83 16:20:51 - 87wega3.2";
#else
static char sccsid[] = "@[$]acfdigest.c\t2.3  09/12/83 22:09:34 - 87wega3.2";
#endif

/*
 * acfdigest.c: the active configuration file in memory (digest, freeacf). No source is known: written from the binary.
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
				if ((dp->d_sp = (struct Dstat *)malloc(sizeof(struct Dstat))) == 0) {
					errno = 1;
					goto out;
				}
				if (read(fd, dp->d_sp, sizeof(struct Dstat)) != sizeof(struct Dstat)) {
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

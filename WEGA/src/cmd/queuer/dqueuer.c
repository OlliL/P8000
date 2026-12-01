static char sccsid[] = "@[$]dqueuer.c\t2.6  09/12/83 22:01:02 - 87wega3.2";

/*
 * dqueuer.c: the spooler daemon. It reads the configuration file into the active configuration file, keeps the pid
 * in it, and dispatches the requests nq and xq leave in the request directory to the backend of a free device
 * (two forks, so that the backend is not a child of dqueuer). No source is known: written from the binary.
 */

#include <stdio.h>
#include <signal.h>
#include <sys/types.h>
#include <sys/dir.h>
#include "queuer.h"

extern int errno;
extern int acffd;
extern int logfd;

static char *prog;
static int again = 1;
static struct request best;
static int bestfd;
static char bestname[66];
static char bestdir[66];
static long bestoff;
static int maxseq;
static int count;
static int sleeptime;
static FILE *cfp;
static struct acfhdr *acf;

char *strcpy(), *strcat(), *getlogin(), *mktemp();
long lseek(), time();
int (*signal())();
FILE *fopen();
struct acfhdr *digest(), *reparse();
int term(), reparsesig(), emt();

main(argc, argv)
int argc;
char **argv;
{
	int kflag, rflag, nflag;
	char name[66];
	struct acfhdr h;
	struct class *c;
	struct device *d;
	struct Dstat ds;
	int fd;
	char *login;
	char buf[150];
	int pid;

	umask(0);
	prog = *argv++;
	if (--argc > 1) {
		fprintf(stderr, "%s: usage: %s [-nrk]\n", prog, prog);
		exit(-1);
	}
	kflag = rflag = nflag = 0;
	if (argc) {
		if (**argv != '-') {
			fprintf(stderr, "%s: '-' expected: %s\n", prog, *argv);
			exit(-1);
		}
		(*argv)++;
		if ((*argv)[1]) {
			fprintf(stderr, "%s: invalid option: %s\n", prog, *argv);
			exit(-1);
		}
		switch (**argv) {
		case 'r':
			rflag++;
			break;
		case 'n':
			nflag++;
			break;
		case 'k':
			kflag++;
			break;
		default:
			fprintf(stderr, "%s: invalid option: %c\n", prog, **argv);
			exit(-1);
		}
	}
	if (nflag) {
		strcpy(name, "/tmp/DQXXXXXX");
		mktemp(name);
		acffd = creat(name, 0600);
		if (acffd == -1) {
			fprintf(stderr, "%s: cannot create temporary file: %s\n", prog, name);
			exit(-1);
		}
		close(acffd);
		acffd = open(name, 2);
		if (unlink(name)) {
			fprintf(stderr, "%s: cannot remove temp config file: %s\n", prog, name);
			exit(-1);
		}
		cfp = fopen("/usr/spool/queuer/config", "r");
		if (cfp == 0) {
			fprintf(stderr, "%s: cannont open configuration file: %s\n", prog, "/usr/spool/queuer/config");
			exit(-1);
		}
		if (parse(cfp, prog, 0, 0, 1)) {
			fprintf(stderr, "%s: error while parsing. Cannot continue\n", prog);
			exit(-1);
		}
		summary(0, prog);
		exit(0);
	}
	if (openacf())
		nflag = 1;
	else {
		h.h_pid = getlkpid(acffd, (long)OFF(h, h_pid), (long)OFF(h, h_lock));
		if (h.h_pid == 0)
			nflag = errno;
		else
			nflag = 0;
	}
	if (kflag) {
		if (nflag) {
			fprintf(stderr, "%s: cannot find dqueuer\n", prog);
			exit(-1);
		} else {
			login = getlogin();
			sprintf(buf, "dqueuer shutdown requested by %s", login ? login : "an intruder");
			qlog(177, buf, 2);
			if (kill(h.h_pid, 15)) {
				fprintf(stderr, "%s: cannot signal dqueuer\n", prog);
				exit(-1);
			} else
				exit(0);
		}
	}
	if (nflag == 0 || nflag == 5) {
		if (rflag && h.h_pid) {
			if (kill(h.h_pid, 10) == 0)
				return;
			fprintf(stderr, "%s: unable to signal dqueuer at pid %d\n", prog, h.h_pid);
			exit(-1);
			return;
		}
		if (h.h_pid)
			return;
		fprintf(stderr, "%s: cannot determine pid of active dqueuer\n", prog);
		exit(-1);
		return;
	}
	pid = fork();
	if (pid) {
		if (pid == -1)
			fprintf(stderr, "cannot execute main fork");
		exit(0);
	}
	fclose(stdin);
	fclose(stdout);
	fclose(stderr);
	logfd = -1;
	if (chdir("/usr/spool/queuer") == -1)
		qlog(684, "unable to do chdir", 0);
	qlog(26, "dqueuer started", 2);
	acf = digest(1);
	if (acf == 0)
		rflag++;
	else
		countreq(&maxseq, &count);
	signal(1, 1);
	signal(2, 1);
	signal(3, 1);
	signal(14, 1);
	if (rflag)
		acf = reparse(acf);
	else
		setpid(acffd, (long)OFF(h, h_pid), prog, "active config file");
	for (c = acf->h_class.p; c; c = c->c_next.p) {
		for (d = c->c_dev.p; d; d = d->d_next.p) {
			fd = open(d->d_stat, 2);
			if (fd == -1)
				continue;
			lseek(fd, 0L, 0);
			if (read(fd, &ds, sizeof(ds)) == sizeof(ds)) {
				if (ds.Dstatus == 2)
					ds.Dstatus = 6;
				ds.retrys = 0;
				lseek(fd, 0L, 0);
				write(fd, &ds, sizeof(ds));
			}
			close(fd);
		}
	}
	signal(15, term);
	signal(10, reparsesig);
	signal(7, emt);
	for (;;) {
		again = 0;
		sched();
		if (again)
			continue;
		if (sleeptime) {
			qsleep(sleeptime);
			sleeptime = 0;
			continue;
		}
		pause();
	}
}

sched()
{
	int dirfd, fd;
	struct class *c;
	struct device *d;
	struct cstat cs;
	struct Dstat ds;
	char buf[150];

	dirfd = open("/usr/spool/queuer/requestdir/", 0);
	if (dirfd == -1)
		qlog(28, "cannot open request directory", 0);
	for (c = acf->h_class.p; c; ) {
		fd = open(c->c_stat, 0);
		if (fd == -1) {
			c = c->c_next.p;
			continue;
		}
		if (read(fd, &cs, sizeof(cs)) != sizeof(cs)) {
			c = c->c_next.p;
			close(fd);
			continue;
		}
		close(fd);
		if (cs.cs_state != 6) {
			c = c->c_next.p;
			continue;
		}
		for (d = c->c_dev.p; d; ) {
			fd = open(d->d_stat, 2);
			if (fd == -1) {
				d = d->d_next.p;
				continue;
			}
			if (read(fd, &ds, sizeof(ds)) != sizeof(ds)) {
				d = d->d_next.p;
				close(fd);
				continue;
			} else if (ds.Dstatus != 6 && ds.Dstatus != 2 && ds.Dstatus != 5) {
				d = d->d_next.p;
				close(fd);
				continue;
			} else if (getlkpid(fd, (long)OFF(ds, Dpid.pide), (long)OFF(ds, Dpid.accesse))) {
				d = d->d_next.p;
				close(fd);
				continue;
			}
			if (ds.Dstatus == 5) {
				if (ds.last_dispatched - time(0) > 10) {
					if (ds.retrys >= 2) {
						if (setstat(fd, 3, 0, 0L))
							qlog(30, "cannot set a device down", 1);
						sprintf(buf, "dqueuer: %s placed out of service (timed out)", d->d_name);
						qlog(31, buf, 1);
						close(fd);
						d = d->d_next.p;
						continue;
					}
				} else {
					close(fd);
					d = d->d_next.p;
					sleeptime = 60;
					continue;
				}
			}
			dispatch(dirfd, c, d, fd, &cs, &ds);
			close(fd);
			d = d->d_next.p;
		}
		c = c->c_next.p;
	}
	close(dirfd);
}

dispatch(dirfd, c, d, fd, cs, ds)
int dirfd, fd;
struct class *c;
struct device *d;
struct cstat *cs;
struct Dstat *ds;
{
	int reqfd;
	struct request req;
	struct direct de;
	long off;
	int n, found;
	char path[130];
	int pid;

	lseek(dirfd, 0L, 0);
	n = read(dirfd, &de, sizeof(de));
	if (n != sizeof(de) && n != 0)
		qlog(32, "error reading the request directory", 0);
	best.rq_seq = -1;
	bestfd = -1;
	while (n) {
		if (de.d_ino && de.d_name[0] == 'R') {
			strcpy(path, "/usr/spool/queuer/requestdir/");
			strcat(path, de.d_name);
			reqfd = open(path, 2);
			if (reqfd == -1) {
				movebad(de.d_name, "/usr/spool/queuer/requestdir/");
				qlog(33, "error while trying to open a req file", 1);
				n = read(dirfd, &de, sizeof(de));
				if (n != sizeof(de) && n != 0)
					qlog(34, "error reading the request directory", 0);
				continue;
			}
			if (lock(reqfd, 0L, 4L, 0)) {
				again = 1;
				close(reqfd);
				n = read(dirfd, &de, sizeof(de));
				if (n != sizeof(de) && n != 0)
					qlog(34, "error reading the request directory", 0);
				continue;
			}
			lseek(reqfd, 0L, 0);
			if (read(reqfd, &off, 4) != 4) {
				movebad(de.d_name, "/usr/spool/queuer/requestdir/");
				qlog(35, "error first off_t in a reqfl ... moving", 1);
				close(reqfd);
				n = read(dirfd, &de, sizeof(de));
				if (n != sizeof(de) && n != 0)
					qlog(34, "error reading the request directory", 0);
				continue;
			}
			while (off) {
				lseek(reqfd, off, 0);
				if (read(reqfd, &req, sizeof(req)) != sizeof(req)) {
					movebad(de.d_name, "/usr/spool/queuer/requestdir/");
					qlog(36, "error req in a reqfl ... moving", 1);
					off = 0;
					continue;
				}
				/* the request is not locked; next: the step, also of a request taken as the best (the forms of the
				   original: goto next and the empty else, see compare/dqueuer/findings.json) */
				if (getlkpid(reqfd, off + (long)OFF(req, rq_pid), off + (long)OFF(req, rq_lock))) {
next:
					off = req.rq_next;
					continue;
				}
				if (req.rq_state == 5 && req.rq_dsptime - time(0) > 10) {
					req.rq_state = 6;
					lseek(reqfd, off + (long)OFF(req, rq_state), 0);
					if (write(reqfd, &req.rq_state, 2) != 2)
						qlog(38, "error while write/undispching", 1);
				}
				if (req.rq_state == 6 && strcmp(c->c_name, req.rq_cls) == 0 &&
				    req.rq_prio <= cs->cs_prio && !req.rq_b2 &&
				    strcmp(ds->Dform, req.rq_form) == 0 &&
				    (req.rq_dev[0] == 0 || strcmp(d->d_name, req.rq_dev) == 0)) {
					found = 0;
					if (best.rq_seq == -1 || req.rq_prio < best.rq_prio)
						found++;
					else if (req.rq_prio == best.rq_prio) {
						if (cs->cs_select == 0) {
							if (req.rq_x14c < best.rq_x14c)
								found++;
						} else {
							if (req.rq_x146 < best.rq_x146)
								found++;
						}
					} else
						;
					if (found) {
						if (bestfd != reqfd) {
							if (bestfd != -1)
								close(bestfd);
							bestfd = reqfd;
							strcpy(bestname, de.d_name);
							strcpy(bestdir, "/usr/spool/queuer/requestdir/");
						}
						bestoff = off;
						strcpy(best.rq_user, req.rq_user);
						strcpy(best.rq_x0d, req.rq_x0d);
						best.rq_x16 = req.rq_x16;
						best.rq_x18 = req.rq_x18;
						strcpy(best.rq_cls, req.rq_cls);
						strcpy(best.rq_dev, req.rq_dev);
						best.rq_b0 = req.rq_b0;
						best.rq_b1 = req.rq_b1;
						best.rq_b2 = req.rq_b2;
						best.rq_b3 = req.rq_b3;
						best.rq_b4 = req.rq_b4;
						best.rq_b5 = req.rq_b5;
						best.rq_seq = req.rq_seq;
						best.rq_prio = req.rq_prio;
						strcpy(best.rq_x32, req.rq_x32);
						strcpy(best.rq_x73, req.rq_x73);
						strcpy(best.rq_xb4, req.rq_xb4);
						strcpy(best.rq_form, req.rq_form);
						strcpy(best.rq_x191, req.rq_x191);
						strcpy(best.rq_x150, req.rq_x150);
						best.rq_state = req.rq_state;
						best.rq_x146 = req.rq_x146;
						best.rq_x14a = req.rq_x14a;
						best.rq_x14c = req.rq_x14c;
						best.rq_next = req.rq_next;
						goto next;
					}
				}
				off = req.rq_next;
			}
			if (reqfd != bestfd)
				close(reqfd);
		}
		n = read(dirfd, &de, sizeof(de));
		if (n == sizeof(de) || n == 0)
			continue;
		qlog(37, "error reading the request directory", 0);
	}
	if (bestfd == -1)
		return;
	best.rq_dsptime = time(0);
	lseek(bestfd, bestoff + (long)OFF(best, rq_dsptime), 0);
	if (write(bestfd, &best.rq_dsptime, 4) != 4)
		qlog(130, "error while write/dsptime", 1);
	best.rq_state = 5;
	lseek(bestfd, bestoff + (long)OFF(best, rq_state), 0);
	if (write(bestfd, &best.rq_state, 2) != 2)
		qlog(38, "error while write/dispching", 1);
	unlock(bestfd, 0L, 4L);
	if (ds->Dstatus == 2)
		sleeptime = 60;
	setstat(fd, 5, ++ds->retrys, 0L);
	pid = fork();
	if (pid == 0) {
		pid = fork();
		if (pid == 0)
			backmgr(acf, fd, bestfd, bestoff, bestname, bestdir, d, &best);
		if (pid == -1)
			qlog(677, "second fork in double fork failed", 0);
		exit(0);
	} else if (pid == -1)
		qlog(676, "first fork in double fork failed", 0);
	else
		while (wait(0) != -1)
			;
	close(bestfd);
}

struct acfhdr *
reparse(old)
struct acfhdr *old;
{
	struct acfhdr h;
	struct acfhdr *r;
	char buf[150];

	closeacf();
	if (old)
		freeacf(old);
	acffd = creat("/usr/spool/queuer/activeconfig", 0600);
	if (acffd == -1) {
		sprintf(buf, "%s: cannot create active config file: %s", prog, "/usr/spool/queuer/activeconfig");
		qlog(39, buf, 0);
	}
	closeacf();
	acffd = open("/usr/spool/queuer/activeconfig", 2);
	cfp = fopen("/usr/spool/queuer/config", "r");
	if (cfp == 0) {
		if (unlink("/usr/spool/queuer/activeconfig"))
			qlog(40, "cannot remove active config file", 2);
		sprintf(buf, "%s: cannot open configuration file: %s", prog, "/usr/spool/queuer/config");
		qlog(41, buf, 0);
	}
	countreq(&maxseq, &count);
	if (parse(cfp, prog, maxseq, count, 2)) {
		if (unlink("/usr/spool/queuer/activeconfig"))
			qlog(42, "cannot remove active config file", 2);
		sprintf(buf, "%s: error while parsing. Cannot continue", prog);
		qlog(43, buf, 0);
	}
	fclose(cfp);
	setpid(acffd, (long)OFF(h, h_pid), prog, "active config file(reparse)");
	r = digest(1);
	if (r == 0) {
		sprintf(buf, "dqueuer: configuration parse verification failed: %d", errno);
		qlog(44, buf, 0);
	}
	qlog(45, "dqueuer: configuration file parsed", 2);
	return (r);
}

term()
{
	qlog(27, "dqueuer shutdown", 2);
	exit(0);
}

reparsesig()
{
	signal(10, reparsesig);
	acf = reparse(acf);
}

static
catchsegv()
{
	qlog(765, "dqueuer incorrectly received SIGSEGV", 0);
}

static
catchtrap()
{
	qlog(765, "dqueuer incorrectly received SIGTRAP", 0);
}

static
catchiot()
{
	qlog(765, "dqueuer incorrectly received SIGIOT", 0);
}

static
catchfpe()
{
	qlog(765, "dqueuer incorrectly received SIGFPE", 0);
}

static
catchemt()
{
	qlog(765, "dqueuer incorrectly received SIGEMT", 0);
}

static
catchbus()
{
	qlog(765, "dqueuer incorrectly received SIGBUS", 0);
}

static
catchill()
{
	qlog(765, "dqueuer incorrectly received SIGILL", 0);
}

static
catchsys()
{
	qlog(765, "dqueuer incorrectly received SIGSYS", 0);
}

static
catchpipe()
{
	qlog(765, "dqueuer incorrectly received SIGPIPE", 0);
}

emt()
{
	again = 1;
	signal(7, emt);
}

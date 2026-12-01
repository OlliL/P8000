static char sccsid[] = "@[$]backmgr.c\t2.5  09/12/83 22:21:36 - 87wega3.2";

/*
 * backmgr.c: what the grandchild of dqueuer does for one request: it takes over the device (the pid in the request
 * file and in the status file of the device), starts the backend of the device with the request as arguments, waits
 * for it, frees the device, removes the request and mails the user. No source is known: written from the binary.
 */

#include <stdio.h>
#include <signal.h>
#include <setret.h>
#include <sys/types.h>
#include "queuer.h"

extern int errno;
extern int acffd;

static int cpid;
static ret_buf env;
static long boff;
static char *bname;
static char *bdir;
static struct request *breq;

char *ctime(), *getpwnam(), *strcpy(), *strcat();
long lseek(), time();
int (*signal())();
FILE *popen();
int term(), cancel(), sigfpe(), sigtrap();

backmgr(acf, fd, bestfd, off, name, dir, d, rp)
struct acfhdr *acf;
int fd, bestfd;
long off;
char *name, *dir;
struct device *d;
struct request *rp;
{
	int devfd, infd;
	char *argv[50];
	char *p, *q;
	char buf[150];
	int i, status, more;
	struct devstat ds;
	struct request req;

	boff = off;
	bname = name;
	bdir = dir;
	breq = rp;
	signal(8, 1);
	signal(5, 1);
	signal(4, 1);
	signal(15, term);
	setpid(bestfd, (long)OFF(req, rq_pid) + boff, d->d_back, "request file");
	if (getstat(fd, &ds))
		qlog(123, "cant get status of device", 0);
	if (setstat(fd, 6, 0, time(0)))
		qlog(4, "can't grab a device", 1);
	setpid(fd, (long)OFF(ds, ds_pid), d->d_back, "device status file");
	lseek(fd, (long)OFF(ds, ds_x2), 0);
	write(fd, &breq->rq_x16, 2);
	breq->rq_state = 6;
	lseek(bestfd, (long)OFF(req, rq_state) + boff, 0);
	if (write(bestfd, &breq->rq_state, 2) != 2)
		qlog(0, "cannot change status of file after pid set", 1);
	lseek(fd, (long)OFF(ds, ds_reqno), 0);
	if (write(fd, &breq->rq_seq, 2) != 2)
		qlog(1, "cannot set reqno in device stat file", 1);
	ds.ds_percentd = -1;
	ds.ds_pgsdone = -1;
	lseek(fd, (long)OFF(ds, ds_pgsdone), 0);
	if (write(fd, &ds.ds_pgsdone, 2) != 2)
		qlog(2, "cannot set pgsdone in device stat file", 1);
	lseek(fd, (long)OFF(ds, ds_percentd), 0);
	if (write(fd, &ds.ds_percentd, 2) != 2)
		qlog(3, "cannot set percentd in device stat file", 1);
	chdir(breq->rq_xb4);
	if (bestfd == 2) {
		bestfd = dup(bestfd);
		if (bestfd == -1)
			qlog(6, "cannot duplicate rf", 0);
	}
	if (fd != 2) {
		if (dup2(fd, 2) == -1)
			qlog(7, "cannot duplicate status fd", 0);
		close(fd);
	}
	if (bestfd != 5) {
		if (dup2(bestfd, 5) == -1)
			qlog(8, "cannot duplicate REQFD fd", 0);
		close(bestfd);
	}
	devfd = open(d->d_dev, 1);
	if (devfd == -1) {
		if (ds.ds_count > 2) {
			setstat(2, 2, 0, 0L);
			exit(0);
		} else if (ds.ds_count == 2) {
			sprintf(buf, "can't open special file: %s errno = %d", d->d_dev, errno);
			qlog(10, buf, 1);
			setstat(2, 2, 0, 0L);
			sprintf(buf, "device offline: %s", d->d_dev);
			qlog(124, buf, 1);
		} else {
			sprintf(buf, "can't open special file: %s errno = %d", d->d_dev, errno);
			qlog(10, buf, 1);
			setstat(2, 6, 0, 0L);
		}
		close(5);
		close(2);
		close(devfd);
		if (signalq(acf)) {
			sprintf(buf, "unable to activate dqueuer on bad device completion %d", errno);
			qlog(128, buf, 1);
		}
		exit(0);
	}
	if (devfd != 1) {
		if (dup2(devfd, 1) == -1)
			qlog(11, "cannot use fd SFFD", 0);
		close(devfd);
	}
	infd = open(breq->rq_b1 | breq->rq_b2 ? breq->rq_x73 : breq->rq_x32, 0);
	if (infd != -1 && infd != 3) {
		if (dup2(infd, 3) == -1)
			qlog(13, "cannot use fd RFFD", 0);
		close(infd);
	}
	for (i = 0; i < 20; i++)
		if (i && i != 2 && i != 1 && i != 3 && i != 5)
			close(i);
	acffd = -1;
	signal(5, sigtrap);
	signal(8, sigfpe);
	signal(4, cancel);
	i = 0;
	argv[i++] = d->d_back;
	argv[i++] = "-F";
	argv[i++] = breq->rq_x0d;
	argv[i++] = "-f";
	argv[i++] = breq->rq_x32;
	argv[i++] = "-s";
	argv[i++] = ctime(&breq->rq_x14c);
	p = argv[i - 1];
	while (*p++ != '\n')
		;
	p--;
	*p = 0;
	if (breq->rq_x150[0]) {
		argv[i++] = "-d";
		argv[i++] = breq->rq_x150;
	}
	if (breq->rq_x191[0]) {
		argv[i++] = "-t";
		argv[i++] = breq->rq_x191;
	}
	if (infd == -1)
		argv[i++] = "-B";
	p = d->d_opts;
	while (*p == ' ' || *p == '\t' || *p == '\n' || *p == '\r')
		p++;
	while (i <= 50) {
		if (*p == 0)
			break;
		argv[i] = p;
		more = 0;
		for (; *p; p++) {
			if ((*p == ' ' || *p == '\t' || *p == '\n' || *p == '\r') && !more)
				break;
			if (*p == '"')
				if (more)
					more = 0;
				else
					more = 1;
		}
		if (*p) {
			*p = 0;
			more = 1;
		} else
			more = 0;
		q = p = argv[i];
		while (*p) {
			if (*p == '"')
				q--;
			else
				*q = *p;
			q++;
			p++;
		}
		*q = 0;
		if (more)
			p++;
		while (*p == ' ' || *p == '\t' || *p == '\n' || *p == '\r')
			p++;
		i++;
	}
	if (breq->rq_b0)
		argv[i++] = "-b";
	if (breq->rq_x14a != 1) {
		argv[i++] = "-c";
		argv[i] = "       ";
		sprintf(argv[i++], "%d", breq->rq_x14a);
	}
	argv[i++] = 0;
	cpid = fork();
	if (cpid == 0) {
		close(5);
		close(0);
		if (setgid(breq->rq_x18))
			qlog(14, "unable to set group id", 1);
		if (setuid(breq->rq_x16))
			qlog(15, "unable to set user id", 1);
		execv(d->d_back, argv);
	}
	if (cpid == -1)
		qlog(679, "backend fork failed", 0);
	setret(env);
	if (wait(&status) == -1) {
		cpid = 0;
		if (setstat(2, 6, 0, 0L))
			qlog(16, "cant free a device on bad backend", 1);
		sprintf(buf, "wait claims no children: backend %s", d->d_back);
		qlog(17, buf, 0);
	}
	cpid = 0;
	if (status & 0xff) {
		if (setstat(2, 6, 0, 0L))
			qlog(18, "cant free a device on bad backend", 1);
		sprintf(buf, "device backend %s on device %s terminated abnormally %d:%d", d->d_back, d->d_dev,
		    status & 0xff, (int)(char)(status >> 8));
		qlog(19, buf, 0);
	}
	if (breq->rq_b1 | breq->rq_b2)
		if (unlink(breq->rq_x73))
			qlog(22, "cannot remove temp file from /tmp", 1);
	if (breq->rq_b4)
		if (unlink(breq->rq_x32))
			qlog(171, "cannot remove request after print", 1);
	if (breq->rq_b3)
		mailuser(breq, d);
	if (delreq(5, boff, breq->rq_next, bname, bdir))
		qlog(23, "unable to delete request after printing", 1);
	getstat(2, &ds);
	if (ds.ds_count > 2) {
		sprintf(buf, "device online: %s", d->d_dev);
		qlog(168, buf, 2);
	}
	if (setstat(2, 6, -1, 0L))
		qlog(24, "cant free a device when done", 1);
	close(5);
	close(2);
	close(3);
	close(1);
	if (signalq(acf)) {
		sprintf(buf, "unable to activate dqueuer on device completion %d", errno);
		qlog(25, buf, 1);
	}
	exit(0);
}

static
mailuser(rp, d)
struct request *rp;
struct device *d;
{
	FILE *fp;
	char *s;
	char buf[100];
	long t;
	char *tp;

	s = rp->rq_x0d;
	if (rp->rq_x150[0] && getpwnam(rp->rq_x150))
		s = rp->rq_x150;
	strcpy(buf, "/bin/mail");
	strcat(buf, "  ");
	strcat(buf, s);
	fp = popen(buf, "w");
	if (fp == 0) {
		qlog(172, "Can't mail", 1);
		return;
	}
	setbuf(fp, 0);
	t = time(0);
	tp = ctime(&t);
	fprintf(fp, "File printed: %s on device %s:%s : %s\n", rp->rq_x32, rp->rq_cls, d->d_name, tp);
	fprintf(fp, "File was printed by: %s\n", rp->rq_x0d);
	if (pclose(fp))
		qlog(173, "mail status nonzero", 1);
}

static
term()
{
	if (cpid)
		kill(cpid, 15);
	setstat(2, 6, -1, 0L);
	exit(0);
}

static
cancel()
{
	if (cpid)
		kill(cpid, 15);
	setstat(2, 6, -1, 0L);
	if (delreq(5, boff, breq->rq_next, bname, bdir))
		qlog(23, "unable to delete request after printing", 1);
	exit(0);
}

static
sigfpe()
{
	signal(8, sigfpe);
	if (cpid) {
		kill(cpid, 8);
		longret(env, 1);
	} else
		exit(0);
}

static
sigtrap()
{
	signal(5, sigtrap);
	if (cpid) {
		kill(cpid, 5);
		longret(env, 1);
	} else
		exit(0);
}

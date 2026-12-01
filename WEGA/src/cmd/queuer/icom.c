static char sccsid[] = "@[$]icom.c\t2.3  09/12/83 22:16:37 - 87wega3.2";

/*
 * icom.c: what dqueuer, nq and xq share: the locks of the files (lkdata), the log file, the status of a device, the
 * removal of a request from its request file, a list of files to remove. No source is known: written from the binary.
 */

#include <stdio.h>
#include <time.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <sys/lockblk.h>
#include "queuer.h"

struct tm *localtime();
long time(), lseek();
char *malloc(), *strcpy(), *strcat(), *strncpy();

/* write the pid of this process at off of the file fd and lock it */
setpid(fd, off, prog, file)
int fd;
long off;
char *prog, *file;
{
	int pid, n;
	struct lockblk lk;
	char buf[150];

	pid = getpid();
	lseek(fd, off, 0);
	if (write(fd, &pid, 2) != 2) {
		sprintf(buf, "%s: cannot set pid in file %s (fd = %d)", prog, file, fd);
		qlog(46, buf, FATAL);
	}
	lk.lklen = 2L;
	lk.lkoff = off;
	lk.lkwhnce = 0;
	if (lkdata(fd, LKEXP, &lk) == -1L) {
		sprintf(buf, "%s: unable to lock file %s (fd = %d)", prog, file, fd);
		qlog(47, buf, FATAL);
	}
}

lock(fd, off, len, nowait)
int fd;
long off, len;
int nowait;
{
	struct lockblk lk;

	lk.lklen = len;
	lk.lkoff = off;
	lk.lkwhnce = 0;
	if (lkdata(fd, (nowait ? LKBLOCKING : LKNOBLOCK) | LKEXP, &lk) == -1L)
		return (-1);
	return (0);
}

unlock(fd, off, len)
int fd;
long off, len;
{
	struct lockblk lk;

	lk.lklen = len;
	lk.lkoff = off;
	lk.lkwhnce = 0;
	unlk(fd, LKNOBLOCK | LKEXP, &lk);
}

int logfd = -1;
int logopen = 0;

openlog()
{
	struct stat st;

	if (logfd != -2) {
		if (logfd == -1) {
			if (stat(LOGFILE, &st)) {
				logfd = -2;
				return;
			}
			if ((logfd = open(LOGFILE, 2)) == -1)
				exit(-1);
		}
		logopen = 1;
	}
}

qlog(code, msg, sev)
int code;
char *msg;
int sev;
{
	long now;
	struct tm *tm;
	int pid;
	char buf[150];
	struct lockblk lk;
	struct stat st;

	if (logfd == -2)
		return;
	if (logfd == -1) {
		if (stat(LOGFILE, &st)) {
			logfd = -2;
			return;
		}
		if ((logfd = open(LOGFILE, 2)) == -1)
			exit(-1);
	}
	if (logfd != 0 && logopen == 0) {
		dup2(logfd, 0);
		close(logfd);
		logfd = 0;
	}
	now = time(0);
	tm = localtime(&now);
	sprintf(buf, "%02d/%02d/%02d %02d:%02d %d %03d %s ", tm->tm_mon + 1, tm->tm_mday, tm->tm_year, tm->tm_hour,
		tm->tm_min, getpid(), code, msg);
	switch (sev) {
	case FATAL:
		strcat(buf, "(Fatal)\n");
		break;
	case WARN:
		strcat(buf, "(Warning)\n");
		break;
	case INFO:
		strcat(buf, "\n");
		break;
	default:
		strcat(buf, "(Unknown Error)\n");
		break;
	}
	if (isatty(logfd)) {
		if (write(logfd, buf, strlen(buf)) != strlen(buf))
			;
	} else {
		lk.lklen = 0L;
		lk.lkoff = 0L;
		lk.lkwhnce = 0;
		lkdata(logfd, LKEXP, &lk);
		lseek(logfd, 0L, 2);
		if (write(logfd, buf, strlen(buf)) != strlen(buf))
			;
		unlk(logfd, LKNOBLOCK | LKEXP, &lk);
	}
	switch (sev) {
	case FATAL:
		exit(-1);
	case WARN:
	case INFO:
		break;
	}
}

getstat(fd, ds)
int fd;
struct devstat *ds;
{
	lseek(fd, 0L, 0);
	if (read(fd, ds, sizeof(struct devstat)) != sizeof(struct devstat))
		return (-1);
	return (0);
}

setstat(fd, state, count, t)
int fd, state, count;
long t;
{
	struct devstat ds;
	int n;

	if (state) {
		getstat(fd, &ds);
		if ((state & 0400) || ds.ds_state != 3) {
			lseek(fd, (long)OFF(ds, ds_state), 0);
			state &= ~0400;
			if (write(fd, &state, 2) != 2)
				return (-1);
		}
	}
	if (count) {
		n = count == -1 ? 0 : count;
		lseek(fd, (long)OFF(ds, ds_count), 0);
		if (write(fd, &n, 2) != 2)
			return (-1);
	}
	if (t) {
		lseek(fd, (long)OFF(ds, ds_time), 0);
		if (write(fd, &t, 4) != 4)
			return (-1);
	}
	return (0);
}

delreq(fd, at, next, name, dir)
int fd;
long at, next;
char *name, *dir;
{
	long off, prev;
	char path[130];
	struct request rq;

	strcpy(path, dir);
	strcat(path, name);
	if (lock(fd, 0L, 4L, 1))
		return (-1);
	lseek(fd, 0L, 0);
	if (read(fd, &off, 4) != 4) {
		movebad(name, dir);
		qlog(48, "request file is inconsistent during delete", WARN);
	}
	prev = 0L;
	while (at != off) {
		if (off == 0)
			break;
		prev = off;
		lseek(fd, off, 0);
		if (read(fd, &rq, sizeof(rq)) != sizeof(rq)) {
			movebad(name, dir);
			qlog(49, "request file is inconsistent during delete", WARN);
		}
		off = rq.rq_next;
	}
	if (at != off)
		return (-1);
	if (prev) {
		lseek(fd, (long)OFF(rq, rq_next) + prev, 0);
		if (write(fd, &next, 4) != 4) {
			movebad(name, dir);
			qlog(50, "error trying to patch reqf for delete", WARN);
		}
	} else if (next) {
		lseek(fd, 0L, 0);
		if (write(fd, &next, 4) != 4) {
			movebad(name, dir);
			qlog(51, "error trying to patch reqf for delete", WARN);
		}
	} else if (unlink(path))
		qlog(52, "cannot remove an empty request file", WARN);
	unlock(fd, 0L, 4L);
	if (seqno(-1) == -1)
		qlog(53, "unable to decrement sequence number", WARN);
	return (0);
}

addname(name, head)
register char *name;
struct nlist **head;
{
	struct nlist *p;

	if ((p = (struct nlist *)malloc(sizeof(struct nlist))) == 0)
		return (-1);
	strncpy(p->nl_name, name, 65);
	p->nl_next = *head;
	*head = p;
	return (0);
}

rmnames(head)
register struct nlist **head;
{
	while (*head) {
		if (unlink((*head)->nl_name) == 0)
			;
		*head = (*head)->nl_next;
	}
}

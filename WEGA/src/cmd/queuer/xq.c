static char sccsid[] = "@[$]xq.c\t2.1  11/18/83 16:17:44 - 87wega3.2";

/*
 * xq: the requests, queues and devices of the spooler (xq(1)): without options the summary; -d SEQN-list deletes
 * requests, -q queue:dev with -s (state), -D/-U (down, up), -b, -r, -o (super-user) acts on a queue or a device. No
 * source is known: written from the binary (/usr/bin/xq); the names are guessed.
 */

#include <stdio.h>
#include <pwd.h>
#include <signal.h>
#include <sys/types.h>
#include <sys/dir.h>
#include "queuer.h"

/* a sequence number of -d */
struct seq {
	int	s_seq;
	struct seq *s_next;
};

/* a queue:device of -q */
struct qd {
	char	q_que[9];
	char	q_dev[9];
	struct qd *q_next;
};

extern int errno;

static char *prog;
static int done;
static int uid;
static int gid;
static int kflag;
static int oflag;
static int su;
static struct acfhdr *acf;
static int dfd;
static long x68;
static struct qd *qdlist;
static int x6e;
static struct seq *seqlist;
static struct qd **qdtail;
static int x74;
static struct seq **seqtail;

char *strcpy(), *getlogin(), *malloc();
long lseek();
struct passwd *getpwuid();
struct acfhdr *digest();
struct request *findreq();

main(argc, argv)
int argc;
char **argv;
{
	char name[66];
	char *login;
	char user[66];
	int opt;
	int sig;
	int pid;
	int sigq;
	struct passwd *pw;
	struct Dstat ds;
	struct cstat cs;
	struct seq *sp;
	struct request *rqp;
	struct request r;
	int fd;
	long off;
	char rname[65];
	char rdir[65];
	char buf[100];

	prog = *argv++;
	openlog();
	if ((acf = digest(0)) == NULL) {
		switch (errno) {
		case 1:
			sprintf(buf, "%s: unable to read system configuration file", prog);
			break;
		case 2:
			sprintf(buf, "%s: system configuration file unavailable at this time", prog);
			break;
		case 3:
			sprintf(buf, "%s: system configuration file: bad format", prog);
			break;
		case 4:
			sprintf(buf, "%s: system configuration file, status files: bad format", prog);
			break;
		default:
			sprintf(buf, "%s: system configuration file status unknown", prog);
			break;
		}
		fprintf(stderr, "%s\n", buf);
		qlog(60, buf, 0);
	}
	if ((pw = getpwuid(getuid())) == NULL) {
		fprintf(stderr, "%s: unknown user - uid = %d\n", prog, getuid());
		exit(-1);
	}
	uid = pw->pw_uid;
	gid = pw->pw_gid;
	strcpy(name, pw->pw_name);
	login = getlogin();
	strcpy(user, login ? login : name);
	done = 0;
	while (--argc && !done) {
		opt = parseopt(&argv, &argc, acf);
		sigq = 0;
		switch (opt) {

		case 0:
			break;

		case 12:
			done = 1;
			for (sp = seqlist; sp; sp = sp->s_next) {
				if ((rqp = findreq(sp->s_seq, &fd, &off, rname, rdir)) == NULL) {
					fprintf(stderr, "%s: request not found: %d\n", prog, sp->s_seq);
					continue;
				}
				if (getlkpid(fd, off + OFF(r, rq_pid), off + OFF(r, rq_lock))) {
					fprintf(stderr, "%s: request active: %d\n", prog, sp->s_seq);
					continue;
				}
				if (!su)
					if (rqp->rq_x16 != uid) {
						fprintf(stderr, "%s: not your request: %d\n", prog, sp->s_seq);
						continue;
					}
				if (delreq(fd, off, rqp->rq_next, rname, rdir))
					fprintf(stderr, "%s: unable to delete request: %d\n", prog, sp->s_seq);
			}
			break;

		case 1:
		case 6:
		case 7:
			done = 1;
			devstat();
			if ((pid = getlkpid(dfd, (long)OFF(ds, Dpid.pide), (long)OFF(ds, Dpid.accesse))) == 0) {
				fprintf(stderr, "%s: device not active\n", prog, errno);
				exit(-1);
			}
			getstat(dfd, &ds);
			if (!su && ds.Duid != uid) {
				fprintf(stderr, "%s: invalid request\n", prog);
				exit(-1);
			}
			switch (opt) {

			case 7:
				sig = 8;
				break;

			case 1:
				sig = 5;
				break;

			case 6:
				sig = kflag ? 15 : 4;
				if (oflag && setstat(dfd, 3, 0, 0L)) {
					fprintf(stderr, "%s: unable to set device offline\n", prog);
					exit(-1);
				}
				break;
			}
			if (kill(pid, sig)) {
				fprintf(stderr, "%s: signal attempt failed\n", prog);
				exit(-1);
			}
			sigq = 1;
			break;

		case 2:
		case 9:
			done = 1;
			devstat();
			setstat(dfd, opt == 2 ? 3 : 0x106, opt == 2 ? 0 : -1, 0L);
			sigq = 1;
			break;

		case 3:
		case 10:
			done = 1;
			qstat();
			cs.cs_state = opt == 3 ? 3 : 6;
			lseek(dfd, (long)OFF(cs, cs_state), 0);
			write(dfd, (char *)&cs.cs_state, 2);
			sigq = 1;
			break;

		case 4:
			fprintf(stderr, "%s: forms not implemented at this time\n", prog);
			exit(-1);

		default:
			fprintf(stderr, "%s: unknown option: %s\n", prog, *argv);
			exit(-1);
			break;
		}
		if (sigq)
			signalq(acf);
	}
	if (!done)
		summary(1, prog);
}

/*
 * parseopt: the option at *argvp (and its arguments); the code of the action for main
 */
parseopt(argvp, argcp, hp)
char ***argvp;
int *argcp;
struct acfhdr *hp;
{
	char **av;
	char *cp;
	char *arg;
	char *p;
	struct request rq;
	int ret;
	int seq;

	av = *argvp;
	cp = *av;
	av++;
	while (*cp == ' ' || *cp == '\t' || *cp == '\n' || *cp == '\r')
		cp++;
	if (*cp == '-') {
		switch (*++cp) {

		case 'b':
			if (cp[1]) {
				fprintf(stderr, "%s: unknown option: %s\n", prog, cp);
				exit(-1);
			}
			if (uid && gid) {
				fprintf(stderr, "%s: unknown option: %s\n", prog, cp);
				exit(-1);
			}
			ret = 1;
			break;

		case 'D':
			if (uid && gid) {
				fprintf(stderr, "%s: unknown option: %s\n", prog, cp);
				exit(-1);
			}
			if (cp[2]) {
				fprintf(stderr, "%s: unknown option: %s\n", prog, cp);
				exit(-1);
			}
			switch (cp[1]) {

			case 'd':
				ret = 2;
				break;

			case 'q':
				ret = 3;
				break;

			default:
				fprintf(stderr, "%s: unknown option: %s\n", prog, cp);
				exit(-1);
				break;
			}
			break;

		case 'd':
			if (cp[1]) {
				fprintf(stderr, "%s: unknown option: %s\n", prog, cp);
				exit(-1);
			}
			while (--*argcp) {
				arg = *av++;
				if (sscanf(arg, "%d", &seq) != 1) {
					fprintf(stderr, "%s: error in sequence list: %s\n", prog, arg);
					exit(-1);
				}
				if (seqtail) {
					*seqtail = (struct seq *)malloc(sizeof(struct seq));
					(*seqtail)->s_seq = seq;
					(*seqtail)->s_next = NULL;
					seqtail = &(*seqtail)->s_next;
				} else {
					seqlist = (struct seq *)malloc(sizeof(struct seq));
					seqlist->s_seq = seq;
					seqlist->s_next = NULL;
					seqtail = &seqlist->s_next;
				}
			}
			if (seqtail == NULL) {
				fprintf(stderr, "%s: sequence list missing or invalid\n", prog);
				exit(-1);
			}
			ret = 12;
			break;

		case 'f':
			fprintf(stderr, "%s: special forms not supported at this time\n", prog);
			exit(-1);

		case 'o':
			if (cp[1]) {
				fprintf(stderr, "%s: unknown option: %s\n", prog, cp);
				exit(-1);
			}
			if (uid == 0 || gid == 0)
				su = 1;
			else {
				fprintf(stderr, "%s: unknow option: %s\n", prog, cp);
				exit(-1);
			}
			ret = 0;
			break;

		case 'q':
			if (cp[1]) {
				fprintf(stderr, "%s: unknown option: %s\n", prog, cp);
				exit(-1);
			}
			arg = *av++;
			--*argcp;
			if (parsedest(arg, &rq)) {
				fprintf(stderr, "%s: badly formed %s name: %s\n", prog,
				    errno == 1 ? "queue" : "device", arg ? arg : "none given");
				exit(-1);
			}
			if (finddest(hp, &rq) && errno != 2) {
				switch (errno) {

				case 1:
					fprintf(stderr, "%s: invalid queue name: %s\n", prog,
					    rq.rq_cls[0] ? rq.rq_cls : "none given");
					break;

				case 3:
					fprintf(stderr, "%s: device %s not on queue %s\n", prog, rq.rq_dev, rq.rq_cls);
					break;
				}
				exit(-1);
			}
			if (qdtail) {
				*qdtail = (struct qd *)malloc(sizeof(struct qd));
				strcpy((*qdtail)->q_que, rq.rq_cls);
				strcpy((*qdtail)->q_dev, rq.rq_dev);
				(*qdtail)->q_next = NULL;
				qdtail = &(*qdtail)->q_next;
			} else {
				qdlist = (struct qd *)malloc(sizeof(struct qd));
				strcpy(qdlist->q_que, rq.rq_cls);
				strcpy(qdlist->q_dev, rq.rq_dev);
				qdlist->q_next = NULL;
				qdtail = &qdlist->q_next;
			}
			ret = 0;
			break;

		case 's':
			if (cp[1] && cp[2] && cp[3]) {
				fprintf(stderr, "%s: unknown option: %s\n", prog, cp);
				exit(-1);
			}
			ret = 6;
			kflag = 0;
			oflag = 0;
			for (p = cp + 1; *p; p++)
				switch (*p) {

				case 'k':
					if (uid == 0 || gid == 0)
						kflag = 1;
					else {
						fprintf(stderr, "%s: unknown option: %s\n", prog, cp);
						exit(-1);
					}
					break;

				case 'd':
					if (uid == 0 || gid == 0)
						oflag = 1;
					else {
						fprintf(stderr, "%s: unknown option: %s\n", prog, cp);
						exit(-1);
					}
					break;

				default:
					fprintf(stderr, "%s: unknown option: %s\n", prog, cp);
					exit(-1);
				}
			break;

		case 'r':
			if (cp[1]) {
				fprintf(stderr, "%s: unknown option: %s\n", prog, cp);
				exit(-1);
			}
			if (uid && gid) {
				fprintf(stderr, "%s: unknown option: %s\n", prog, cp);
				exit(-1);
			}
			ret = 7;
			break;

		case 'U':
			if (uid && gid) {
				fprintf(stderr, "%s: unknown option: %s\n", prog, cp);
				exit(-1);
			}
			if (cp[2]) {
				fprintf(stderr, "%s: unknown option: %s\n", prog, cp);
				exit(-1);
			}
			switch (cp[1]) {

			case 'd':
				ret = 9;
				break;

			case 'q':
				ret = 10;
				break;

			default:
				fprintf(stderr, "%s: unknown option: %s\n", prog, cp);
				exit(-1);
				break;
			}
			break;

		default:
			fprintf(stderr, "%s: unknown option: %s\n", prog, cp);
			exit(-1);
			break;
		}
		*argvp = av;
		return (ret);
	}
	fprintf(stderr, "%s: '-' expected: %s\n", prog, cp);
	exit(-1);
}

/*
 * devstat: the status file of the device of the one -q que:dev opened (dfd)
 */
devstat()
{
	if (qdlist == NULL) {
		fprintf(stderr, "%s: -q que:dev option must be specified\n", prog);
		exit(-1);
	}
	if (qdlist->q_next) {
		fprintf(stderr, "%s: only one -q que:dev option allowed\n", prog);
		exit(-1);
	}
	if (qdlist->q_dev[0] == '\0') {
		fprintf(stderr, "%s: device must be explicitly specified\n", prog);
		exit(-1);
	}
	if (opendest(qdlist->q_que, qdlist->q_dev)) {
		fprintf(stderr, "%s: que:device status not found\n", prog);
		exit(-1);
	}
}

/*
 * qstat: the status file of the queue of the one -q que opened (dfd)
 */
qstat()
{
	if (qdlist == NULL) {
		fprintf(stderr, "%s: -q que:dev option must be specified\n", prog);
		exit(-1);
	}
	if (qdlist->q_next) {
		fprintf(stderr, "%s: only one -q que:dev option allowed\n", prog);
		exit(-1);
	}
	if (qdlist->q_dev[0]) {
		fprintf(stderr, "%s: device cannot  be specified\n", prog);
		exit(-1);
	}
	if (opendest(qdlist->q_que, "")) {
		fprintf(stderr, "%s: cannot determine status of queue\n", prog);
		exit(-1);
	}
}

/*
 * opendest: the status file of the queue q (of its device d when d is not empty) opened for reading and writing
 */
opendest(q, d)
char *q, *d;
{
	struct class *cp;
	struct device *dp;
	int nf;

	cp = acf->h_class.p;
	for (nf = 1; cp && nf; )
		if (strcmp(cp->c_name, q) == 0)
			nf = 0;
		else
			cp = cp->c_next.p;
	if (nf) {
		errno = 1;
		return (-1);
	}
	if (*d) {
		dp = cp->c_dev.p;
		for (nf = 1; dp && nf; )
			if (strcmp(dp->d_name, d) == 0)
				nf = 0;
			else
				dp = dp->d_next.p;
		if (nf) {
			errno = 3;
			return (-1);
		}
		if ((dfd = open(dp->d_stat, 2)) == -1)
			return (-1);
	} else if ((dfd = open(cp->c_stat, 2)) == -1)
		return (-1);
	return (0);
}

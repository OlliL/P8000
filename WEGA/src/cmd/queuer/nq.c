static char sccsid[] = "@[$]nq.c\t2.6  11/18/83 16:17:32 - 87wega3.2";

/*
 * nq: puts files (or the standard input) into a queue of the spooler (nq(1)); lpr is the same file. Each file becomes a
 * request of one request file in /usr/spool/queuer/requestdir; with -c (and for the standard input) a copy goes to
 * /tmp/queuer. The options apply to the files behind them, -n puts them back to the default. No source is known:
 * written from the binary (/usr/bin/nq); the names are guessed.
 */

#include <stdio.h>
#include <pwd.h>
#include <signal.h>
#include <setret.h>
#include <sys/types.h>
#include <sys/stat.h>
#include "queuer.h"

extern int errno;

static ret_buf env;
static int (*osig[5])();
static struct nlist *tmplist;
static int nseq;
static char *prog;

char *strcpy(), *strncpy(), *getlogin(), *mktemp();
long lseek(), time();
struct passwd *getpwuid();
struct acfhdr *digest();
FILE *popen();
int onintr();

main(argc, argv)
int argc;
char **argv;
{
	int n;
	int tfd;
	int fd;
	int cfd;
	char *p;
	char c;
	char tname[65];
	char rname[65];
	long off;
	long prev;
	FILE *pp;
	struct stat st;
	struct request r;
	struct acfhdr *acf;
	struct passwd *pw;
	char buf[100];

	tmplist = NULL;
	if (setret(env)) {
		rmnames(&tmplist);
		if (nseq)
			seqno(nseq);
		exit(-1);
	}
	osig[0] = signal(SIGHUP, onintr);
	osig[1] = signal(SIGINT, onintr);
	osig[2] = signal(SIGQUIT, onintr);
	osig[3] = signal(SIGALRM, onintr);
	osig[4] = signal(SIGTERM, onintr);
	prog = *argv;
	umask(0);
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
		rmnames(&tmplist);
		fprintf(stderr, "%s\n", buf);
		if (nseq)
			seqno(nseq);
		qlog(60, buf, FATAL);
	}
	strcpy(r.rq_cls, acf->h_class.p->c_name);
	r.rq_dev[0] = 0;
	r.rq_b0 = 1;
	r.rq_b1 = 0;
	r.rq_b2 = 0;
	r.rq_b3 = 0;
	r.rq_b4 = 0;
	r.rq_b5 = 0;
	r.rq_prio = 1;
	r.rq_x32[0] = 0;
	r.rq_state = 6;
	r.rq_form[0] = 0;
	r.rq_x150[0] = 0;
	r.rq_x14a = 1;
	strcpy(tname, REQDIR);
	mktemp(tname);
	if ((tfd = creat(tname, 0600)) == -1) {
		sprintf(buf, "%s: cannot create temporary file: %s", prog, tname);
		fprintf(stderr, "%s\n", buf);
		rmnames(&tmplist);
		if (nseq)
			seqno(nseq);
		qlog(61, buf, FATAL);
	}
	if (addname(tname, &tmplist) == -1) {
		sprintf(buf, "%s:malloc: not enough memory: %s", prog, tname);
		fprintf(stderr, "%s\n", buf);
		if (unlink(tname))
			qlog(62, "cannot unlink a tmpfile created", WARN);
		if (nseq)
			seqno(nseq);
		qlog(63, buf, FATAL);
	}
	if ((pw = getpwuid(getuid())) == NULL) {
		fprintf(stderr, "%s: unknown user - uid = %d\n", prog, getuid());
		rmnames(&tmplist);
		if (nseq)
			seqno(nseq);
		exit(-1);
	}
	strcpy(r.rq_user, pw->pw_name);
	r.rq_x16 = pw->pw_uid;
	r.rq_x18 = pw->pw_gid;
	p = getlogin();
	strcpy(r.rq_x0d, p ? p : r.rq_user);
	if ((pp = popen("/bin/pwd", "r")) == NULL) {
		fprintf(stderr, "%s: /bin/pwd failed\n", prog);
		rmnames(&tmplist);
		if (nseq)
			seqno(nseq);
		exit(-1);
	}
	fgets(r.rq_xb4, sizeof r.rq_xb4, pp);
	for (p = r.rq_xb4; *p; p++) {
		if (*p == '\n')
			break;
		if (p >= &r.rq_xb4[sizeof r.rq_xb4 - 1])
			break;
	}
	if (*p != '\n') {
		fprintf(stderr, "%s: error while trying to determine working directory\n", prog);
		rmnames(&tmplist);
		if (nseq)
			seqno(nseq);
		exit(-1);
	}
	*p = 0;
	if (pclose(pp)) {
		fprintf(stderr, "%s: /bin/pwd status not equal to zero\n", prog);
		rmnames(&tmplist);
		if (nseq)
			seqno(nseq);
		exit(-1);
	}
	off = 4L;
	prev = 0L;
	argv++;
	while (--argc) {
		if ((n = parseopt(*argv, argc == 1 ? 0 : argv[1], &r, acf)) == 0) {
			argv++;
			if (access(r.rq_x32, 0)) {
				fprintf(stderr, "%s: cannot find %s\n", prog, r.rq_x32);
				rmnames(&tmplist);
				if (nseq)
					seqno(nseq);
				exit(-1);
			}
			if (stat(r.rq_x32, &st)) {
				fprintf(stderr, "%s: cannot determine file status of %s\n", prog, r.rq_x32);
				rmnames(&tmplist);
				if (nseq)
					seqno(nseq);
				exit(-1);
			}
			if (r.rq_x16) {
				if (st.st_mode & S_IFDIR) {
					fprintf(stderr, "%s: cannot enqueue %s: directory\n", prog, r.rq_x32);
					rmnames(&tmplist);
					if (nseq)
						seqno(nseq);
					exit(-1);
				}
				if (st.st_mode & S_IFCHR || st.st_mode & S_IFCHR) {
					fprintf(stderr, "%s: cannot enqueue %s: special file\n", prog, r.rq_x32);
					rmnames(&tmplist);
					if (nseq)
						seqno(nseq);
					exit(-1);
				}
				n = 1;
				if (st.st_uid == r.rq_x16) {
					if (st.st_mode & 0400)
						n = 0;
				} else if (st.st_gid == r.rq_x18) {
					if (st.st_mode & 040)
						n = 0;
				} else if (st.st_mode & 04)
					n = 0;
				if (n) {
					fprintf(stderr, "%s: %s unreadable\n", prog, r.rq_x32);
					rmnames(&tmplist);
					if (nseq)
						seqno(nseq);
					exit(-1);
				}
				if (r.rq_b4) {
					for (p = &r.rq_x32[sizeof r.rq_x32 - 1]; *p; p--)
						;
					while (*p != '/' && p >= r.rq_x32)
						p--;
					if (p < r.rq_x32)
						strcpy(buf, ".");
					else {
						c = *p;
						*p = 0;
						strcpy(buf, r.rq_x32);
						*p = c;
					}
					if (access(buf, 2)) {
						fprintf(stderr, "%s: cannot delete file: directory %s\n", prog, buf);
						rmnames(&tmplist);
						if (nseq)
							seqno(nseq);
						exit(-1);
					}
				}
			}
			if ((r.rq_seq = seqno(1)) == -1) {
				sprintf(buf, "%s: unable to allocate sequence number", prog);
				fprintf(stderr, "%s\n", buf);
				rmnames(&tmplist);
				if (nseq)
					seqno(nseq);
				qlog(64, buf, FATAL);
			}
			nseq--;
			if ((r.rq_x146 = st.st_size) == 0) {
				fprintf(stderr, "%s: cannot queue a file of null length: %s\n", prog, r.rq_x32);
				rmnames(&tmplist);
				if (nseq)
					seqno(nseq);
				exit(-1);
			}
			r.rq_x14c = time(0);
			if (r.rq_b1 || r.rq_b2) {
				if ((fd = open(r.rq_x32, 0)) == -1) {
					fprintf(stderr, "%s: error while trying to open copy file\n", prog);
					rmnames(&tmplist);
					if (nseq)
						seqno(nseq);
					exit(-1);
				}
				if (mkcopy(&r, &cfd)) {
					buf[0] = 0;
					switch (errno) {
					case 1:
						sprintf(buf, "%s: cannot access temporary directory", prog);
						break;
					case 2:
						sprintf(buf, "%s: cannot create temporary file", prog);
						break;
					case 3:
						sprintf(buf, "%s: chmod: cannot protect %s", prog, "/tmp/queuer");
						break;
					case 4:
						sprintf(buf, "%s: chown: cannot correct owner of %s", prog, "/tmp/queuer");
						break;
					case 5:
						sprintf(buf, "%s: cannont determine status of %s", prog, "/tmp/queuer");
						break;
					case 6:
					case 7:
					case 8:
						break;
					}
					rmnames(&tmplist);
					if (buf[0]) {
						fprintf(stderr, "%s\n", buf);
						if (nseq)
							seqno(nseq);
						qlog(65, buf, FATAL);
					}
					if (nseq)
						seqno(nseq);
					qlog(66, "above error was fatal", FATAL);
				}
				if (copy(fd, cfd)) {
					switch (errno) {
					case 1:
						fprintf(stderr, "%s: error while trying to read copy file\n", prog);
						break;
					case 2:
						fprintf(stderr, "%s: error while trying to write copy file\n", prog);
						break;
					}
					rmnames(&tmplist);
					if (nseq)
						seqno(nseq);
					exit(-1);
				}
			}
			lseek(tfd, off, 0);
			if (write(tfd, &r, sizeof r) != sizeof r) {
				sprintf(buf, "%s: error while writing request file", prog);
				fprintf(stderr, "%s\n", buf);
				rmnames(&tmplist);
				if (nseq)
					seqno(nseq);
				qlog(67, buf, FATAL);
			}
			lseek(tfd, prev, 0);
			write(tfd, &off, 4);
			r.rq_next = 0L;
			prev = off + OFF(r, rq_next);
			off += sizeof r;
		} else {
			argv += n;
			argc -= n - 1;
		}
	}
	if (prev == 0L)
		stdinreq(tfd, &r);
	strcpy(rname, "/usr/spool/queuer/requestdir/RXXXXXX");
	mktemp(rname);
	if (link(tname, rname)) {
		rmnames(&tmplist);
		fprintf(stderr, "cannot move a tmpfile to a reqfile\n");
		if (nseq)
			seqno(nseq);
		qlog(68, "cannot copy a tmpfile to a reqfile", FATAL);
	}
	if (addname(rname, &tmplist) == -1) {
		sprintf(buf, "%s:malloc: not enough memory: %s", prog, tname);
		fprintf(stderr, "%s\n", buf);
		if (unlink(tname))
			qlog(69, "cannot unlink a tmpfile created", WARN);
		if (nseq)
			seqno(nseq);
		qlog(70, buf, FATAL);
	}
	if (unlink(tname))
		qlog(71, "cannot remove a tmpfile", WARN);
	n = 0;
	if (signalq(acf)) {
		switch (errno) {
		case 1:
			fprintf(stderr, "%s: cannot lock active config file - ", prog);
			break;
		case 2:
			fprintf(stderr, "%s: cannot determine dqueuer status - ", prog);
			break;
		case 3:
			fprintf(stderr, "%s: cannot determine dqueuer process id - ", prog);
			break;
		case 4:
			fprintf(stderr, "%s: unable to signal dqueuer - ", prog);
			break;
		case 5:
		case 6:
			fprintf(stderr, "%s: dqueuer not active - ", prog);
			break;
		}
	} else
		n++;
	if (!n)
		fprintf(stderr, "request accepted anyway\n", prog);
}

/*
 * an option (its value in next) into the request: 0 for a file name (into rq_x32), else the number of arguments used
 */
parseopt(arg, next, rp, acf)
char *arg, *next;
struct request *rp;
struct acfhdr *acf;
{
	int neg;
	int more;
	int used;

	while (*arg == ' ' || *arg == '\t' || *arg == '\n' || *arg == '\r')
		arg++;
	if (*arg == '-') {
		neg = 0;
		more = 1;
		arg++;
		if (*arg == 'n') {
			if (arg[1] && arg[2]) {
				fprintf(stderr, "%s: invalid option -%s\n", prog, arg);
				rmnames(&tmplist);
				if (nseq)
					seqno(nseq);
				exit(-1);
			}
		} else if (arg[1]) {
			fprintf(stderr, "%s: invalid option -%s\n", prog, arg);
			rmnames(&tmplist);
			if (nseq)
				seqno(nseq);
			exit(-1);
		}
		used = 1;
		while (more) {
			more = 0;
			switch (*arg) {

			case 'n':
				if (neg) {
					fprintf(stderr, "%s: -nn option not allowed\n", prog);
					rmnames(&tmplist);
					if (nseq)
						seqno(nseq);
					exit(-1);
				}
				neg++;
				more = 1;
				arg++;
				continue;

			case 'b':
				if (neg) {
					neg = 0;
					rp->rq_b0 = 0;
				} else
					rp->rq_b0 = 1;
				break;

			case 'c':
				if (neg) {
					neg = 0;
					rp->rq_b1 = 0;
				} else
					rp->rq_b1 = 1;
				break;

			case 'd':
				if (neg) {
					neg = 0;
					rp->rq_x150[0] = 0;
				} else {
					used = 2;
					strncpy(rp->rq_x150, next, sizeof rp->rq_x150 - 1);
					rp->rq_x150[sizeof rp->rq_x150 - 1] = 0;
				}
				break;

			case 'e':
				fprintf(stderr, "%s: encryption not supported at this time\n", prog);
				rmnames(&tmplist);
				if (nseq)
					seqno(nseq);
				exit(-1);

			case 'f':
				fprintf(stderr, "%s: special forms not supported at this time\n", prog);
				rmnames(&tmplist);
				if (nseq)
					seqno(nseq);
				exit(-1);

			case 'm':
				if (neg) {
					neg = 0;
					rp->rq_b3 = 0;
				} else
					rp->rq_b3 = 1;
				break;

			case 'p':
				if (neg) {
					neg = 0;
					rp->rq_prio = 1;
				} else {
					used = 2;
					if (!abbrev(next, "rush", 1))
						rp->rq_prio = 0;
					else if (!abbrev(next, "normal", 1))
						rp->rq_prio = 1;
					else if (!abbrev(next, "deferred", 1))
						rp->rq_prio = 2;
					else {
						fprintf(stderr, "%s: invalid priority: %s\n", prog, next ? next : "none given");
						rmnames(&tmplist);
						if (nseq)
							seqno(nseq);
						exit(-1);
					}
				}
				break;

			case 'q':
				if (neg) {
					neg = 0;
					strcpy(rp->rq_cls, acf->h_class.p->c_name);
					rp->rq_dev[0] = 0;
				} else {
					used = 2;
					if (parsedest(next, rp)) {
						fprintf(stderr, "%s: badly formed %s name: %s\n", prog, errno == 1 ? "queue" : "device",
						    next ? next : "none given");
						rmnames(&tmplist);
						if (nseq)
							seqno(nseq);
						exit(-1);
					}
					if (finddest(acf, rp)) {
						switch (errno) {
						case 1:
							fprintf(stderr, "%s: invalid queue name: %s\n", prog,
							    rp->rq_cls[0] ? rp->rq_cls : "none given");
							break;
						case 2:
							fprintf(stderr, "%s: queue %s down, no requests accepted\n", prog, rp->rq_cls);
							break;
						case 3:
							fprintf(stderr, "%s: device %s not on queue %s\n", prog, rp->rq_dev, rp->rq_cls);
							break;
						}
						rmnames(&tmplist);
						if (nseq)
							seqno(nseq);
						exit(-1);
					}
				}
				break;

			case 'r':
				if (neg) {
					neg = 0;
					rp->rq_b4 = 0;
				} else
					rp->rq_b4 = 1;
				break;

			case 's':
				if (neg) {
					neg = 0;
					rp->rq_b5 = 0;
				} else
					rp->rq_b5 = 1;
				break;

			case 't':
				if (neg) {
					neg = 0;
					rp->rq_x14a = 1;
				} else {
					used = 2;
					if (sscanf(next, "%d", &rp->rq_x14a) != 1) {
						fprintf(stderr, "%s: invalid number of copies: %s\n", prog, next ? next : "none given");
						rmnames(&tmplist);
						if (nseq)
							seqno(nseq);
						exit(-1);
					}
				}
				break;

			case 'T':
				if (neg) {
					neg = 0;
					rp->rq_x191[0] = 0;
				} else {
					used = 2;
					strncpy(rp->rq_x191, next, sizeof rp->rq_x191 - 1);
					rp->rq_x191[sizeof rp->rq_x191 - 1] = 0;
				}
				break;

			default:
				if (*arg) {
					fprintf(stderr, "%s: '%c' is not a valid option\n", prog, *arg);
					rmnames(&tmplist);
					if (nseq)
						seqno(nseq);
					exit(-1);
				} else if (neg) {
					neg = 0;
					rp->rq_b3 = 0;
				} else {
					fprintf(stderr, "%s: option required after '-'\n", prog);
					rmnames(&tmplist);
					if (nseq)
						seqno(nseq);
					exit(-1);
				}
				break;
			}
		}
		return (used);
	}
	strncpy(rp->rq_x32, arg, sizeof rp->rq_x32);
	if (rp->rq_x32[sizeof rp->rq_x32 - 1]) {
		fprintf(stderr, "%s: file name to long: %s\n", prog, arg);
		rmnames(&tmplist);
		if (nseq)
			seqno(nseq);
		exit(-1);
	}
	return (0);
}

/* the signals: back to the setret of main */
onintr()
{
	longret(env, 1);
}

/*
 * the copy of a request: the directory /tmp/queuer (made by mkdir when missing, else checked: owner and group 0, mode
 * 0750) and a new file there (rq_x73), open in *fdp; -1 with errno 1 to 8 when that fails
 */
mkcopy(rp, fdp)
struct request *rp;
int *fdp;
{
	struct stat st;
	int status;
	char buf[100];
	int pid;

	if (access("/tmp/queuer", 0)) {
		if (pid = fork()) {
			if (pid == -1)
				qlog(682, "nq fork failed", FATAL);
			if (wait(&status) == -1) {
				errno = 1;
				return (-1);
			}
			if (status >>= 4) {
				errno = 1;
				return (-1);
			}
		} else
			execl("/bin/mkdir", "mkdir", "/tmp/queuer", 0);
		if (chmod("/tmp/queuer", 0750)) {
			errno = 3;
			return (-1);
		}
		if (chown("/tmp/queuer", 0, 0)) {
			errno = 4;
			return (-1);
		}
	} else {
		if (stat("/tmp/queuer", &st)) {
			errno = 5;
			return (-1);
		}
		if (st.st_uid) {
			sprintf(buf, "%s: user id of %s incorrect, is %d, should be zero", prog, "/tmp/queuer", st.st_uid);
			fprintf(stderr, "%s\n", buf);
			qlog(72, buf, WARN);
			errno = 6;
			return (-1);
		}
		if (st.st_gid) {
			sprintf(buf, "%s: group id of %s incorrect, is %d, should be zero", prog, "/tmp/queuer", st.st_gid);
			fprintf(stderr, "%s\n", buf);
			qlog(73, buf, WARN);
			errno = 7;
			return (-1);
		}
		if (st.st_mode != 040750) {
			sprintf(buf, "%s: mode of %s incorrect, is %o, should be %o", prog, "/tmp/queuer", st.st_mode, 040750);
			fprintf(stderr, "%s\n", buf);
			qlog(74, buf, WARN);
			errno = 8;
			return (-1);
		}
	}
	strcpy(rp->rq_x73, "/tmp/queuer/TXXXXXX");
	mktemp(rp->rq_x73);
	if ((*fdp = creat(rp->rq_x73, 0600)) == -1) {
		errno = 2;
		return (-1);
	}
	if (addname(rp->rq_x73, &tmplist) == -1) {
		sprintf(buf, "%s:malloc: not enough memory: %s", prog, rp->rq_x73);
		fprintf(stderr, "%s\n", buf);
		if (unlink(rp->rq_x73))
			qlog(75, "cannot unlink a tmpfile created", WARN);
		if (nseq)
			seqno(nseq);
		qlog(76, buf, FATAL);
	}
	return (0);
}

/* from the file to its copy; -1 with errno 1 (read) or 2 (write) */
copy(from, to)
register int from, to;
{
	char buf[512];
	int n;

	do {
		if ((n = read(from, buf, sizeof buf)) == -1) {
			errno = 1;
			return (-1);
		}
		if (n && write(to, buf, n) != n) {
			errno = 2;
			return (-1);
		}
	} while (n == sizeof buf);
	return (0);
}

/* the standard input as the only request of the request file: always a copy */
stdinreq(tfd, rp)
int tfd;
struct request *rp;
{
	char c;
	int i;
	int cfd;
	char buf[512];
	char ebuf[100];
	long off;

	strcpy(rp->rq_x32, "standard input");
	rp->rq_b1 = 1;
	if ((rp->rq_seq = seqno(1)) == -1) {
		sprintf(ebuf, "%s: unable to allocate sequence number", prog);
		fprintf(stderr, "%s\n", ebuf);
		rmnames(&tmplist);
		if (nseq)
			seqno(nseq);
		qlog(77, ebuf, FATAL);
	}
	nseq--;
	if (mkcopy(rp, &cfd)) {
		ebuf[0] = 0;
		switch (errno) {
		case 1:
			sprintf(ebuf, "%s: cannot access temporary directory", prog);
			break;
		case 2:
			sprintf(ebuf, "%s: cannot create temporary file", prog);
			break;
		case 3:
			sprintf(ebuf, "%s: chmod: cannot protect %s", prog, "/tmp/queuer");
			break;
		case 4:
			sprintf(ebuf, "%s: chown: cannot correct owner of %s", prog, "/tmp/queuer");
			break;
		case 5:
			sprintf(ebuf, "%s: cannont determine status of %s", prog, "/tmp/queuer");
			break;
		case 6:
		case 7:
		case 8:
			break;
		}
		rmnames(&tmplist);
		if (ebuf[0]) {
			fprintf(stderr, "%s\n", ebuf);
			if (nseq)
				seqno(nseq);
			qlog(78, ebuf, FATAL);
		}
		if (nseq)
			seqno(nseq);
		qlog(79, "above error was fatal", FATAL);
	}
	c = getc(stdin);
	i = 0;
	rp->rq_x146 = 0L;
	while (!feof(stdin)) {
		buf[i++] = c;
		rp->rq_x146++;
		if (i == sizeof buf) {
			if (write(cfd, buf, sizeof buf) != sizeof buf) {
				fprintf(stderr, "%s: error while writing tmp file\n", prog);
				rmnames(&tmplist);
				if (nseq)
					seqno(nseq);
				exit(-1);
			}
			i = 0;
		}
		c = getc(stdin);
	}
	if (i && write(cfd, buf, i) != i) {
		fprintf(stderr, "%s: error while writing tmp file\n", prog);
		rmnames(&tmplist);
		if (nseq)
			seqno(nseq);
		exit(-1);
	}
	if (rp->rq_x146 == 0L) {
		fprintf(stderr, "%s: cannot queue a file of null length\n", prog);
		rmnames(&tmplist);
		if (nseq)
			seqno(nseq);
		exit(-1);
	}
	rp->rq_x14c = time(0);
	rp->rq_next = 0L;
	lseek(tfd, 0L, 0);
	off = 4L;
	if (write(tfd, &off, 4) != 4) {
		fprintf(stderr, "error while creating request\n");
		rmnames(&tmplist);
		if (nseq)
			seqno(nseq);
		qlog(80, "cannot create a reqfile", FATAL);
	}
	lseek(tfd, off, 0);
	if (write(tfd, rp, sizeof *rp) != sizeof *rp) {
		fprintf(stderr, "error while creating request\n");
		rmnames(&tmplist);
		if (nseq)
			seqno(nseq);
		qlog(81, "cannot create a reqfile", FATAL);
	}
}

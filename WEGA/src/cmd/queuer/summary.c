#ifdef NQXQ
/* the get of 11/18/83 in nq and xq */
static char sccsid[] = "@[$]summary.c\t2.2  11/18/83 16:21:54 - 87wega3.2";
#else
static char sccsid[] = "@[$]summary.c\t2.2  09/12/83 22:12:09 - 87wega3.2";
#endif

/*
 * summary.c: the list of the devices (mode 0), or of the devices and the waiting requests (mode 1) on stdout. No source
 * is known: written from the binary.
 */

#include <stdio.h>
#include <time.h>
#include <sys/types.h>
#include "queuer.h"

extern int errno;
extern int acffd;

struct acfhdr *digest();
struct tm *localtime();
long lseek();
char *strcpy(), *strcat();

summary(mode, prog)
int mode;
char *prog;
{
	struct acfhdr h;
	struct acfhdr *acf;
	struct class *c;
	struct device *d;
	struct Dstat ds;
	struct tm *tp;
	int held, dfd, fd;
	char name[65];
	char buf[101];
	struct request req;
	struct {
		int d_ino;
		char d_name[14];
	} de;
	long off;
	int n, first;
	char buf2[130];

	acf = digest(1);
	if (acf == 0) {
		switch (errno) {
		case 1:
			sprintf(buf, "%s: malloc: not enough memory to parse active config file", prog);
			fprintf(stderr, "%s\n", buf);
			qlog(112, buf, 0);
		case 3:
			sprintf(buf, "%s: bad active configuration file format", prog);
			fprintf(stderr, "%s\n", buf);
			qlog(113, buf, 0);
		case 4:
			sprintf(buf, "%s: bad status file format", prog);
			fprintf(stderr, "%s\n", buf);
			qlog(114, buf, 0);
		default:
			sprintf(buf, "%s: active configuration file status unknown", prog);
			fprintf(stderr, "%s\n", buf);
			qlog(115, buf, 0);
		}
	}
	c = acf->h_class.p;
	switch (mode) {
	case 0:
		printf("\nQ:DEV           STATUS  PRIORITY  SELECT DEVICENM   BACKEND/OPTIONS\n");
		break;
	case 1:
#ifdef NQXQ
		printf("\nwega Printer Spooler: (%s) Number of entries: %d\n",
#else
		printf("\nWega Printer Spooler: (%s) Number of entries: %d\n",
#endif
		    getlkpid(acffd, (long)OFF(h, h_pid), (long)OFF(h, h_lock)) ? "ACTIVE" : "INACTIVE", acf->h_count);
		printf("\nQ:DEV           STATUS  PRIORITY  FORM    ACTIVE  PAGES DONE  %% DONE\n");
		break;
	}
	for (; c; c = c->c_next.p) {
		printf("\n%-14s  ", c->c_name);
		if (c->c_sp == 0)
			printf("UNKNOWN  ");
		else {
			switch (c->c_sp->cs_state) {
			case 6:
				printf("READY   ");
				break;
			case 4:
				printf("RUNNING ");
				break;
			case 2:
				printf("OFFLINE ");
				break;
			case 3:
				printf("DOWN    ");
				break;
			default:
				printf("UNKNOWN ");
				break;
			}
			switch (c->c_sp->cs_prio) {
			case 2:
				printf("DEFERRED  ");
				break;
			case 1:
				printf("NORMAL    ");
				break;
			case 0:
				printf("RUSH      ");
				break;
			default:
				printf("UNKNOWN   ");
				break;
			}
			switch (mode) {
			case 0:
				switch (c->c_sp->cs_select) {
				case 0:
					printf("FIFO  ");
					break;
				case 1:
					printf("SIZE  ");
					break;
				default:
					printf("UNKN  ");
					break;
				}
				break;
			case 1:
				break;
			}
		}
		printf("\n");
		for (d = c->c_dev.p; d; d = d->d_next.p) {
			strcpy(name, c->c_name);
			strcat(name, ":");
			strcat(name, d->d_name);
			printf("%-14s  ", name);
			held = 0;
			if (d->d_sp == 0)
				printf("UNKNOWN  ");
			else {
				fd = open(d->d_stat, 2);
				if (fd == -1)
					printf("UNKNOWN  ");
				else {
					if (read(fd, &ds, 30) != 30)
						printf("UNKNOWN  ");
					else
						held = getlkpid(fd, (long)OFF(ds, Dpid.pide), (long)OFF(ds, Dpid.accesse));
					switch (ds.Dstatus) {
					case 6:
						switch (mode) {
						case 0:
							printf("READY   ");
							break;
						case 1:
							if (held)
								printf("RUNNING ");
							else
								printf("READY   ");
							break;
						}
						break;
					case 2:
						printf("OFFLINE ");
						break;
					case 3:
						printf("DOWN    ");
						break;
					case 5:
						printf("DISPCHD ");
						break;
					default:
						printf("UNKNOWN ");
						break;
					}
					close(fd);
				}
			}
			switch (mode) {
			case 0:
				printf("                 ");
				printf("%-8s  %-8s%-8s\n", d->d_dev, d->d_back, d->d_opts);
				break;
			case 1:
				printf("         ");
				printf("%-9s", ds.Dform);
				if (held) {
					printf("%5d    ", ds.Dseqn);
					if (ds.Dpgsdone != -1)
						printf("%7d    ", ds.Dpgsdone);
					else
						printf("           ");
					if (ds.Dpercentd != -1)
						printf(" %d%%", ds.Dpercentd);
				}
				printf("\n");
				break;
			}
		}
	}
	printf("\n");
	if (mode == 0)
		return;
	dfd = open("/usr/spool/queuer/requestdir/", 0);
	if (dfd == -1) {
		printf("%s: cannot list requests\n", prog);
		qlog(116, "cannot open request directory", 0);
	}
	first = 1;
	lseek(dfd, 0L, 0);
	n = read(dfd, &de, 16);
	if (n != 16 && n != 0) {
		printf("%s: error while reading request directory\n", prog);
		qlog(117, "error reading the request directory", 0);
	}
	while (n != 0) {
		if (de.d_ino && de.d_name[0] == 'R') {
			strcpy(buf2, "/usr/spool/queuer/requestdir/");
			strcat(buf2, de.d_name);
			fd = open(buf2, 2);
			if (fd == -1) {
				fprintf(stderr, "%s: error while reading a request file\n", prog);
				qlog(118, "trying to open a req file", 0);
			}
			if (lock(fd, 0L, 4L, 1)) {
				fprintf(stderr, "%s: error while reading a request file\n", prog);
				qlog(119, "error reading the request directory", 0);
			}
			lseek(fd, 0L, 0);
			if (read(fd, &off, 4) != 4) {
				fprintf(stderr, "%s: error while reading a request file\n", prog);
				qlog(120, "trouble reading first offset", 0);
			}
			while (off != 0) {
				lseek(fd, off, 0);
				if (read(fd, &req, 470) != 470) {
					fprintf(stderr, "%s: error while reading a req file\n", prog);
					qlog(121, "error while reading a normal request", 0);
				}
				if (first) {
					printf("\nSEQN USER     Q:DEV          REQUEST  STATUS  FORM     BLKS  # TIME  TO\n");
					first = 0;
				}
				printf("%-4d %-8s ", req.rq_seq, req.rq_x0d);
				strcpy(buf, req.rq_cls);
				if (req.rq_dev[0]) {
					strcat(buf, ":");
					strcat(buf, req.rq_dev);
				}
				req.rq_x32[8] = 0;
				printf("%-14s %-8s ", buf, req.rq_b5 ? "" : req.rq_x32);
				switch (req.rq_state) {
				case 6:
					if (getlkpid(fd, off + (long)OFF(req, rq_pid), off + (long)OFF(req, rq_lock)))
						printf("RUNNING ");
					else
						printf("READY   ");
					break;
				case 1:
					printf("HELD    ");
					break;
				case 5:
					printf("DISPCHD ");
					break;
				default:
					printf("UNKNOWN ");
					break;
				}
				tp = localtime(&req.rq_x14c);
				printf("%-8s %4D %2d %02d:%02d %s\n", req.rq_form, (req.rq_x146 >> 9) + 1, req.rq_x14a,
				    tp->tm_hour, tp->tm_min, req.rq_x150);
				off = req.rq_next;
			}
			close(fd);
		}
		n = read(dfd, &de, 16);
		if (n != 16 && n != 0) {
			fprintf(stderr, "%s: error while reading request directory\n", prog);
			qlog(122, "error reading the request directory", 0);
		}
	}
}

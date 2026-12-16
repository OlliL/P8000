static char sccsid[] = "@[$]upkeep.c\t1.6  11/22/83 09:38:12 - 87wega3.2";

#include <stdio.h>
#include <signal.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <sys/dir.h>

#define MODIFY	01
#define DIFF	02
#define FAST	04
#define LIST	010
#define INIT	020
#define SLOW	040

#define SEEN	010000		/* the file is in the directory (diff, update) */
#define DELETE	0100000		/* marked by modify, delete */

#define NADD	20

struct entry {
	int	mode;
	int	uid;
	int	gid;
	char	name[16];
};

char *cmds[] = { "add", "change", "delete", "correct", 0 };
char *fields[] = { "mode", "uid", "gid", "done", 0 };
char *yesno[] = { "no", "yes", 0 };
char *tmpname = "/tmp/upk.aXXXXX";

struct {
	FILE	*fp;
	char	name[30];
} tmp[3];
char *cfile;
struct entry *last;
int flags;
char *dir;
char *progname;
int nadd;
struct entry *start;
struct direct dbuf;

/*
 * The entries of .contents lie behind the break (sbrk), the end is sbrk(0), modify reserves NADD entries behind it.
 * The malloc of the shipped libc takes that memory too (getline's calloc cleared entries): there they are malloc'ed
 * with the room for NADD, and readc keeps their end (KNOWLEDGE.md, "Quirks fixed in the shipped build").
 */
#ifdef SHIPPED
struct entry *endc;
#define ENDC	endc
char *malloc();
#else
#define ENDC	((struct entry *)sbrk(0))
#endif
struct entry *readc();
struct entry *find();
char *calloc();
int cmp();
int onintr();

main(argc, argv)
int argc;
char **argv;
{
	register int i;
	struct stat st;

	progname = argv[0];
	for (i = 1; i < argc; i++) {
		if (argv[i][0] == '-') {
			switch (argv[i][1]) {
			case 'm':
				flags |= MODIFY;
				break;
			case 'd':
				flags |= DIFF;
				break;
			case 'f':
				flags |= FAST;
				break;
			case 's':
				flags |= SLOW;
				break;
			case 'l':
				flags |= LIST;
				break;
			case 'i':
				flags |= INIT;
				break;
			default:
				fatal("Unknown flag '%s'", argv[i]);
			}
		} else if (dir == 0)
			dir = argv[i];
		else
			fatal("Only one directory can be specified");
	}
	if (dir == 0)
		dir = ".";
	if (flags == 0)
		usage();
	if (stat(dir, &st) == -1)
		fatal("%s: does not exist", dir);
	if ((st.st_mode & S_IFDIR) != S_IFDIR)
		fatal("%s: is not a directory", dir);
	i = strlen(dir) + strlen(".contents") + 2;
	if ((cfile = calloc(1, i)) == 0)
		fatal("cannot allocate memory");
	strcpy(cfile, dir);
	strcat(cfile, "/");
	strcat(cfile, ".contents");
	signal(SIGHUP, onintr);
	signal(SIGINT, onintr);
	signal(SIGQUIT, onintr);
	while (flags)
		switch (flags) {
		case MODIFY:
			flags &= ~MODIFY;
			modify(dir, cfile);
			break;
		case DIFF:
			flags &= ~DIFF;
			diff(dir, cfile);
			break;
		case FAST:
			flags &= ~FAST;
			update(dir, cfile, 0);
			break;
		case SLOW:
			flags &= ~SLOW;
			update(dir, cfile, 1);
			break;
		case LIST:
			flags &= ~LIST;
			list(cfile);
			break;
		case INIT:
			flags &= ~INIT;
			init(dir, cfile);
			break;
		}
	unlink(tmp[0].name);
	unlink(tmp[1].name);
	unlink(tmp[2].name);
	unlink(tmpname);
	exit(0);
}

list(file)
char *file;
{
	register int fd;
	register struct entry *ep;
	int n;

	ep = readc(file);
	last = ENDC;
	n = (last - ep) / sizeof(struct entry);
	qsort(ep, n, sizeof(struct entry), cmp);
	for (; ep < last; ep++) {
		printf("\nname %s\n", ep->name);
		printf("\tmode: %4o\tuid: %3d\tgid: %3d\n", ep->mode, ep->uid, ep->gid);
	}
	close(fd);
}

init(dir, file)
char *dir, *file;
{
	register int fd, cfd, i;
	struct entry e;
	struct stat st;

	if ((fd = open(dir, 0)) == -1)
		fatal("cannot open specified directory");
	if ((cfd = creat(file, 0600)) == -1)
		fatal("cannot create .contents file");
	if (chdir(dir) == -1)
		fatal("cannot make '%s' the current directory", dir);
	while (read(fd, &dbuf, sizeof(dbuf)) == sizeof(dbuf)) {
		if (dbuf.d_ino == 0)
			continue;
		if (dbuf.d_name[0] == '.' && (dbuf.d_name[1] == '.' || dbuf.d_name[1] == 0))
			continue;
		for (i = 0; i < DIRSIZ; i++)
			e.name[i] = dbuf.d_name[i];
		e.name[DIRSIZ] = 0;
		if (stat(dbuf.d_name, &st) == -1) {
			warn("cannot stat '%s'", dbuf.d_name);
			continue;
		}
		e.mode = st.st_mode & 07777;
		e.uid = st.st_uid;
		e.gid = st.st_gid;
		if (write(cfd, &e, sizeof(e)) != sizeof(e))
			fatal("write failed on .contents file");
	}
	close(fd);
	close(cfd);
}

modify(dir, file)
char *dir, *file;
{
	register int i;
	char *ans;
	char *name;
	int tfd;

	if (chdir(dir) == -1)
		fatal("cannot make '%s' the current directory", dir);
	start = readc(file);
	last = ENDC;
#ifndef SHIPPED
	sbrk(NADD * sizeof(struct entry));
#endif
	nadd = 0;
	mktemp(tmpname);
	if ((tfd = creat(tmpname, 0600)) == -1)
		fatal("Ouch, tmp file for modify creat failure");
	for (;;) {
		if (feof(stdin)) {
			printf("Exit\n");
			finish(file, tfd);
		}
		printf("\nenter file name:  ");
		if (getline(&name, stdin) == 0)
			continue;
		i = 0;
		do {
			if (feof(stdin)) {
				printf("Exit\n");
				finish(file, tfd);
			}
			if (i < 0) {
				cfree(ans);
				printf("Please enter the first two characters \n");
			}
			printf("add, change, delete or correct ?  ");
			if (getline(&ans, stdin) == 0)
				;
			i = lookup(ans, cmds);
		} while (i < 0);
		switch (i) {
		case 0:
			add(name);
			break;
		case 1:
			change(name);
			break;
		case 2:
			delete(name);
			break;
		case 3:
			correct(name);
			break;
		default:
			printf("bye\n");
		}
		cfree(name);
	}
}

cmp(a, b)
struct entry *a, *b;
{
	register char *p, *q;

	p = a->name;
	q = b->name;
	for (; *p == *q; p++, q++)
		if (*p == 0)
			return (0);
	return (*p - *q);
}

usage()
{
	printf("\nusage: upkeep [-flags] [directory]\n");
	printf("flags:\ti = initialize .contents file\n");
	printf("\tm = modify .contents file\n");
	printf("\td = list difference between .contents file and directory\n");
	printf("\tf = fast (non interactive) directory update\n");
	printf("\ts = slow (interactive) directory update\n");
	printf("\tl = list .contents file\n");
	exit(1);
}

fatal(fmt, a, b, c)
char *fmt;
{
	fprintf(stderr, fmt, a, b, c);
	fprintf(stderr, "\n");
	exit(1);
}

warn(fmt, a, b, c)
char *fmt;
{
	fprintf(stderr, "warning: ");
	fprintf(stderr, fmt, a, b, c);
	fprintf(stderr, "\n");
}

struct entry *
readc(file)
char *file;
{
	register struct entry *p;
	register int fd;
	struct stat st;
	int n;

	if (stat(file, &st) == -1)
		fatal("%s: does not exist", file);
	n = (int)st.st_size & 0377777L;
#ifdef SHIPPED
	if ((p = (struct entry *)malloc(n + NADD * sizeof(struct entry))) == 0)
#else
	if ((p = (struct entry *)sbrk(n)) == (struct entry *)-1)
#endif
		fatal("cannot allocate memory");
	if ((fd = open(file, 0)) == -1)
		fatal("%s: cannot open", file);
	if (read(fd, p, n) != n)
		fatal("%s: cannot read", file);
#ifdef SHIPPED
	endc = p + n / sizeof(struct entry);
#endif
	return (p);
}

diff(dir, file)
char *dir, *file;
{
	register struct entry *ep;
	register int fd, n;
	struct stat st;
	char changed;
	char name[15];
	int nlisted, nchanged, npresent;

	nlisted = nchanged = npresent = 0;
	fd = setup(dir, file);
	if (chdir(dir) == -1)
		fatal("cannot make '%s' the current directory", dir);
	while ((n = read(fd, &dbuf, sizeof(dbuf))) == sizeof(dbuf)) {
		if (getname(name) == 0)
			continue;
		if (stat(name, &st) == -1)
			warn("%s: cannot stat", name);
		if ((ep = find(start, last, name)) == 0) {
			nlisted++;
			out(tmp[0].fp, "   %s", name);
			continue;
		}
		changed = 0;
		if ((st.st_mode & 07777) != ep->mode) {
			changed = 1;
			out(tmp[2].fp, "   %s: mode has changed\n   \tmode is: %04o, should be: %04o", name, st.st_mode & 07777, ep->mode);
		}
		if (ep->uid != st.st_uid) {
			changed = 1;
			out(tmp[2].fp, "   %s: uid has changed\n   \tuid is: %3u, should be: %3u", name, st.st_uid, ep->uid);
		}
		if (ep->gid != st.st_gid) {
			changed = 1;
			out(tmp[2].fp, "   %s: gid has changed\n   \tgid is: %3u, should be: %3u", name, st.st_gid, ep->gid);
		}
		if (changed == 1)
			nchanged++;
		ep->mode |= SEEN;
	}
	if (n == -1)
		fatal("read error on specified directory");
	close(fd);
	for (ep = start; ep < last; ep++)
		if ((ep->mode & SEEN) == 0) {
			npresent++;
			out(tmp[1].fp, "   %s", ep->name);
		}
	fclose(tmp[0].fp);
	fclose(tmp[1].fp);
	fclose(tmp[2].fp);
	if (nlisted)
		show(tmp[0].name, "Files not listed:");
	if (npresent)
		show(tmp[1].name, "Files not present:");
	if (nchanged)
		show(tmp[2].name, "Files that have been changed:");
	unlink(tmp[0].name);
	unlink(tmp[1].name);
	unlink(tmp[2].name);
}

struct entry *
find(lo, hi, name)
struct entry *lo, *hi;
char *name;
{
	register struct entry *ep;

	for (ep = lo; ep < hi; ep++)
		if (strcmp(ep->name, name) == 0)
			return (ep);
	return (0);
}

out(fp, fmt, a, b, c, d)
FILE *fp;
char *fmt;
{
	fprintf(fp, fmt, a, b, c, d);
	fprintf(fp, "\n");
}

show(file, title)
char *file, *title;
{
	register FILE *fp;
	char c;
	static int first = 0;

	if ((fp = fopen(file, "r")) == NULL)
		fatal("cannot open temporary file");
	if (first == 0)
		first = 1;
	else
		fprintf(stdout, "\n\n");
	fprintf(stdout, "%s\n", title);
	for (c = getc(fp); !feof(fp); c = getc(fp))
		putc(c, stdout);
	fclose(fp);
}

mktmps()
{
	register int i;

	for (i = 0; i < 3; i++) {
		strcpy(tmp[i].name, tmpname);
		mktemp(tmp[i].name);
		tmp[i].fp = fopen(tmp[i].name, "w");
		if (tmp[i].fp == NULL)
			fatal("cannot create temporary file");
	}
}

getline(pp, fp)
char **pp;
FILE *fp;
{
	register int n;
	char c, prev;
	long pos;

	do
		c = getc(fp);
	while (c == ' ' || c == '\t');
	if (c == '\n' || feof(fp)) {
		*pp = calloc(1, 1);
		if (*pp == 0)
			abort("getline: cannot allocate memory");
		**pp = 0;
		return (0);
	}
	prev = 0;
	ungetc(c, fp);
	pos = ftell(fp);
	if (fp == stdin) {
		*pp = calloc(1, 513);
		if (*pp == 0)
			abort("getline: cannot allocate memory");
		return (do_input(*pp, 513, fp, prev));
	}
	n = 0;
	for (;;) {
		c = getc(fp);
		if (prev == '\\' && c == '\n')
			continue;
		if (c == '\n' || feof(fp))
			break;
		prev = c;
		n++;
	}
	if (fseek(fp, pos, 0) == -1)
		abort("getline: cannot reposition input file");
	*pp = calloc(1, n + 1);
	if (*pp == 0)
		abort("getline: cannot allocate memory");
	return (do_input(*pp, n + 1, fp, 0));
}

do_input(buf, size, fp, prev)
char *buf;
int size;
register FILE *fp;
char prev;
{
	register char *p;

	p = buf;
	for (;;) {
		*p = getc(fp);
		if (prev == '\\' && *p == '\n') {
			p--;
			continue;
		}
		if (*p == '\n' || feof(stdin))
			break;
		if (p >= buf + size)
			abort("do_input: line too long");
		prev = *p++;
	}
	do
		p--;
	while (*p == ' ' || *p == '\t');
	*++p = 0;
	return (strlen(buf));
}

lookup(s, tab)
char *s;
char **tab;
{
	register int i, n, found;

	i = n = 0;
	for (; tab[i]; i++)
		if (prefix(s, tab[i])) {
			n++;
			found = i;
		}
	if (n == 0)
		found = -1;
	else if (n > 1)
		found = -2;
	return (found);
}

prefix(s, t)
register char *s, *t;
{
	if (*s == 0)
		return (0);
	while (*s)
		if (lower(*s++) != lower(*t++))
			return (0);
	return (1);
}

lower(c)
register int c;
{
	if (c >= 'A' && c <= 'Z')
		c += 'a' - 'A';
	return (c);
}

finish(file, tfd)
char *file;
int tfd;
{
	register struct entry *ep;
	struct stat st;
	int nfd;
	char cmd[80];

	for (ep = start; ep < last; ep++) {
		if ((ep->mode & DELETE) != 0) {
			if (stat(ep->name, &st) != 0)
				continue;
			if (st.st_mode & S_IFDIR) {
				strcpy(cmd, "rm -rf ");
				strcat(cmd, ep->name);
				system(cmd);
				printf("%s DELETED\n\n", ep->name);
			} else {
				if (unlink(ep->name) == -1)
					fatal("%s: cannot unlink\n", ep->name);
				printf("%s DELETED\n\n", ep->name);
			}
		} else if (write(tfd, ep, sizeof(struct entry)) == -1)
			fatal("Ouch, write failed on .contents file");
	}
	if (close(tfd) == -1)
		fatal("Ouch, close failed on modify temp file");
	start = readc(tmpname);
	last = ENDC;
	signal(SIGINT, SIG_IGN);
	if ((nfd = creat(file, 0600)) == -1)
		fatal("Ouch, creat of updated .contents file failure");
	if (write(nfd, start, (last - start) * sizeof(struct entry)) == -1)
		fatal("Ouch, write failed while making updated version of .contents file");
	if (unlink(tmpname) == -1)
		fatal("%s: cannot unlink", tmpname);
	exit(0);
}

add(name)
char *name;
{
	struct stat st;
	struct entry *ep;

	if ((ep = find(start, last, name)) != 0) {
		if ((ep->mode & DELETE) == 0) {
			printf("%s already exist in .contents file\n", name);
			return;
		}
		ep->mode &= ~DELETE;
		printf("%s delete action neutralized\n", name);
		return;
	}
	if (stat(name, &st) == -1) {
		printf("%s must be in directory before added to .contents file\n", name);
		return;
	}
	if (++nadd > NADD) {
		printf("max number of additions exceeded, no action taken on %s\n", name);
		return;
	}
	last->mode = st.st_mode & 07777;
	last->uid = st.st_uid;
	last->gid = st.st_gid;
	strcpy(last->name, name);
	last++;
	printf("%s ADDED\n", name);
}

delete(name)
char *name;
{
	register struct entry *ep;

	if ((ep = find(start, last, name)) == 0)
		printf("%s does not exist in the .contents file\n", name);
	else
		ep->mode |= DELETE;
}

change(name)
char *name;
{
	register int i;
	int val;
	char *ans;
	struct entry *ep;

	if ((ep = find(start, last, name)) == 0) {
		printf("%s ? there is no such file in the .contents file! $*+:@#)&%\n", name);
		return;
	}
	if ((ep->mode & DELETE) != 0) {
		printf("%s was marked DELETE\n", name);
		return;
	}
	i = 0;
	for (;;) {
		if (feof(stdin)) {
			cfree(ans);
			return;
		}
		if (i < 0)
			printf("huh ? what's that again ?\n");
		pentry(ep, name);
		printf("enter field(mode, uid, gid or done):  ");
		if (getline(&ans, stdin) == 0)
			;
		if ((i = lookup(ans, fields)) < 0)
			continue;
		cfree(ans);
		switch (i) {
		case 0:
			printf("enter mode:  ");
			if (getline(&ans, stdin) == 0) {
				printf("Please re-enter\n");
				break;
			}
			sscanf(ans, "%o", &val);
			if (val < 0 || val > 07777) {
				printf("%o: illegal mode\n", val);
				break;
			}
			if (chmod(name, val) == -1) {
				printf("%s cannot chmod\n", name);
				break;
			}
			ep->mode = val;
			break;
		case 1:
			printf("enter uid:  ");
			if (getline(&ans, stdin) == 0) {
				printf("Please re-enter\n");
				break;
			}
			if ((val = atoi(ans)) < 0) {
				printf("%s: illegal uid\n", ans);
				break;
			}
			if (chown(name, val, ep->gid) == -1) {
				printf("%s: cannot chown\n", name);
				break;
			}
			ep->uid = val;
			break;
		case 2:
			printf("enter gid:  ");
			if (getline(&ans, stdin) == 0) {
				printf("Please re-enter\n");
				break;
			}
			if ((val = atoi(ans)) < 0) {
				printf("%s: illegal gid\n", ans);
				break;
			}
			if (chown(name, ep->uid, val) == -1) {
				printf("%s: cannot chown\n");
				break;
			}
			ep->gid = val;
			break;
		case 3:
			return;
		default:
			printf("pray and try again\n");
		}
		cfree(ans);
		i = 0;
	}
}

correct(name)
char *name;
{
	register int i;
	char *ans;
	struct entry *ep;
	struct stat st;

	if ((ep = find(start, last, name)) == 0) {
		printf("%s ? but its not in the .contents file !!!\n", name);
		return;
	}
	if ((ep->mode & DELETE) != 0) {
		printf("%s was marked DELETE, why don't you think it over first\n", name);
		return;
	}
	if (stat(name, &st) == -1) {
		printf("%s : cannot stat\n", name);
		return;
	}
	if ((st.st_mode & 07777) == ep->mode && ep->uid == st.st_uid && ep->gid == st.st_gid) {
		printf("%s: same in both .contents and directory\n", name);
		return;
	}
	i = 0;
	do {
		if (feof(stdin)) {
			printf("no correction\n");
			cfree(ans);
			return;
		}
		if (i < 0) {
			cfree(ans);
			printf("What ? Try again\n");
		}
		pentry(ep, name);
		printf("make correction (yes or no) ?  ");
		if (getline(&ans, stdin) == 0)
			;
		i = lookup(ans, yesno);
	} while (i < 0);
	cfree(ans);
	if (i) {
		if (chmod(ep->name, ep->mode) == -1)
			warn("%s: cannot chmod", ep->name);
		if (chown(ep->name, ep->uid, ep->gid) == -1)
			warn("%s: cannot chown", ep->name);
		pentry(ep, name);
	} else
		printf("no correction\n");
}

pentry(ep, name)
struct entry *ep;
char *name;
{
	struct stat st;

	if (stat(name, &st) == -1) {
		printf("%s: cannot stat\n", name);
		return;
	}
	printf("name %s\n", name);
	printf("Directory:\tmode: %4o\tuid: %3d\tgid: %3d\n", st.st_mode & 07777, st.st_uid, st.st_gid);
	printf(".contents:\tmode: %4o\tuid: %3d\tgid: %3d\n", ep->mode, ep->uid, ep->gid);
}

setup(dir, file)
char *dir, *file;
{
	int fd;

	mktmps();
	start = readc(file);
	last = ENDC;
	if ((fd = open(dir, 0)) == -1)
		fatal("cannot open specified directory");
	return (fd);
}

getname(name)
char *name;
{
	int i;

	if (dbuf.d_ino == 0 || dbuf.d_name[0] == '.' && (dbuf.d_name[1] == '.' || dbuf.d_name[1] == 0))
		return (0);
	for (i = 0; i < DIRSIZ; i++)
		name[i] = dbuf.d_name[i];
	name[DIRSIZ] = 0;
	return (1);
}

update(dir, file, inter)
char *dir, *file;
int inter;
{
	register struct entry *ep;
	register int fd, n;
	struct stat st;
	int updated, changed;
	char name[15];
	char cmd[80];

	fd = setup(dir, file);
	if (chdir(dir) == -1)
		fatal("cannot make '%s' the current directory", dir);
	while ((n = read(fd, &dbuf, sizeof(dbuf))) == sizeof(dbuf)) {
		if (getname(name) == 0)
			continue;
		if (stat(name, &st) == -1)
			warn("%s: cannot stat", name);
		if ((ep = find(start, last, name)) == 0) {
			printf("%s:\tshould not be in directory\n", name);
			if (inter == 1 && ask() == 0)
				printf("%s:\t[not updated]\n\n", name);
			else if (st.st_mode & S_IFDIR) {
				strcpy(cmd, "rm -rf ");
				strcat(cmd, name);
				system(cmd);
				printf("%s:\t[removed]\n\n", name);
			} else if (unlink(name) == -1)
				warn("%s: cannot remove", name);
			else
				printf("%s:\t[removed]\n\n", name);
			continue;
		}
		updated = changed = 0;
		if ((st.st_mode & 07777) != ep->mode) {
			changed = 1;
			printf("%s:\tmode is: %04o,  should be: %04o\n", name, st.st_mode & 07777, ep->mode);
			if (inter != 1 || ask() != 0) {
				if (chmod(name, ep->mode) == -1)
					printf("%s cannot chmod\n", name);
				else
					updated = 1;
			}
		}
		if (ep->uid != st.st_uid) {
			changed = 1;
			printf("%s:\tuid  is: %4u,  should be: %4u\n", name, st.st_uid, ep->uid);
			if (inter != 1 || ask() != 0) {
				if (chown(name, ep->uid, ep->gid) == -1)
					printf("%s cannot chown\n", name);
				else
					updated = 1;
			}
		}
		if (ep->gid != st.st_gid) {
			changed = 1;
			printf("%s:\tgid  is: %4u,  should be: %4u\n", name, st.st_gid, ep->gid);
			if (inter != 1 || ask() != 0) {
				if (chown(name, ep->uid, ep->gid) == -1)
					printf("%s cannot chown\n", name);
				else
					updated = 1;
			}
		}
		if (updated == 1) {
			if (stat(name, &st) == -1)
				warn("%s: cannot stat", name);
			printf("%s:\t[updated]\n\n", name);
		} else if (inter == 1 && changed == 1)
			printf("\n");
		ep->mode |= SEEN;
	}
	if (n == -1)
		fatal("read error on specified directory");
	for (ep = start; ep < last; ep++)
		if ((ep->mode & SEEN) == 0)
			printf("%s:\t[not in directory]\n", ep->name);
	close(fd);
}

ask()
{
	register int i;
	char *ans;

	i = 0;
	do {
		if (i < 0) {
			cfree(ans);
			printf("What ? Try again\n");
		}
		printf("Update directory (yes or no) ?  ");
		if (getline(&ans, stdin) == 0) {
			printf("\n");
			cfree(ans);
			clearerr(stdin);
		}
		i = lookup(ans, yesno);
	} while (i < 0);
	cfree(ans);
	return (i);
}

onintr()
{
	unlink(tmp[0].name);
	unlink(tmp[1].name);
	unlink(tmp[2].name);
	unlink(tmpname);
	exit(1);
}

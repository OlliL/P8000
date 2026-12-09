static char sccsid[] = "@[$]whois.c\t2.5  11/18/83 14:57:49 - 87wega3.2.";

/*
 * whois - the data base of the users of the system (/etc/whois, whois(5)): login name, actual name, office
 * phone, home phone, group, misc, separated by colons.
 *
 *	whois name ...		the entries of these login names (shell patterns allowed)
 *	whois -a name		the entry by the actual name
 *	whois -m		add or modify the entry of the caller
 *
 * WEGA 3.1 has no source of it: written from the binary (/usr/bin/whois); the names of the functions and
 * variables are guessed.
 */

#include <stdio.h>
#include <ctype.h>
#include <signal.h>
#include <sys/lockblk.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <pwd.h>
#include <grp.h>
#include <sys/dir.h>

#define LOGIN	0
#define ACTUAL	1

char	*calloc();
char	*copy();
char	*dirname();
char	*field();
char	*lookup();
char	*lower();
char	*newuser();
char	*oldname();
long	ftell();
int	intr();

char	*fields[] = {
	"Login name",
	"Actual user",
	"Office phone",
	"Home phone",
	"Group",
	"Misc",
	0
};
char	*yesno[] = {
	"No",
	"Yes",
	0
};
int	locked = 0;

char	*dbfile;
char	*copyfile;
char	*tempfile;
char	*lockfile;
FILE	*lfp;
FILE	*lfp2;
long	l1;
long	l2;
struct	lockblk lk;
FILE	*db;

char *
newuser(name)
char *name;
{
	register ans;
	char *line;

	ans = -1;
	printf("You don't exist in the whois database\n");
	while (ans != 0 && ans != 1) {
		printf("Would you like to be added (yes or no)? ");
		if (getline(&line, stdin)) {
			ans = which(line, yesno);
			cfree(line);
		}
	}
	if (ans == 1) {
		if ((line = calloc(1, strlen(name) + 6)) == 0)
			error('s', "cannot allocate memory");
		strcat(line, name);
		strcat(line, ":::::");
		return (line);
	}
	return (0);
}

hasmeta(s)
char *s;
{
	register char *q, *p;

	for (q = s; *q; q++)
		for (p = "*[]?"; *p; )
			if (*p++ == *q)
				return (1);
	return (0);
}

char *
copy(to, from)
register char *to, *from;
{
	while (*to++ = *from++)
		;
	return (--to);
}

cpfile(from, to)
char *from, *to;
{
	register FILE *in, *out;
	register c;

	if ((in = fopen(from, "r")) == NULL)
		error('S', "%s: cannot open", from);
	if ((out = fopen(to, "w")) == NULL)
		error('S', "%s: cannot open", to);
	for (c = getc(in); !feof(in); c = getc(in)) {
		if (ferror(in))
			error('S', "%s: error on input", from);
		putc(c, out);
		if (ferror(out))
			error('S', "%s: error on output", out);
	}
	fclose(in);
	fclose(out);
}

modify()
{
	char *entry, *line;
	int done, n, quit;
	char buf[512];
	char *name, *pw;
	int i;

	quit = 0;
	i = getuid();
	if (getpw(i, buf) == -1)
		printf("The password file says you don't exist");
	locked = 1;
	signal(SIGHUP, intr);
	signal(SIGQUIT, intr);
	signal(SIGINT, intr);
	lock();
	cpfile(dbfile, copyfile);
	if ((db = fopen(copyfile, "r")) == NULL)
		error('s', "Cannot open the database file\n");
	pw = field(buf, LOGIN);
	i = strlen(pw) + 1;
	if ((name = calloc(1, i)) == 0)
		error('s', "cannot allocate memory");
	copy(name, pw);
	if ((entry = lookup(0, name)) == 0 && (entry = newuser(name)) == 0) {
		warning('s', "No action taken");
		exit(-1);
	}
	while (!quit) {
		prentry(entry);
		printf("\nOK? (y or n) ");
		if (getline(&line, stdin) == 0)
			continue;
		n = which(line, yesno);
		cfree(line);
		if (n == 1)
			quit = 1;
		else if (n != 0)
			printf("Huh??\n");
		else {
		done = 0;
		while (!done) {
			printf("Field? ");
			if (getline(&line, stdin) == 0)
				continue;
			n = which(line, fields);
#ifdef SHIPPED
			/* the original prints these without the argument: %s is what r6 holds */
			if (n == -1)
				printf("%s: not a valid field\n", line);
			else if (n == -2)
				printf("%s: ambiguous field name\n", line);
#endif
			cfree(line);
			switch (n) {
			case -1:
#ifndef SHIPPED
				printf("%s: not a valid field\n");
#endif
				break;
			case LOGIN:
				warning('s', "You cannot modify the login name field");
				break;
			case -2:
#ifndef SHIPPED
				printf("%s: ambiguous field name\n");
#endif
				break;
			default:
				printf("\n%-20s", fields[n]);
				if (getline(&line, stdin) == 0)
					setfield(&entry, n, "");
				else {
					setfield(&entry, n, line);
					cfree(line);
				}
				done = 1;
			}
		}
		}
	}
	update(entry, name);
	unlink(lockfile);
}

init()
{
	register char *p, *q, *r;
	register FILE *fp;
	char *line;
	char *d;

	setstr(&dbfile, "/etc/whois", 0);
	setstr(&lockfile, "/etc/passwd.tmp", 0);
	if ((fp = fopen("/etc/local", "r")) != NULL) {
		for (getline(&line, fp); !feof(fp); getline(&line, fp)) {
			if (ferror(fp))
				error('S', "%s: error on input", "/etc/local");
			p = line;
			q = p;
			while (!isspace(*p))
				p++;
			*p = '\0';
			while (isspace(*++p))
				;
			r = p;
			if (strcmp("whoisfile", q) == 0)
				setstr(&dbfile, r, 0);
			else if (strcmp("lock", q) == 0)
				setstr(&lockfile, r, 0);
			cfree(line);
		}
		fclose(fp);
	}
	d = dirname(dbfile);
	setstr(&copyfile, d, "whois.copy");
	d = dirname(dbfile);
	setstr(&tempfile, d, "whois.temp");
}

char *
dirname(path)
char *path;
{
	static char *dir;
	register char *p;

	if (dir)
		cfree(dir);
	if ((dir = calloc(1, strlen(path) + 1)) == 0)
		error('s', "cannot allocate memory");
	strcpy(dir, path);
	for (p = dir; *p; p++)
		;
	for (; p >= dir; p--)
		if (*p == '/')
			break;
	*++p = '\0';
	return (dir);
}

prentry(entry)
char *entry;
{
	char *p;

	p = field(entry, LOGIN);
	printf("\n%-20s%s\n", fields[0], p);
	p = field(entry, 1);
	printf("    %-16s%s\n", fields[1], p);
	p = field(entry, 2);
	printf("    %-16s%s\n", fields[2], p);
	p = field(entry, 3);
	printf("    %-16s%s\n", fields[3], p);
	p = field(entry, 4);
	printf("    %-16s%s\n", fields[4], p);
	p = field(entry, 5);
	printf("    %-16s%s\n", fields[5], p);
}

rdline(buf, size, fp, c)
char *buf;
int size;
register FILE *fp;
char c;
{
	register char *p;

	p = buf;
	for (;;) {
		*p = getc(fp);
		if (c == '\\' && *p == '\n') {
			p--;
			continue;
		}
		if (*p == '\n' || feof(fp))
			break;
		if (ferror(fp))
			error('s', "error on input");
		if (p >= buf + size)
			error('s', "input line too long");
		c = *p++;
	}
	do
		p--;
	while (*p == ' ' || *p == '\t');
	*++p = '\0';
	return (strlen(buf));
}

error(type, fmt, arg, arg2)
char type;
char *fmt, *arg, *arg2;
{
	switch (type) {
	case 's':
		fprintf(stderr, fmt);
		break;
	case 'S':
		fprintf(stderr, fmt, arg);
		break;
	default:
		fprintf(stderr, "bad error call");
	}
	fprintf(stderr, "\n");
	if (locked)
		unlink(lockfile);
	exit(-1);
}

char *
lower(s)
char *s;
{
	char *p, *q;
	register n;

	n = strlen(s) + 1;
	if ((p = calloc(1, n)) == 0)
		error('s', "cannot allocate memory");
	copy(p, s);
	for (q = p; *q; q++)
		if (*q >= 'A' && *q <= 'Z')
			*q += 'a' - 'A';
	return (p);
}

char *
field(entry, n)
char *entry;
int n;
{
	static char *buf;
	register char *p, *q;
	register i;

	p = entry;
	for (i = 0; i < n; i++)
		while (*p++ != ':')
			;
	q = p;
	for (i = 1; *q != ':' && *q; q++)
		i++;
	if (buf)
		cfree(buf);
	if ((buf = calloc(1, i + 1)) == 0)
		error('s', "cannot allocate memory");
	q = buf;
	while (*p != ':' && *p)
		*q++ = *p++;
	*q = '\0';
	return (buf);
}

getline(pp, fp)
char **pp;
FILE *fp;
{
	register n;
	char c, prev;
	long pos;

	while ((c = getc(fp)) == ' ' || c == '\t')
		;
	if (c == '\n' && fp != stdin)
		error('s', "blank line encountered - not allowed");
	if (feof(fp))
		return (0);
	if (ferror(fp))
		error('s', "error on input");
	ungetc(c, fp);
	prev = 0;
	pos = ftell(fp);
	if (fp == stdin) {
		*pp = calloc(1, 513);
		if (*pp == 0)
			error('s', "cannot allocate memory");
		return (rdline(*pp, 513, fp, prev));
	}
	n = 0;
	for (;;) {
		c = getc(fp);
		if (prev == '\\' && c == '\n')
			continue;
		if (c == '\n' || feof(fp))
			break;
		if (ferror(fp))
			error('s', "error on input");
		prev = c;
		n++;
	}
	if (fseek(fp, pos, 0) == -1)
		error('s', "cannot reposition input file");
	*pp = calloc(1, n + 1);
	if (*pp == 0)
		error('s', "cannot allocate memory");
	return (rdline(*pp, n + 1, fp, 0));
}

char *
lookup(flag, name)
int flag;
char *name;
{
	register char *f, *x;
	char *lname, *lf, *line;

	getline(&line, db);
	lname = lower(name);
	while (!feof(db)) {
		if (ferror(db))
			error('s', "error on input");
		f = field(line, flag == ACTUAL ? ACTUAL : LOGIN);
		lf = lower(f);
		if (gmatch(lf, lname)) {
			cfree(lname);
			cfree(lf);
			return (line);
		}
		cfree(lf);
		cfree(line);
		getline(&line, db);
	}
	return (0);
}

intr()
{
	signal(SIGHUP, SIG_IGN);
	signal(SIGQUIT, SIG_IGN);
	signal(SIGINT, SIG_IGN);
	unlink(tempfile);
	unlink(copyfile);
	unlink(lockfile);
	unlock();
	fprintf(stderr, "Interrupted -- no changes made\n");
	exit(-1);
}

tolow(c)
register c;
{
	if (c >= 'A' && c <= 'Z')
		c += 'a' - 'A';
	return (c);
}

main(argc, argv)
int argc;
char *argv[];
{
	register i;
	int uid;

	init();
	if (argv[1][0] == '-') {
		switch (argv[1][1]) {
		case 'm':
			if (argc > 2) {
				warning('s', "Usage: whois -m");
				exit(-1);
			}
			modify();
			unlock();
			break;
		case 'a':
			uid = getuid();
			setuid(uid);
			if (argc != 3) {
				warning('s', "Usage: whois -a name");
				exit(-1);
			}
			if ((db = fopen(dbfile, "r")) == NULL)
				error('s', "Cannot open the database file\n");
			find(ACTUAL, argv[2]);
			fclose(db);
			break;
		default:
			warning('c', argv[1][1], "-%c: unknown flag");
			exit(-1);
			break;
		}
	} else {
		uid = getuid();
		setuid(uid);
		if ((db = fopen(dbfile, "r")) == NULL)
			error('s', "Cannot open the database file\n");
		if (argc == 1) {
			warning('s', "Usage: whois [ [ -m ] [ -a name ] name ]");
			warning('s', "flags: -m\tmodify your record");
			error('s', "        a\tkey on actual name rather than login name");
		} else
			for (i = 1; i < argc; i++)
				find(LOGIN, argv[i]);
		fclose(db);
	}
	exit(0);
}

which(word, list)
char *word;
char **list;
{
	register i, n, k;

	n = 0;
	for (i = 0; list[i]; i++)
		if (prefix(word, list[i])) {
			n++;
			k = i;
		}
	if (n == 0)
		k = -1;
	else if (n > 1)
		k = -2;
	return (k);
}

char *
oldname(path)
char *path;
{
	static char *buf;
	register char *p, *q;
	register n;

	if (buf)
		cfree(buf);
	n = strlen(path) + 2;
	if ((buf = calloc(1, n)) == 0)
		error('s', "cannot allocate memory");
	p = copy(buf, dirname(path));
	*p++ = 'o';
	for (q = path; *q; q++)
		;
	do
		q--;
	while (*q != '/');
	copy(p, ++q);
	return (buf);
}

find(flag, name)
int flag;
char *name;
{
	register char *e;
	int unused;

	if (fseek(db, 0L, 0) == -1)
		error('s', "cannot reposition input");
	if (hasmeta(name)) {
		while (!feof(db))
			if (e = lookup(flag, name)) {
				prentry(e);
				cfree(e);
			}
	} else if ((e = lookup(flag, name)) == 0)
		warning('S', name, "%s: No such user");
	else {
		prentry(e);
		cfree(e);
	}
}

mv(from, to)
char *from, *to;
{
	unlink(to);
	if (link(from, to) == -1)
		error('s', "can't link");
	if (unlink(from) == -1)
		error('s', "can't unlink");
}

setfield(pe, n, val)
char **pe;
int n;
char *val;
{
	register i;
	register char *q, *p;
	char *new;

	i = strlen(*pe) + strlen(val) + 2;
	if ((new = calloc(1, i)) == 0)
		error('s', "cannot allocate memory");
	q = new;
	p = *pe;
	for (i = 0; i < n; i++)
		while ((*q++ = *p++) != ':')
			;
	q = copy(q, val);
	while (*p && *p != ':')
		p++;
	if (*p++ != '\0') {
		*q++ = ':';
		while (*q++ = *p++)
			;
	}
	cfree(*pe);
	*pe = new;
}

int	any(), update(), warning(), gmatch(), lock(), unlock(), chown(), chmod();

setstr(pp, a, b)
char **pp;
char *a, *b;
{
	register n;
	register char *p;

	if (*pp)
		cfree(*pp);
	n = strlen(a) + 1;
	if (b)
		n += strlen(b);
	*pp = calloc(1, n);
	if (*pp == 0)
		error('s', "cannot allocate memory");
	p = copy(*pp, a);
	if (b)
		copy(p, b);
}

any(s, c)
register char *s;
register c;
{
	while (*s)
		if (c == *s++)
			return (1);
	return (0);
}

prefix(a, b)
register char *a, *b;
{
	if (*a == '\0')
		return (0);
	while (*a)
		if (tolow(*a++) != tolow(*b++))
			return (0);
	return (1);
}

/*
 * Twelve unused externs: the cparse table entries the vm words of update
 * need (increment 171, compare/whois/findings.json).
 */
extern int	w0, w1, w2, w3, w4, w5, w6, w7, w8, w9, w10, w11;

update(entry, name)
char *entry, *name;
{
	register char *f;
	char found;
	FILE *fp;
	char *line;
	char *old;

	found = 0;
	if ((fp = fopen(tempfile, "w")) == NULL)
		error('s', "cannot open temporary copy file");
	if (fseek(db, 0L, 0) == -1)
		error('s', "cannot reposition database file");
	getline(&line, db);
	if (feof(db))
		fprintf(fp, "%s\n", entry);
	else
		while (!feof(db)) {
			if (ferror(db))
				error('s', "error on input");
			f = field(line, LOGIN);
			if (strcmp(name, f) == 0) {
				found++;
				fprintf(fp, "%s\n", entry);
			} else
				fprintf(fp, "%s\n", line);
			cfree(line);
			getline(&line, db);
		}
	if (!found)
		fprintf(fp, "%s\n", entry);
	fclose(db);
	fclose(fp);
	signal(SIGHUP, SIG_IGN);
	signal(SIGQUIT, SIG_IGN);
	signal(SIGINT, SIG_IGN);
	old = oldname(dbfile);
	mv(dbfile, old);
	mv(tempfile, dbfile);
	chown(dbfile, 3);
	chmod(dbfile, 0644);
	old = oldname(dbfile);
	chown(old, 3);
	unlink(tempfile);
	unlink(copyfile);
}

warning(type, s1, s2, s3)
char type;
char *s1, *s2, *s3;
{
	switch (type) {
	case 's':
		fprintf(stderr, s1);
		break;
	case 'S':
	case 'c':
		fprintf(stderr, s2, s1);
		break;
	default:
		fprintf(stderr, "bad warning call");
	}
	fprintf(stderr, "\n");
}

gmatch(s, p)
register char *s, *p;
{
	char scc, lc;
	int ok;
	char c, cc;

	for (;;) {
		scc = *s++;
		scc &= 0177;
		switch (c = *p++) {
		case '[':
			ok = 0;
			lc = 0377;
			while (cc = *p++) {
				if (cc == ']') {
					if (ok)
						break;
					return (0);
				}
				if (cc == '-') {
					if (lc <= scc && scc <= *p++)
						ok++;
				} else if (scc == (lc = cc))
					ok++;
			}
			if (cc == 0)
				printf("Missing ]");
			continue;
		case '*':
			if (*p == 0)
				return (1);
			--s;
			while (*s) {
				if (gmatch(s, p))
					return (1);
				s++;
			}
			return (0);
		case 0:
			return ((char)(scc == 0));
		default:
			if ((c & 0177) != scc)
				return (0);
			continue;
		case '?':
			if (scc)
				continue;
			return (0);
		}
	}
}

lock()
{
	lk.lkwhnce = 0;
	lk.lklen = 0L;
	lk.lkoff = 0L;
	if ((lfp = fopen(dbfile, "a")) == NULL)
		error('s', "can't open database");
	if ((l1 = lkdata(fileno(lfp), LKEXCLUSIVE | LKEXP, &lk)) == -1L)
		error('s', "database is being modified by another user: please try later");
	if ((lfp2 = fopen(copyfile, "a")) == NULL)
		unlock(-1);
	if ((l2 = lkdata(fileno(lfp2), LKEXCLUSIVE | LKEXP, &lk)) == -1L)
		unlock(-1);
}

unlock(n)
{
	if ((l1 = unlk(fileno(lfp), LKEXP | LKNOBLOCK, &lk)) == -1L)
		error('s', "database can't be unlocked");
	if ((l2 = unlk(fileno(lfp2), LKEXP | LKNOBLOCK, &lk)) == -1L)
		error('s', "database can't be unlocked");
}

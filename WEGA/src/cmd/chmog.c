static char sccsid[] = "@[$]chmog.c\t1.3  03/25/83 08:31:22 - 87wega3.2";

#include <stdio.h>
#include <pwd.h>
#include <grp.h>

int mode, uid, gid;

struct passwd *getpwnam();
struct group *getgrnam();
char *strrchr();

main(argc, argv)
int argc;
char **argv;
{
	char *p;

	argv[argc] = 0;
	if ((p = strrchr(argv[0], '/')) == 0)
		p = argv[0];
	else
		p++;
	if (strcmp(p, "chmog") == 0) {
		if (argc < 5)
			error("Usage: chmog mode owner group files...");
		chmog(++argv);
	} else if (strcmp(p, "chog") == 0) {
		if (argc < 4)
			error("Usage: chog owner group files...");
		change(++argv, -2);
	} else
		error("huh?, command not understood");
	exit(0);
}

chmog(argv)
char **argv;
{
	if (number(*argv, &mode, 8) == -1)
		error("%s: is an illegal mode", *argv);
	change(++argv, 1);
}

change(argv, flag)
char **argv;
int flag;
{
	register char **ap;
	struct passwd *pw;
	struct group *gr;

	if (number(*argv, &uid, 10) == -1) {
		if ((pw = getpwnam(*argv)) == 0)
			error("%s: Unknown user", *argv);
		uid = pw->pw_uid;
	}
	if (number(argv[1], &gid, 10) == -1) {
		if ((gr = getgrnam(argv[1])) == 0)
			error("%s: Unknown group", argv[1]);
		gid = gr->gr_gid;
	}
	argv++;
	argv++;
	for (ap = argv; *ap; ap++) {
		if (flag == 1 && chmod(*ap, mode) == -1)
			perror(*ap);
		else if (chown(*ap, uid, gid) == -1)
			perror(*ap);
		else
			continue;
	}
}

number(s, p, base)
char *s;
int *p, base;
{
	int i, n;
	char c;

	n = 0;
	i = 0;
	while ((c = s[i++]) != 0) {
		if (c < '0' || c > '0' + base - 1)
			return (-1);
		n *= base;
		n += c - '0';
	}
	*p = n;
}

error(fmt, a1, a2, a3)
char *fmt;
{
	fprintf(stderr, fmt, a1, a2, a3);
	fprintf(stderr, "\n");
	exit(-1);
}

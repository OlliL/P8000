static char sccsid[] = "@[$]ttyconfig.c\t1.7  11/18/83 15:15:43 - 87wega3.2";

#include <stdio.h>
#include <sys/param.h>
#include <sys/dir.h>
#include <sys/stat.h>
#include <sgtty.h>
#include <utmp.h>

#define NDEV	2		/* the serial boards */
#define NLINE	32		/* lines per board */
#define GETMDM	0x7413		/* mdmctl: read the modem lines of a board */
#define SETMDM	0x7414		/* mdmctl: set them */

char majors[NDEV] = { 8, 23 };
char names[NDEV][NLINE][16];	/* the names in /dev, by board and minor number */
long modems[NDEV];		/* a bit per line: 1 modem, 0 terminal; -1 no board */

extern char *optarg;
char *calloc(), *strtok();

main(argc, argv)
int argc;
char **argv;
{
	register i;

	readdev();
	for (i = 0; i < NDEV; i++)
		if (mdmctl(GETMDM, &modems[i], majors[i]) == -1)
			modems[i] = -1;
	if (argc == 1)
		show(modems);
	else
		options(argc, argv);
	exit(0);
}

options(argc, argv)
int argc;
char **argv;
{
	register i;
	char c;

	while ((c = getopt(argc, argv, "m:t:")) != EOF)
		switch (c) {
		case 'm':
			set(1, optarg);
			break;
		case 't':
			set(0, optarg);
			break;
		default:
			error("Usage: ttyconfig [ -m terminals ] [-t terminals ]");
		}
	for (i = 0; i < NDEV; i++)
		mdmctl(SETMDM, &modems[i], majors[i]);
}

set(mode, arg)
int mode;
char *arg;
{
	register range, n;
	char *p, *copy;
	int dev, line, lo, hi, len;

	range = 0;
	len = strspn(arg, "0123456789,-");
	if (strlen(arg) != len)
		error("Invalid option argument: %s", arg);
	len = strlen(arg) + 1;
	copy = calloc(1, len);
	strcpy(copy, arg);
	p = strtok(arg, "-,");
	do {
		if (p == 0)
			continue;
		if (copy[strlen(p) + (p - arg)] == '-') {
			lo = atoi(p);
			range = 1;
		} else if (range == 1) {
			hi = atoi(p);
			if (lo < 0)
				error("Terminal numbers are >= 0");
			for (n = lo; n <= hi; n++)
				if (lookup(n, &dev, &line))
					fprintf(stderr, "tty%d: No such device\n", n);
				else if (mode == 1)
					modems[dev] |= 1L << line;
				else
					modems[dev] &= ~(1L << line);
			range = 0;
		} else {
			n = atoi(p);
			if (n < 0)
				error("Terminal numbers are >= 0");
			if (lookup(n, &dev, &line))
				fprintf(stderr, "tty%s: No such device\n", p);
			else if (mode == 1)
				modems[dev] |= 1L << line;
			else
				modems[dev] &= ~(1L << line);
		}
	} while ((p = strtok(0, "-,")) != 0);
	free(copy);
}

show(m)
long *m;
{
	register j, i, found;
	int col;

	found = 0;
	col = 16;
	printf("Modem ports:    ");
	for (i = 0; i < NDEV; i++) {
		if (m[i] == -1)
			continue;
		for (j = 0; j < NLINE; j++)
			if (names[i][j][0] && (m[i] >> j) & 1) {
				found = 1;
				print(&col, names[i][j]);
			}
	}
	if (!found)
		printf("none");
	found = 0;
	col = 16;
	printf("\nTerminal ports: ");
	for (i = 0; i < NDEV; i++) {
		if (m[i] == -1)
			continue;
		for (j = 0; j < NLINE; j++)
			if (names[i][j][0] && ((m[i] >> j) & 1) == 0) {
				found = 1;
				print(&col, names[i][j]);
			}
	}
	if (!found)
		printf("none");
	printf("\n");
}

print(col, s)
int *col;
char *s;
{
	register i;

	*col += strlen(s) + 1;
	if (*col > 72) {
		printf("\n");
		for (i = 0; i < 16; i++)
			printf(" ");
		*col = strlen(s) + 17;
	}
	printf("%s ", s);
}

error(fmt, a1, a2, a3, a4)
char *fmt;
{
	fprintf(stderr, fmt, a1, a2, a3, a4);
	fprintf(stderr, "\n");
	exit(1);
}

readdev()
{
	struct direct d;
	struct stat st;
	register fd, i;
	char name[16];

	if ((fd = open("/dev", 0)) == -1)
		error("Cannot open /dev");
	chdir("/dev");
	while (read(fd, &d, sizeof d) == sizeof d) {
		if (d.d_ino == 0)
			continue;
		strncpy(name, d.d_name, DIRSIZ);
		name[DIRSIZ] = 0;
		if (stat(name, &st) == -1)
			continue;
		if ((st.st_mode & S_IFMT) != S_IFCHR)
			continue;
		for (i = 0; i < NDEV; i++)
			if (major(st.st_rdev) == majors[i])
				strcpy(names[i][minor(st.st_rdev)], name);
	}
	close(fd);
}

lookup(n, dev, line)
int n, *dev, *line;
{
	register i, j;
	char buf[16];

	strcpy(buf, "tty");
	sprintf(buf + 3, "%d", n);
	for (i = 0; i < NDEV; i++)
		for (j = 0; j < NLINE; j++)
			if (strcmp(names[i][j], buf) == 0)
				goto found;
	return (1);
found:
	*line = j;
	*dev = i;
	return (0);
}

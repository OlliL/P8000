#ifdef TEXT
#ifdef NF
static char sccsid[] = "@[$]backend.c\t2.7  05/31/83 10:52:34 - 87wega3.2";
#else
static char sccsid[] = "@[$]backend.c\t2.7  03/23/83 09:12:29 - 87wega3.2";
#endif
#else
#ifdef NF
static char sccsid[] = "@[$]backend.c\t2.6  01/24/83 10:40:09 - 87wega3.2";
#else
static char sccsid[] = "@[$]backend.c\t2.5  11/22/82 10:25:05 - 87wega3.2";
#endif
#endif
#ifndef NF
#ifndef TEXT
#define V25	/* backend.c 2.5 (lp, lp_ban) */
#endif
#endif
#include <stdio.h>
#include <ctype.h>
#include <spool.h>
#include <sys/stat.h>
#include <setret.h>

char	from[32] = "";
char	file[32] = "";
char	dest[32] = "";
char	stime[32] = "";
char	title[32] = "";
int	copies = 1;
int	bflag = 0;
int	Bflag = 0;
int	tabs = 8;
int	changed = 0;
#ifdef TEXT
char	sttyargs[64] = "";
#endif
char	*progname = 0;
ret_buf	jb = 0;
long	pos = 0;
long	total = 0;
int	line = 1;
int	page = 0;
int	savepage = 0;
int	startpage = 0;
long	chars = 1;
long	savechars = 1;
long	startchars = 1;
FILE	*in = 0;
FILE	*out = 0;

#ifndef TEXT
char	chrtab[][16];
#endif
char	*ctime();
long	ftell();
int	quit(), backsp(), restart();

main(argc, argv)
char **argv;
{
	int n;
	struct stat st;
	struct Dstat dummy;

#ifdef V25
top:
#endif
	progname = *argv++;
	while (--argc) {
		if (n = setopt(*argv, argc == 1 ? 0 : argv[1])) {
			argv += n;
			argc -= n - 1;
		} else
			exit(-1);
	}
#ifdef TEXT
	if (sttyargs[0])
		dostty();
#endif
	signal(SIGHUP, SIG_IGN);
	signal(SIGINT, SIG_IGN);
	signal(SIGQUIT, SIG_IGN);
	signal(SIGALRM, SIG_IGN);
	signal(SIGRES, SIG_IGN);
	signal(SIGBACK, SIG_IGN);
	signal(SIGTERM, quit);
	in = fdopen(RFFD, "r");
	out = fdopen(SFFD, "w");
	if (bflag)
		banner();
	if (Bflag) {
		fflush(out);
		fclose(in);
		exit(0);
	}
	dummy.Dpercentd = 0;
	dummy.Dpgsdone = 0;
	lseek(STATUSFD, OFFSET(dummy, Dpgsdone), 0);
	if (write(STATUSFD, &dummy.Dpgsdone, sizeof(int)) != sizeof(int))
		;
	fstat(RFFD, &st);
	total = copies * st.st_size;
	if (total == 0)
		total = -1L;
	while (copies--)
		bsopt();
	fflush(out);
	fclose(in);
	exit(0);
}

setopt(arg, next)
char *arg, *next;
{
	int n;
	char *p;
#ifdef TEXT
	char *q;
#endif

	p = arg;
	while (*arg == ' ' || *arg == '\t' || *arg == '\n' || *arg == '\r')
		arg++;
	if (*arg == '-') {
		arg++;
		if (arg[1] != 0)	/* not if (arg[1] == 0) { ... }: the value of the switch then takes r2 as in the original */
			return(0);
		{
			n = 1;
			switch (*arg) {
			case 'b':
				bflag = 1;
				break;
			case 'B':
				Bflag = 1;
				break;
			case 'c':
				n = 2;
				if (sscanf(next, "%d", &copies) != 1)
					return(0);
				break;
			case 'd':
				n = 2;
				strncpy(dest, next, 31);
				dest[31] = 0;
				break;
			case 'f':
				n = 2;
				strncpy(file, next, 31);
				file[31] = 0;
				break;
			case 'F':
				n = 2;
				strncpy(from, next, 31);
				from[31] = 0;
				break;
			case 's':
				n = 2;
				strncpy(stime, next, 31);
				stime[31] = 0;
				break;
			case 't':
				n = 2;
#ifdef TEXT
				strncpy(title, next, 31);
				title[30] = 0;
				for (q = title; *q; q++)
					;
				*q++ = ' ';
				*p = 0;
#endif
#ifdef BANNER
				strncpy(title, next, 32);
				title[31] = 0;
#endif
				break;
#ifdef TEXT
			case 'T':
				n = 2;
				strncpy(sttyargs, next, 63);
				sttyargs[31] = 0;
				break;
#endif
			default:
				return(0);
			}
			while (*p)
				*p++ = ' ';
			if (n == 2)
				for (p = next; *p; p++)
					*p = ' ';
			return(n);
		}
	}
	return(0);
}

char	ff = '\f';
int	first = 1;

#define BSIZE 256

#ifdef V25
int size2, size1;
char b1[BSIZE], b2[BSIZE];
#else
char b1[BSIZE], b2[BSIZE];
int size1, size2;
#endif

bsopt()
{
	int cp, c;
	struct Dstat dummy;

	if (first)
		first = 0;
	else {
		putc(ff, out);
		page++;
		line = 1;
	}
	fseek(in, 0L, 0);
	pos = 0L;
	startpage = savepage = page;
	startchars = savechars = chars;
	setret(jb);
	signal(SIGRES, restart);
	signal(SIGBACK, backsp);
	size1 = size2 = cp = 0;
	while ((c = getc(in)) != EOF) {
		chars++;
#ifdef NF
		if (isascii(c) && !isspace(c) && c != '\b') {
#else
		if (isprint (c)) {
#endif
			if (cp < BSIZE) {
				if (cp >= size1 || b1[cp] == ' ') {
					while (cp >= size1)
						b1[size1++] = ' ';
				} else {
					if (cp < size2 && b2[cp] != ' ')
						pr2();
					while (cp >= size2)
						b2[size2++] = ' ';
					b2[cp] = b1[cp];
				}
				b1[cp++] = c;
			}
		} else {
			switch (c) {

			case ' ':
				cp++;
				break;
			
			case '\b':
				if (cp)
					cp--;
				break;

			case '\t':
				cp = (cp + tabs) & -tabs;
				break;

			case '\r':
				cp = 0;
				break;

			case '\n':
			case '\f':
				pr2();
				pr1();
				putc(c, out);
				size1 = cp = 0;
				if (c == '\n') {
					if (++line > 66) {
						pos = ftell(in);
						page++;
						savepage = page;
						savechars = chars;
						line = 1;
						changed++;
					}
				} else {
					pos = ftell(in);
					page++;
					savepage = page;
					savechars = chars;
					changed++;
					line = 1;
					page++;
				}
				if (changed) {
					if (total == -1L)
						dummy.Dpercentd = -1;
					else
						dummy.Dpercentd = (chars * 100) / total;
					dummy.Dpgsdone = page;
					lseek(STATUSFD, OFFSET(dummy, Dpercentd), 0);
					if (write(STATUSFD, &dummy.Dpercentd, sizeof(int)) != sizeof(int))
						;
					lseek(STATUSFD, OFFSET(dummy, Dpgsdone), 0);
					if (write(STATUSFD, &dummy.Dpgsdone, sizeof(int)) != sizeof(int))
						;
					changed = 0;
				}
				break;
			}
		}
	}
	pr2();
	pr1();
}

pr1()
{
	char *p, *lim;

	p = b1;
	lim = p + size1;
	while (p < lim)
		putc(*p++, out);
	size1 = 0;
}

pr2()
{
	char *p, *lim;

	p = b2;
	lim = p + size2;
	if (p < lim) {
		do
			putc(*p++, out);
		while (p < lim);
		putc('\r', out);
	}
	size2 = 0;
}

#ifdef TEXT
banner()
{
	long timeb;
	char *p;
	int i;
	char line[59], tmpl[59];

	putc(ff, out);
	sitefile(0, 4);
	i = 0;
	while (i++ < 3)
		putc('\n', out);
	p = Bflag ? "NO FILE " : title;
	if (*p)
		sitefile(p, 10);
	else {
		i = 0;
		while (i++ < 10)
			putc('\n', out);
	}
	fprintf(out, "\n\n\n\n\n\n\nOUTPUT FOR %s\n\n\n\n", *dest ? dest : from);
	tmpl[0] = '*';
	for (i = 1; i <= 56; i++)
		tmpl[i] = ' ';
	tmpl[57] = '*';
	tmpl[58] = 0;
	i = 0;
	while (i++ <= 57)
		putc('*', out);
	putc('\n', out);
	strcpy(line, tmpl);
	fprintf(out, line);
	putc('\n', out);
	sprintf(&line[2], "***** wega PRINTER SPOOLER *****");
	for (p = &line[2]; *p++; )
		;
	*--p = ' ';
	fprintf(out, line);
	putc('\n', out);
	strcpy(line, tmpl);
	fprintf(out, line);
	putc('\n', out);
	sprintf(&line[2], "      FROM: %s", *from ? from : "wega LPS");
	for (p = &line[2]; *p++; )
		;
	*--p = ' ';
	fprintf(out, line);
	putc('\n', out);
	strcpy(line, tmpl);
	sprintf(&line[2], "      TO:   %s", *dest ? dest : from);
	for (p = &line[2]; *p++; )
		;
	*--p = ' ';
	fprintf(out, line);
	putc('\n', out);
	strcpy(line, tmpl);
	sprintf(&line[2], "      FILE: %s %s", file, Bflag ? "(file not found)" : "");
	for (p = &line[2]; *p++; )
		;
	*--p = ' ';
	fprintf(out, line);
	putc('\n', out);
	strcpy(line, tmpl);
	sprintf(&line[2], "      TIME SPOOLED: %s", *stime ? stime : "unknown");
	for (p = &line[2]; *p++; )
		;
	*--p = ' ';
	fprintf(out, line);
	putc('\n', out);
	strcpy(line, tmpl);
	time(&timeb);
	sprintf(&line[2], "      TIME PRINTED: %s", ctime(&timeb));
	for (p = &line[2]; *p++; )
		;
	*--p = ' ';
	*--p = ' ';
	fprintf(out, line);
	putc('\n', out);
	strcpy(line, tmpl);
	fprintf(out, line);
	putc('\n', out);
	i = 0;
	while (i++ <= 57)
		putc('*', out);
	i = 0;
	while (i++ < 7)
		putc('\n', out);
	if (*title)
		sitefile(title, 10);
	else {
		i = 0;
		while (i++ < 10)
			putc('\n', out);
	}
	i = 55;
	while (i++ < 62)
		putc('\n', out);
	sitefile(0, 4);
}

dostty()
{
	char *args[50];
	char *p;
	int i;
	int status;
	int pid;

	dup2(SFFD, 0);
	args[0] = "stty";
	i = 0;
	for (p = sttyargs; *p == ' ' || *p == '\t' || *p == '\n' || *p == '\r'; p++)
		;
	while (i++ <= 50) {
		if (*p) {	/* not if (*p == 0) break;: the original keeps p in r2 for args[i] = p */
			args[i] = p;
			for (; *p; p++)
				if (*p == ' ' || *p == '\t' || *p == '\n' || *p == '\r')
					break;
			*p = 0;
			while (*++p == ' ' || *p == '\t' || *p == '\n' || *p == '\r')
				;
		} else
			break;
	}
	args[i++] = 0;
	if ((pid = fork()) == 0) {
		freopen("/dev/null", "w", stderr);
		execv("/bin/stty", args);
		execv("/usr/bin/stty", args);
	} else {
		if (pid == -1)
			exit(-3);
		if (wait(&status) == -1)
			exit(-1);
		close(0);
		if (status)
			exit(-1);
	}
}

#else
#ifdef BANNER
banner()
{
	long timeb;
	char *s, *p, *sp;
	int i, j, t, lsw;
	char line[121], tmpl[121];

	putc(ff, out);
	sitefile(0, 4);
	s = *dest ? dest : from;
	for(lsw=0; s[lsw] && lsw<5; lsw++);
	fprintf(out, "\n\n\n\n\n");
	for (i=0; i<16; i++) {
		if(lsw < 5)
			fprintf(out, "                ");
		for (sp=s; *sp; sp++) {
			if (*sp<' '|| *sp >'}')
				continue;
			fprintf(out, "  ");
			t = chrtab[*sp - ' '][i];
			for (j=7; j>=0; j--)
				if ((t>>j) & 01)
					putc('X', out);
				else
					putc(' ', out);
		}
		putc('\n', out);
	}
	fprintf(out, "\n\n\n");
	tmpl[0] = '*';
	for (i = 1; i <= 118; i++)
		tmpl[i] = ' ';
	tmpl[119] = '*';
	tmpl[120] = 0;
	i = 0;
	while (i++ <= 119)
		putc('*', out);
	putc('\n', out);
	strcpy(line, tmpl);
	fprintf(out, line);
	putc('\n', out);
	sprintf(&line[2], "***** wega PRINTER SPOOLER *****");
	for (p = &line[2]; *p++; )
		;
	*--p = ' ';
	fprintf(out, line);
	putc('\n', out);
	strcpy(line, tmpl);
	fprintf(out, line);
	putc('\n', out);
	sprintf(&line[2], "      FROM: %s", *from ? from : "wega LPS");
	for (p = &line[2]; *p++; )
		;
	*--p = ' ';
	fprintf(out, line);
	putc('\n', out);
	strcpy(line, tmpl);
	sprintf(&line[2], "      TO:   %s", *dest ? dest : from);
	for (p = &line[2]; *p++; )
		;
	*--p = ' ';
	fprintf(out, line);
	putc('\n', out);
	strcpy(line, tmpl);
	sprintf(&line[2], "      FILE: %s %s", file, Bflag ? "(file not found)" : "");
	for (p = &line[2]; *p++; )
		;
	*--p = ' ';
	fprintf(out, line);
	putc('\n', out);
	strcpy(line, tmpl);
	sprintf(&line[2], "      TIME SPOOLED: %s", *stime ? stime : "unknown");
	for (p = &line[2]; *p++; )
		;
	*--p = ' ';
	fprintf(out, line);
	putc('\n', out);
	strcpy(line, tmpl);
	time(&timeb);
	sprintf(&line[2], "      TIME PRINTED: %s", ctime(&timeb));
	for (p = &line[2]; *p++; )
		;
	*--p = ' ';
	*--p = ' ';
	fprintf(out, line);
	putc('\n', out);
	strcpy(line, tmpl);
	fprintf(out, line);
	putc('\n', out);
	i = 0;
	while (i++ <= 119)
		putc('*', out);
	putc('\n', out);
	s = Bflag ? "NO FILE" : title;
	if (*s) {
		for(lsw=0; s[lsw] && lsw<5; lsw++);
		fprintf(out, "\n\n\n\n\n");
		for (i=0; i<16; i++) {
			if(lsw < 5)
				fprintf(out, "                ");
			for (sp=s; *sp; sp++) {
				if (sp - s >= 12)
					break;
				if (*sp<' '|| *sp >'}')
					continue;
				fprintf(out, "  ");
				t = chrtab[*sp - ' '][i];
				for (j=7; j>=0; j--)
					if ((t>>j) & 01)
						putc('X', out);
					else
						putc(' ', out);
			}
			putc('\n', out);
		}
		fprintf(out, "\n\n");
	} else {
		i = 39;
		while (i++ < 62)
			putc('\n', out);
	}
	sitefile(0, 4);
}

#else
banner()
{
	long timeb;
	register char *sp;
	int i, j, t, lsw;
	char *s;

	s = *dest ? dest : from;
	for(lsw=0; s[lsw] && lsw<5; lsw++);
	putc(ff, out);
	fprintf(out, "\n\n\n\n\n\n\n\n");
	for (i=0; i<16; i++) {
		if(lsw < 5)
			fprintf(out, "                ");
		for (sp=s; *sp; sp++) {
			if (*sp<=' '|| *sp >'}')
				continue;
			fprintf(out, "  ");
			t = chrtab[*sp - ' '][i];
			for (j=7; j>=0; j--)
				if ((t>>j) & 01)
					putc('X', out);
				else
					putc(' ', out);
		}
		putc('\n', out);
	}
	fprintf(out, "\n\n\n\n\n\n\n\n");
	time(&timeb);
	fprintf(out, "                ");
	fprintf(out, ctime(&timeb));
	putc(ff, out);
}

#endif

#endif
sitefile(s, n)
char *s;
{
	char *str, *p;
	int i, j, len, cnt;
	FILE *fp;
	static char buf[256];

#ifdef V25
top:
#endif
	if (s)
		str = s;
	else {
		if (buf[0] == 0) {
			if ((fp = fopen("/etc/sitefile", "r")) == NULL)
				strcpy(buf, "");
			else if (fgets(buf, 256, fp) == NULL)
				strcpy(buf, "");
			else {
				for (p = buf; *p; p++)
					if (*p == ' ' || *p == '\t' || *p == '\n' || *p == '\r')
						break;
				*p++ = ' ';
				*p = 0;
			}
		}
		str = buf;
	}
	len = strlen(str);
#ifdef TEXT
	cnt = 58 / len - 1;
#else
	cnt = 120 / len - 1;
#endif
	for (i = 0; i <= n - 1; i++) {
		fprintf(out, str + i % len);
		for (j = 1; j <= cnt; j++)
			fprintf(out, str);
		for (j = 0; j < i % len; j++)
			putc(str[j], out);
		putc('\n', out);
	}
}

quit()
{
	fprintf(out, "\n********************************************\n");
	fprintf(out, "**        ABORTED                         **\n");
	fprintf(out, "********************************************\n");
	fflush(out);
	exit(0);
}

backsp()
{
	signal(SIGBACK, backsp);
	fseek(in, pos, 0);
	page = savepage;
	chars = savechars;
	line = 1;
	changed++;
	fprintf(out, "\n********************************************\n");
	fprintf(out, "**        BACKSPACE                       **\n");
	fprintf(out, "********************************************\n");
	putc(ff, out);
	longret(jb, 1);
}

restart()
{
	signal(SIGRES, restart);
	fseek(in, 0L, 0);
	chars = startchars;
	page = startpage;
	line = 1;
	changed++;
	fprintf(out, "\n********************************************\n");
	fprintf(out, "**        RESTART                         **\n");
	fprintf(out, "********************************************\n");
	putc(ff, out);
	longret(jb, 1);
}

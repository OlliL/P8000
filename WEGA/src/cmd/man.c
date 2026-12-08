static char sccsid[] = "@[$]man.c\t1.10  09/28/83 10:43:25 - 87wega3.2";

/*
 * man - print entries of the manual (WEGA)
 *
 *	man [ section ] [ -options ] name ...
 *
 * The entry /usr/man/manS/name.S (or name.SC) is formatted by nroff -man (or
 * troff -man, behind neqn or eqn with -e) and shown by more -d (cat with -h,
 * view with -v).  The formatted page is kept in /tmp/man/name.S and shown again
 * while it is newer than the entry.  -w prints the path of the entry only.
 * Other options go to the formatter.
 */

#include <stdio.h>
#include <signal.h>
#include <sys/types.h>
#include <sys/stat.h>

char	*sections = "16M23457";
char	*catdir = "/tmp/man";
char	*nroff = "nroff";
char	*troff = "troff";
char	*neqn = "neqn";
char	*eqn = "eqn";
char	*more = "more";
char	*cat = "cat";
char	*view = "view";
char	*nman = "-man";
char	*tman = "-man";
char	*dopt = "-d";
char	section = 0;
int	nocat = 0;
int	tflag = 0;
int	nflag = 0;
int	eflag = 0;
int	wflag = 0;
int	hflag = 0;
int	vflag = 0;

int	pfd[10][2];
int	ncmd;
int	lastcmd;
char	*args[20];		/* not used (40 bytes of the bss of the original) */
char	*cmd[10][20];
char	path[20];
char	tmp[40];
char	*opt[8];
char	optbuf[8][20];
char	buf[40];		/* not used (40 bytes of the bss of the original) */

char	*rindex();
int	cleanup();

main(argc, argv)
int argc;
char **argv;
{
	int uid;

	argc--;
	argv++;
	uid = getuid();
	setuid(uid);
	umask(0);
	setsig();
	setbuf(stdout, NULL);
	mkcatdir();
	if (chdir("/usr/man") < 0) {
		printf("%s", "man: can't chdir /usr/man.\n");
		exit(1);
	}
	for (; argc > 0; argc--, argv++) {
		switch (**argv) {
		case '-':
			options(*argv);
			break;
		case '1':
		case '2':
		case '3':
		case '4':
		case '5':
		case '6':
		case '7':
		case 'M':
			section = **argv;
			break;
		default:
			manual(*argv);
			break;
		}
	}
}

setsig()
{
	if (signal(SIGINT, SIG_IGN) == SIG_DFL) {
		signal(SIGINT, cleanup);
		signal(SIGQUIT, cleanup);
		signal(SIGTERM, cleanup);
	}
}

ignsig()
{
	signal(SIGINT, SIG_IGN);
	signal(SIGQUIT, SIG_IGN);
	signal(SIGTERM, SIG_IGN);
}

cleanup()
{
	unlink(tmp);
	exit(0);
}

mkcatdir()
{
	int status;
	struct stat st;

	if (stat(catdir, &st) < 0) {
		switch (fork()) {
		case 0:
			switch (fork()) {
			case 0:
				execl("/bin/mkdir", "mkdir", catdir, 0);
				break;
			default:
				wait(&status);
				if (status == 0)
					break;
			case -1:
				nocat = 1;
			}
			execl("/etc/chmog", "chmog", "777", "bin", "0", catdir, 0);
			return;
		default:
			wait(&status);
			if (status == 0)
				return;
		case -1:
			break;
		}
	} else if ((st.st_mode & S_IFDIR) == S_IFDIR)
		return;
	nocat = 1;
}

options(s)
char *s;
{
	int i;
	char c;
	register char *p;

	tflag = 0;
	nflag = 0;
	eflag = 0;
	wflag = 0;
	hflag = 0;
	vflag = 0;
	i = 0;
	s++;
	for (c = *s++; c; c = *s++) {
		switch (c) {
		case 't':
			tflag = 1;
			continue;
		case 'n':
			nflag = 1;
			continue;
		case 'e':
			eflag = 1;
			continue;
		case 'w':
			wflag = 1;
			continue;
		case 'h':
			hflag = 1;
			continue;
		case 'v':
			vflag = 1;
			continue;
		default:
			if (i < 8) {
				opt[i] = p = optbuf[i];
				*p++ = '-';
				*p++ = c;
				*p = 0;
				i++;
			}
		}
	}
}

manual(name)
char *name;
{
	int found;
	char c;
	char *s;
	char *p;

	found = 0;
	c = section;
	s = sections;
	if (c) {
		switch (findpage(c, name)) {
		case -1:
			printf("%s%s%s%c\n", "Manual entry for ", name, " doesn't exist in section ", c);
			break;
		default:
			if (wflag) {
				printf("%s", "/usr/man/");
				printf("%s\n", path);
				break;
			}
			mkcmd(path);
			mkpipes(ncmd);
			p = rindex(path, '/');
			p++;
			fprintf(stderr, "%s %s\n", "Reformatting", p);
			runcmd(ncmd);
			if (nocat)
				break;
		case 0:
			showcat(tmp);
		}
	} else {
		for (c = *s++; c; c = *s++) {
			switch (findpage(c, name)) {
			case -1:
				continue;
			default:
				if (wflag) {
					printf("%s", "/usr/man/");
					printf("%s\n", path);
					found = 1;
					break;
				}
				mkcmd(path);
				mkpipes(ncmd);
				p = rindex(path, '/');
				p++;
				fprintf(stderr, "%s %s\n", "Reformatting", p);
				runcmd(ncmd);
				if (!nocat)
					showcat(tmp);
				found = 1;
				break;
			case 0:
				showcat(tmp);
				found = 1;
			}
		}
		if (!found)
			printf("Manual entry for %s doesn't exist\n", name);
	}
}

findpage(c, name)
char c;
char *name;
{
	struct stat st1;
	struct stat st2;
	int r;
	int found;

	found = 0;
	r = 1;
	strcpy(path, "man");
	strncat(path, &c, 1);
	strcat(path, "/");
	strcat(path, name);
	strcat(path, ".");
	strncat(path, &c, 1);
	strcat(path, "");
	if (stat(path, &st1) < 0) {
		strncat(path, "C", 1);
		strcat(path, "");
		if (stat(path, &st1) < 0)
			r = -1;
		else
			found = 1;
	} else
		found = 1;
	if (found && !nocat) {
		strcpy(tmp, catdir);
		strcat(tmp, "/");
		strcat(tmp, name);
		strcat(tmp, ".");
		strncat(tmp, &c, 1);
		strcat(tmp, "");
		if (stat(tmp, &st2) >= 0) {
			if (st2.st_mtime > st1.st_mtime)
				r = 0;
			else if (unlink(tmp) < 0) {
				nocat = 1;
				r = 1;
			}
		} else {
			strncat(tmp, "C", 1);
			strcat(tmp, "");
			if (stat(tmp, &st2) >= 0) {
				if (st2.st_mtime > st1.st_mtime)
					r = 0;
				else if (unlink(tmp) < 0) {
					nocat = 1;
					r = 1;
				}
			}
		}
	}
	return (r);
}

showcat(file)
char *file;
{
	int status;
	char *p;

	ignsig();
	if (wflag) {
		printf("%s", "/usr/man/");
		printf("%s\n", path);
	} else {
		switch (fork()) {
		case 0:
			if (hflag)
				execl("/bin/cat", "cat", file, 0);
			else if (vflag)
				execl("/bin/view", "view", file, 0);
			else
				execl("/bin/more", "more", "-d", file, 0);
			break;
		case -1:
			nocat = 1;
			mkcmd(path);
			mkpipes(ncmd);
			p = rindex(path, '/');
			p++;
			fprintf(stderr, "%s %s\n", "Reformatting", p);
			runcmd(ncmd);
			break;
		default:
			wait(&status);
		}
	}
	setsig();
}

mkcmd(file)
char *file;
{
	int i, j;

	i = 0;
	j = 2;
	ncmd = 0;
	if (eflag) {
		if (nflag) {
			cmd[ncmd][0] = neqn;
			ncmd++;
			cmd[ncmd][0] = nroff;
			cmd[ncmd][1] = nman;
			for (; opt[i]; i++, j++)
				cmd[ncmd][j] = opt[i];
		} else {
			cmd[ncmd][0] = eqn;
			ncmd++;
			cmd[ncmd][0] = troff;
			cmd[ncmd][1] = tman;
			for (; opt[i]; i++, j++)
				cmd[ncmd][j] = opt[i];
		}
	} else if (tflag) {
		cmd[ncmd][0] = troff;
		cmd[ncmd][1] = tman;
		for (; opt[i]; i++, j++)
			cmd[ncmd][j] = opt[i];
	} else {
		cmd[ncmd][0] = nroff;
		cmd[ncmd][1] = nman;
		for (; opt[i]; i++, j++)
			cmd[ncmd][j] = opt[i];
	}
	if (nocat) {
		if (hflag) {
			ncmd++;
			cmd[ncmd][0] = cat;
		} else {
			ncmd++;
			cmd[ncmd][0] = more;
			cmd[ncmd][1] = dopt;
		}
	}
}

mkpipes(n)
int n;
{
	int i;

	lastcmd = n;
	pfd[0][0] = open(path, 0);
	if (nocat)
		pfd[n + 1][1] = dup(1);
	else
		pfd[n + 1][1] = creat(tmp, 0666);
	for (i = n; i > 0; i--)
		pipe(pfd[i]);
}

runcmd(k)
int k;
{
	int i;
	int pid;
	int status;

	switch (fork()) {
	case 0:
		close(0);
		dup(pfd[k][0]);
		close(1);
		dup(pfd[k + 1][1]);
		for (i = 0; i <= lastcmd; i++)
			close(pfd[i][0]);
		for (i = 1; i <= lastcmd + 1; i++)
			close(pfd[i][1]);
		execvp(cmd[k][0], cmd[k]);
		break;
	case -1:
		exit(-1);
		break;
	default:
		if (k > 0)
			runcmd(k - 1);
		else {
			for (i = 0; i <= lastcmd; i++)
				close(pfd[i][0]);
			for (i = 1; i <= lastcmd + 1; i++)
				close(pfd[i][1]);
			while (wait(&status) != -1)
				;
		}
	}
}

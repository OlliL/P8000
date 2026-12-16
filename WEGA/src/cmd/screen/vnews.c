static char sccsid[] = "@[$]vnews.c\t1.2  07/26/82 08:11:58 - 87wega3.2";
/*
 *	vnews		the news items of /usr/lib/news on the screen
 *	vnews -h	without the highlighting of the item under the cursor
 *
 * no source known: written from the binary (vnews(1)); the parts of
 * news.c (System III) as there
 */

#include <curses.h>
#include <screen.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <signal.h>
#include <sys/dir.h>
#include <pwd.h>

/* The number of leading spaces on each line of output */
#define INDENT 3

/*
 *	The following items should not be printed.
 */
char *ignore[] = {
	"core",
	NULL
};

struct n_file {
	long n_time;
	char n_name[DIRSIZ];
} *n_list;

char NEWS[] = "/usr/lib/news";

int n_count;
int bottom;

extern char *crmsg, *pgmsg, *qmsg;

main (argc, argv)
int argc;
char **argv;
{
	int i;

	hilite = TRUE;
	if (argc == 2) {
		if (argv[1][0] == '-' && argv[1][1] == 'h')
			hilite = FALSE;
		else {
			fprintf(stderr, "Usage: vnews [-h]\n");
			exit(1);
		}
	}
	if (argc > 2) {
		fprintf(stderr, "Usage: vnews [-h]\n");
		exit(1);
	}
	initialize();
	read_dir();
	vnews();
}

/*
 *	read_dir: get the file names and modification dates for the
 *	files in /usr/news into n_list; sort them in reverse by
 *	modification date. We assume /usr/news is the working directory.
 */

read_dir()
{
	struct direct nf;
	struct stat sbuf;
	char fname[50];
	FILE *fd;
	int i, j;
	char *malloc(), *realloc();

	/* Open the current directory */
	if ((fd = fopen (".", "r")) == NULL) {
		mesg("Cannot open %s", NEWS);
		quit();
		exit (1);
	}

	/* Read the file names into n_list */
	n_count = 0;
	while (fread ((char *) &nf, sizeof nf, 1, fd) == 1) {
		strncpy (fname, nf.d_name, DIRSIZ);
		if (nf.d_ino != 0 && stat (fname, &sbuf) >= 0
		 && (sbuf.st_mode & S_IFMT) == S_IFREG) {
			register char **p;
			p = ignore;
			while (*p && strncmp (*p, nf.d_name, DIRSIZ))
				++p;
			if (!*p) {
				if (n_count++ > 0)
					n_list = (struct n_file *)
						realloc ((char *) n_list,
						(unsigned)
						(sizeof (struct n_file)
						    * n_count));
				else
					n_list = (struct n_file *) malloc
						((unsigned)
						(sizeof (struct n_file) *
						n_count));
				if (n_list == NULL) {
					mesg("No storage", 0);
					exit (1);
				}
				n_list[n_count-1].n_time = sbuf.st_mtime;
				strncpy (n_list[n_count-1].n_name,
					nf.d_name, DIRSIZ);
			}
		}
	}

	if (n_count == 0)
		mesg("No news", 0);
	else

	/* Sort the elements of n_list in decreasing time order */
	for (i=1; i<n_count; i++)
		for (j=0; j<i; j++)
			if (strcmp (n_list[j].n_name, n_list[i].n_name) > 0) {
				struct n_file temp;
				temp = n_list[i];
				n_list[i] = n_list[j];
				n_list[j] = temp;
			}

	/* Clean up */
	fclose (fd);
}

initialize()
{
	extern _exit();
	if (signal (SIGQUIT, SIG_IGN) != SIG_IGN)
		signal (SIGQUIT, _exit);
	umask (022);
	if (chdir (NEWS) < 0) {
		fprintf (stderr, "Cannot chdir to %s\n", NEWS);
		exit (1);
	}
	initscr();
	signal(SIGINT, quit);
	goraw();
}

print_item (f)
	char *f;
{
	FILE *fd;
	char fname[DIRSIZ+1];
	static int firstitem = 1;
	int lines;
	register int c, ip, op;
	struct stat sbuf;
	char *ctime();
	struct passwd *pw;
	struct passwd *getpwuid();

again:
	if (f == NULL) {
		return;
	}
	werase(stdscr);
	wrefresh(stdscr);
	wmove(stdscr, 0, 0);
	lines = 0;
	strncpy (fname, f, DIRSIZ);
	fname[DIRSIZ] = '\0';
	if ((fd = fopen (fname, "r")) == NULL) {
		mesg("Cannot open %s\n", fname);
		return;
	}
	fstat (fileno (fd), &sbuf);
	if (firstitem) {
		firstitem = 0;
		addch('\n');
		lines++;
	}
	printw ("%s ", fname);
	pw = getpwuid (sbuf.st_uid);
	if (pw)
		printw ("(%s)", pw->pw_name);
	else
		printw (".....");
	printw (" %s\n", ctime (&sbuf.st_mtime));
	lines++;
	op = 0;
	ip = INDENT;
	while ((c = getc (fd)) != EOF) {
		switch (c) {

		case '\r':
		case '\n':
			addch (c);
			lines++;
			op = 0;
			ip = INDENT;
			break;

		case ' ':
			ip++;
			break;

		case '\b':
			if (ip > INDENT)
				ip--;
			break;

		case '\t':
			ip = ((ip - INDENT + 8) & -8) + INDENT;
			break;

		default:
			while (ip < op) {
				addch ('\b');
				op--;
			}
			while ((ip & -8) > (op & -8)) {
				addch ('\t');
				op = (op + 8) & -8;
			}
			while (ip > op) {
				addch (' ');
				op++;
			}
			addch (c);
			ip++;
			op++;
			break;
		}
		if (lines == stdscr->_maxy - 2) {
			move(stdscr->_maxy - 1, strlen(pgmsg));
			mesg(pgmsg, 0);
			if (getkey() == PAGEFOR) {
				clear();
				refresh();
				move(0, 0);
				lines = 0;
			} else {
				fclose(fd);
				return;
			}
		}
	}
	fclose (fd);
	refresh();
	move(stdscr->_maxy - 1, strlen(crmsg));
	mesg(crmsg, 0);
	while (getkey() != '\r')
		;
}

list()
{
	int i;

	erase();
	refresh();
	move(0, 0);
	printw("Current news items:\n\n");
	refresh();
	for (i = 0; i < n_count; i++) {
		printw("%-22s", n_list[i++].n_name);
		if (i == n_count)
			break;
		printw("%-22s", n_list[i++].n_name);
		if (i == n_count)
			break;
		printw("%-14s", n_list[i].n_name);
		if (i != n_count - 1)
			addch('\n');
	}
	bottom = stdscr->_cury;
	refresh();
}

vnews()
{
	char c;

	list();
	move(2, 0);
	refresh();
	do {
		if (hilite)
			highlight(TRUE);
		while ((c = getkey()) != RIGHT) {
			if (c == COLON || c == HELP)
				break;
			if (!mvcursor(c, 2, bottom))
				mesg(qmsg, 0);
		}
		c = command(c);
	} while (c != 'q');
	quit();
}

command(c)
char c;
{
	int y, x;
	char str[16];

	getword(str);
	switch (c) {

	case RIGHT:
		y = stdscr->_cury;
		x = stdscr->_curx;
		print_item(str);
		list();
		move(y, x);
		break;

	case COLON:
		if (colon() == 'q')
			return('q');
		break;

	case HELP:
		if (!help("/usr/lib/screen/vnewshelp"))
			mesg("Cannot display help file", 0);
		break;
	}
	return(c);
}

quit()
{
	signal(SIGINT, quit);
	if (hilite)
		highlight(FALSE);
	move(stdscr->_maxy - 1, 0);
	refresh();
	if (scrnflg)
		delwin(scrn);
	gonormal();
	endwin();
	exit(0);
}

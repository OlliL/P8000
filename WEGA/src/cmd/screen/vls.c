static char sccsid[] = " @[$]vls.c\t1.2 07/26/82 08:32:28 - 87wega3.2 ";
/*
 *	vls [-h] file ...	the files and directories on the screen
 *
 * no source known: written from the binary (vls(1)); the parts of ls
 * (4BSD ucbls.c: gstat, readdir, makename, pem, compar, column; V7 ls.c:
 * pmode, select) and of pwd (V7 pwd.c: getwd, cat) as there
 */

#include <curses.h>
#include <screen.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <sys/dir.h>
#include <signal.h>
#include <pwd.h>

#define	NFILES	1024
/* as sys/param.h (it clashes with the left and right of screen.h) */
# define major(x)	(int)(((unsigned)(x)>>8))
# define minor(x)	(int)((x)&0377)
FILE	*dirf;

struct lbuf {
	union {
		char	lname[15];
		char	*namep;
	} ln;
	char	ltype;
	short	lnum;
	short	lflags;
	short	lnl;
	short	luid;
	short	lgid;
	long	lsize;
	long	lmtime;
};

char	*dotp	= ".";
char	*dotdot	= "..";
struct	lbuf	*flist[NFILES];
struct	lbuf	**lastp = flist;
struct	lbuf	**firstp = flist;
struct	lbuf	**slastp;

int	m1[] = { 1, S_IREAD>>0, 'r', '-' };
int	m2[] = { 1, S_IWRITE>>0, 'w', '-' };
int	m3[] = { 2, S_ISUID, 's', S_IEXEC>>0, 'x', '-' };
int	m4[] = { 1, S_IREAD>>3, 'r', '-' };
int	m5[] = { 1, S_IWRITE>>3, 'w', '-' };
int	m6[] = { 2, S_ISGID, 's', S_IEXEC>>3, 'x', '-' };
int	m7[] = { 1, S_IREAD>>6, 'r', '-' };
int	m8[] = { 1, S_IWRITE>>6, 'w', '-' };
int	m9[] = { 2, S_ISVTX, 't', S_IEXEC>>6, 'x', '-' };

int	*m[] = { m1, m2, m3, m4, m5, m6, m7, m8, m9};

char	*makename();
struct	lbuf *gstat();
char	*ctime();
char	*malloc();

#define	ISARG	0100000
int	colwidth;
int	filewidth;
int	fixedwidth;
int	outcol;
int	off;
int	bottom;
int	intty;
int	savey, savex;
struct	sgttyb sgsave, ttystate;
char	c;
char	dirname[512];
char	firstdir[512];

extern char *crmsg, *qmsg;

main(argc, argv)
int argc;
char **argv;
{
	int i, width;
	register struct lbuf *ep;
	struct lbuf **epp;
	struct sgttyb sgbuf;
	struct lbuf **fepp;
	int quit(), compar();

	if (intty = (gtty(1, &sgbuf) == 0)) {
		initscr();
		signal(SIGINT, quit);
		goraw();
	} else {
		fprintf(stderr, "vls: standard output must be a tty\n");
		exit(1);
	}
	fixedwidth = 2;
	hilite = TRUE;
	if (argv[1][0] == '-')
		if (argv[1][1] == 'h') {
			hilite = FALSE;
			argc--;
			argv++;
		} else {
			fprintf(stderr, "Usage: vls [-h] file ...\n");
			quit();
			exit(2);
		}
	if (argc == 1)
		argv = &dotp - 1;
	else
		argc--;
	if (!getwd(firstdir))
		quit();
	strcpy(dirname, firstdir);
	savey = 2;
	savex = 0;
	for (i = 0; i < argc; i++) {
		chdir(firstdir);
		argv++;
		width = strlen(*argv);
		if (width > filewidth)
			filewidth = width;
		if ((ep = gstat(*argv)) != NULL) {
			ep->ln.namep = *argv;
			ep->lflags |= ISARG;
		}
	}
	colwidth = fixedwidth + filewidth;
	qsort(firstp, lastp - firstp, sizeof *lastp, compar);
	slastp = lastp;
	for (epp = firstp; epp < slastp; epp++) {
		chdir(firstdir);
		ep = *epp;
		if (ep->ltype == 'd') {
			if (chdir(ep->ln.namep)) {
				mesg("Cannot change directory", 0);
				quit();
			}
			if (!getwd(dirname))
				quit();
			pdirectory(dirname, slastp);
		} else {
			erase();
			refresh();
			move(0, 0);
			printw("\n\n");
			refresh();
			for (fepp = epp; epp < slastp; epp++) {
				ep = *epp;
				if (ep->ltype == 'd')
					break;
			}
			pem(fepp, epp);
			newline();
			epp--;
		}
		vls();
	}
	quit();
}

/*
 * pdirectory: print the directory name and its files, using lp as the
 * place to start reading in the dir.
 */
pdirectory(name, lp)
char *name;
struct lbuf **lp;
{
	int i;

	filewidth = 0;
	erase();
	refresh();
	move(0, 0);
	printw("directory %s:\n\n", name);
	refresh();
	lastp = lp;
	if (readdir(name))
		if (lastp == lp)
			mesg("Directory is empty", 0);
		else {
			colwidth = fixedwidth + filewidth;
			setcol();
			qsort(lp, lastp - lp, sizeof *lastp, compar);
			pem(lp, lastp);
			newline();
		}
}

readdir(dir)
char *dir;
{
	static struct direct dentry;
	register int j, width;
	register struct lbuf *ep;

open:
	if ((dirf = fopen(dir, "r")) == NULL) {
		mesg("%s unreadable\n", dir);
		return(0);
	}
	for(;;) {
		if (fread((char *)&dentry, sizeof(dentry), 1, dirf) != 1)
			break;
		if (dentry.d_ino==0
		 || dentry.d_name[0]=='.' &&  (dentry.d_name[1]=='\0'
			|| dentry.d_name[1]=='.' && dentry.d_name[2]=='\0'))
			continue;
		width = strlen(dentry.d_name);
		if (width > filewidth)
			filewidth = width;
		ep = gstat(makename(dir, dentry.d_name));
		if (ep==NULL)
			continue;
		if (ep->lnum != -1)
			ep->lnum = dentry.d_ino;
		for (j=0; j<DIRSIZ; j++)
			ep->ln.lname[j] = dentry.d_name[j];
	}
	fclose(dirf);
	return(1);
}

struct lbuf *
gstat(file)
char *file;
{
	struct stat statb;
	register struct lbuf *rep;
	static int nomocore;

	if (nomocore)
		return(NULL);
	rep = (struct lbuf *)malloc(sizeof(struct lbuf));
	if (rep==NULL) {
		mesg("Out of memory", 0);
		nomocore = 1;
		return(NULL);
	}
	if (lastp >= &flist[NFILES]) {
		static int msg;
		lastp--;
		if (msg==0) {
			mesg("Too many files", 0);
			msg++;
		}
	}
	*lastp++ = rep;
	rep->lflags = 0;
	rep->lnum = 0;
	rep->ltype = '-';
	if (stat(file, &statb)<0) {
		mesg("%s not found", file);
		statb.st_ino = -1;
		statb.st_size = 0;
		statb.st_mode = 0;
		lastp--;
		return(0);
	}
	rep->lnum = statb.st_ino;
	rep->lsize = statb.st_size;
	switch(statb.st_mode&S_IFMT) {

	case S_IFDIR:
		rep->ltype = 'd';
		break;

	case S_IFBLK:
		rep->ltype = 'b';
		rep->lsize = statb.st_rdev;
		break;

	case S_IFCHR:
		rep->ltype = 'c';
		rep->lsize = statb.st_rdev;
		break;
	}
	rep->lflags = statb.st_mode & ~S_IFMT;
	rep->luid = statb.st_uid;
	rep->lgid = statb.st_gid;
	rep->lnl = statb.st_nlink;
	rep->lmtime = statb.st_mtime;
	return(rep);
}

pentry(ap)
struct lbuf *ap;
{
	char buf[100];
	register struct lbuf *p;

	buf[0] = '\0';
	p = ap;
	if (p->lnum == -1)
		return;
	column();
	if (p->lflags & ISARG)
		strncat(buf, p->ln.namep, 98);
	else
		strncat(buf, p->ln.lname, DIRSIZ);
	if (p->ltype == 'd')
		strcat(buf, "/");
	else if (p->lflags & 0111)
		strcat(buf, "*");
	else
		strcat(buf, " ");
	outcol += strlen(buf);
	printw("%s", buf);
	refresh();
	free(ap);
}

char *
makename(dir, file)
char *dir, *file;
{
	static char dfile[100];
	register char *dp, *fp;
	register int i;

	dp = dfile;
start:
	fp = dir;
	while (*fp)
		*dp++ = *fp++;
	if (dp[-1] != '/')
		*dp++ = '/';
	fp = file;
	for (i=0; i<DIRSIZ; i++)
		*dp++ = *fp++;
	*dp = 0;
	return(dfile);
}

/*
 * pem: print 'em.  Print a list of files (e.g. a directory) bounded
 * by slp and lp, a page at a time.
 */
pem(slp, lp)
	register struct lbuf **slp, **lp;
{
	int ncols, nrows, row, col, line;
	char str[16];
	struct lbuf **fp;
	register struct lbuf **ep;

	setcol();
	ncols = COLS / colwidth;
	if (ncols == 1) {
		for (ep = slp; ep < lp; ep++)
			pentry(*ep);
		return;
	}
	nrows = (lp - slp - 1) / ncols + 1;
	row = 0;
	line = 0;
	for (; row < nrows; row++, line++) {
		if (line > LINES - 4) {
			bottom = stdscr->_maxy - 2;
			move(2, 0);
			refresh();
			if (hilite)
				highlight(TRUE);
			for (;;) {
				c = getkey();
				if (c == LEFT) {
					for (fp = slp + line * ncols; fp < lp; fp++)
						free(*fp);
					command(c);
					move(stdscr->_cury + 1, stdscr->_curx);
					return;
				} else if (c == RIGHT) {
					if (word(str) != '/') {
						mesg("%s is not a directory", str);
						continue;
					}
					command(c);
					for (fp = slp + line * ncols; fp < lp; fp++)
						free(*fp);
					return;
				} else if (c == 'L' || c == COLON || c == HELP) {
					command(c);
					continue;
				} else if (c == '\r')
					break;
				if (!mvcursor(c, 2, bottom))
					mesg(crmsg, 0);
			}
			line = 0;
			erase();
			move(2, 0);
			refresh();
		}
		for (col = 0; col < ncols; col++) {
			ep = slp + (nrows * col) + row;
			if (ep < lp)
				pentry(*ep);
		}
		if (outcol)
			newline();
	}
}

compar(pp1, pp2)
struct lbuf **pp1, **pp2;
{
	register struct lbuf *p1, *p2;

	p1 = *pp1;
	p2 = *pp2;
	if (p1->lflags&ISARG && p1->ltype=='d') {
		if (!(p2->lflags&ISARG && p2->ltype=='d'))
			return(1);
	} else {
		if (p2->lflags&ISARG && p2->ltype=='d')
			return(-1);
	}
	return(strcmp(p1->lflags&ISARG? p1->ln.namep: p1->ln.lname,
				p2->lflags&ISARG? p2->ln.namep: p2->ln.lname));
}

newline()
{
	addch('\n');
	refresh();
	outcol = 0;
}

/*
 * column: get to the beginning of the next column.
 */
column()
{

	if (outcol == 0)
		return;
	if ((outcol / colwidth + 2) * colwidth > COLS) {
		newline();
		return;
	}
	if (colwidth <= 16) {
		if (colwidth > 8)
			if ((outcol % 16) < 8) {
				outcol += 8 - (outcol % 8);
				addstr("\t");
				refresh();
			}
		outcol += 8 - (outcol % 8);
		addstr("\t");
		refresh();
		return;
	}
	do {
		outcol++;
		addch(' ');
		refresh();
	} while (outcol % colwidth);
}

setcol()
{
	if (colwidth <= 8)
		colwidth = 8;
	else if (colwidth <= 16)
		colwidth = 16;
}

vls()
{
	bottom = stdscr->_cury - 2;
	move(2, 0);
	refresh();
	do {
		if (hilite)
			highlight(TRUE);
		while ((c = getkey()) != RIGHT) {
			if (c == LEFT || c == 'L' || c == COLON || c == HELP)
				break;
			if (!mvcursor(c, 2, bottom))
				mesg(qmsg, 0);
		}
	} while (command(c) != 'n');
}

command(c)
char c;
{
	int i;
	char str[16];
	char t, c2;
	struct lbuf *ep;

	t = word(str);
	switch (c) {

	case RIGHT:
		if (t != '/') {
			mesg("%s is not a directory", str);
			return;
		}
		if (dirname[1])
			strcat(dirname, "/");
		strcat(dirname, str);
		if (chdir(dirname)) {
			mesg("Cannot change directory", 0);
			return;
		}
		savey = stdscr->_cury;
		savex = stdscr->_curx;
		break;

	case LEFT:
		if (chdir(dotdot)) {
			mesg("Cannot change directory", 0);
			return;
		}
		i = strlen(dirname) - 1;
		if (i > 0) {
			for (; i > 1; i--)
				if (dirname[i] == '/')
					break;
			dirname[i] = '\0';
		}
		break;

	case 'L':
		longlist(str);
		return;

	case COLON:
		if ((c2 = colon()) == 'q')
			quit();
		return(c2);

	case HELP:
		if (!help("/usr/lib/screen/vlshelp"))
			mesg("Cannot display help file", 0);
		return;
	}
	if ((ep = gstat(dirname)) == NULL)
		return;
	ep->ln.namep = dirname;
	ep->lflags &= ~ISARG;
	pdirectory(dirname, slastp);
	bottom = stdscr->_cury - 2;
	if (c == LEFT) {
		move(savey, savex);
		savey = 2;
		savex = 0;
	} else
		move(2, 0);
	refresh();
}

word(str)
char *str;
{
	int c;

	wgetword(stdscr, str);
	c = str[strlen(str) - 1];
	if (c == '/' || c == '*')
		str[strlen(str) - 1] = '\0';
	return(c);
}

pmode(aflag, buf)
char *buf;
{
	register int **mp;

	for (mp = &m[0]; mp < &m[sizeof(m)/sizeof(m[0])];)
	{
		select(*mp++, aflag, buf);
		buf++;
	}
}

select(pairp, flags, buf)
register int *pairp;
int flags;
char *buf;
{
	register int n;

	n = *pairp++;
	while (--n>=0 && (flags&*pairp++)==0)
		pairp++;
	*buf = *pairp & 0377;
}

longlist(name)
char *name;
{
	struct lbuf *ep;
	struct passwd *pw;
	char buf[80];
	char *cp;
	long year;
	struct passwd *getpwuid();
	long time();

	if ((ep = gstat(makename(dirname, name))) == NULL) {
		mesg("Cannot stat %s", name);
		return;
	}
	sprintf(buf, "%c", ep->ltype);
	pmode(ep->lflags, &buf[1]);
	sprintf(&buf[10], "%2d ", ep->lnl);
	if ((pw = getpwuid(ep->luid)) != NULL)
		sprintf(&buf[13], "%-8.8s", pw->pw_name);
	else
		sprintf(&buf[13], "%-8d", ep->luid);
	if (ep->ltype == 'b' || ep->ltype == 'c')
		sprintf(&buf[21], "%3d,%3d", major((int)ep->lsize), minor((int)ep->lsize));
	else
		sprintf(&buf[21], "%7ld", ep->lsize);
	year = time((long *)0) - 6L*30L*24L*60L*60L; /* 6 months ago */
	cp = ctime(&ep->lmtime);
	if (ep->lmtime < year)
		sprintf(&buf[28], " %-7.7s %-4.4s ", cp+4, cp+20);
	else
		sprintf(&buf[28], " %-12.12s ", cp+4);
	sprintf(&buf[42], "%s", name);
	buf[strlen(name) + 42] = '\0';
	mesg("%s", buf);
	free(ep);
}

/*
 * getwd: the working directory into name (pwd)
 */
getwd(name)
char *name;
{
	int j;
	int file;
	struct stat d, dd;
	struct direct dir;

	off = 0;
	name[off++] = '/';
	for (;;) {
		if (stat(dotp, &d) < 0) {
			mesg("Cannot stat .!", 0);
			return(0);
		}
		if ((file = open(dotdot, 0)) < 0) {
			mesg("Cannot open ..", 0);
			return(0);
		}
		if (fstat(file, &dd) < 0) {
			mesg("Cannot stat ..!", 0);
			return(0);
		}
		if (chdir(dotdot) < 0) {
			mesg("Cannot chdir to ..", 0);
			return(0);
		}
		if (d.st_dev == dd.st_dev) {
			if (d.st_ino == dd.st_ino)
				break;
			do
				if (read(file, (char *)&dir, sizeof(dir)) < sizeof(dir)) {
					mesg("Read error in ..", 0);
					return(0);
				}
			while (dir.d_ino != d.st_ino);
		}
		else do {
				if (read(file, (char *)&dir, sizeof(dir)) < sizeof(dir)) {
					mesg("Read error in ..", 0);
					return(0);
				}
				stat(dir.d_name, &dd);
			} while (dd.st_ino != d.st_ino || dd.st_dev != d.st_dev);
		close(file);
		if (!cat(name, dir))
			break;
	}
	name[off - 2] = '\0';
	for (j = off - 2; j >= 0; j--)
		name[j + 1] = name[j];
	name[0] = '/';
	return(1);
}

cat(name, dir)
char *name;
struct direct dir;
{
	register i, j;

	i = -1;
	while (dir.d_name[++i] != 0 && i < DIRSIZ)
		;
	if ((off + i + 2) > 511)
		return(0);
	for (j = off + 1; j >= 0; --j)
		name[j + i + 1] = name[j];
	off = i + off + 1;
	name[i] = '/';
	for (--i; i >= 0; --i)
		name[i] = dir.d_name[i];
	return(1);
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
	exit(2);
}

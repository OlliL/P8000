/*
 * zmenu - the menu driver (zmenu(1), dotmenu(5), menupath(5)).
 * No source known: written from the binary (/usr/bin/zmenu of WEGA 3.1, no SCCS lines). The global names are those of its
 * symbol table; the locals are guessed.
 * Screen handling by the curses of the time (../../lib/oldcurses, libcurses-v1.a).
 */

#include "curses.h"
#include <signal.h>
#include <ctype.h>

#define MAXOPT	32

struct option {
	int	num;		/* the number shown */
	int	type;		/* 0: a menu, 1: sh, 2: csh */
	char	cmd[81];	/* the command or the menu */
	char	desc[81];	/* the description */
};

int	first = 1;
char	errinv[72] = "Invalid option, try again.";
char	errnot[72] = "Option not implemented, try again.";
char	errhlp[72] = "Help not available for this menu.";
char	retmsg[72] = "Depress RETURN to continue";
char	hlpmsg[36] = "Depress RETURN for more";
char	hlpxit[20] = "'x' to exit";
char	hlpres[20] = "'b' to restart";
char	portstr[6] = "Port";
char	ampm[6] = "AMPM";
char	am[4] = "AM";
char	pm[4] = "PM";
char	upath[80] = ".menupath";
char	gpath[14] = "/etc/menupath";
char	gotpath = 0;
int	hhiflag = 0;
int	ohiflag = 0;
int	mhiflag = 0;
int	belflag = 0;
int	ctrflag = 0;
int	colflag = 1;
int	tzflag = 0;
int	shflag = 0;
char	file[80] = ".menu";
char	prompt[80] = "Please make a selection: ";

char	root[80];
char	home[80];
char	wrkdir[80];
int	scrn;
struct option sels[MAXOPT];
int	scrnflg;
int	hilite;
char	last[80];
char	save[80];

char	*getenv(), *getlogin(), *ctime();
FILE	*menopn();

main(argc, argv)
int argc;
char **argv;
{
	int i;
	int c;
	int unused1;
	int unused2;
	char buf[20];
	int nhdr;
	int nopts;
	int unused3;
	int sel;
	char *cp;
	FILE *fp;

	nhdr = 2;
	cp = getenv("ZMINTIGN");
	strcpy(home, cp);
	if ((i = strcmp(home, "YES")) == 0) {
		signal(SIGINT, SIG_IGN);
		signal(SIGQUIT, SIG_IGN);
	}
	if ((cp = getenv("MENUPATH")) != NULL) {
		strcpy(root, cp);
		if (strcmp(root, "/"))
			strcat(root, "/");
		gotpath = 1;
	}
	cp = getenv("ZMSHELL");
	strcpy(home, cp);
	if (strcmp(home, "/bin/sh") == 0)
		shflag = 1;
	else if (strcmp(home, "/bin/csh") == 0)
		shflag = 2;
	else
		shflag = 0;
	if ((cp = getenv("ZMHLPMSG")) != NULL)
		strncpy(hlpmsg, cp, 35);
	if ((cp = getenv("ZMHLPRES")) != NULL)
		strncpy(hlpres, cp, 20);
	if ((cp = getenv("ZMHLPXIT")) != NULL)
		strncpy(hlpxit, cp, 20);
	if ((cp = getenv("ZMRETMSG")) != NULL)
		strncpy(retmsg, cp, 71);
	if ((cp = getenv("ZMHLPERR")) != NULL)
		strncpy(errhlp, cp, 71);
	if ((cp = getenv("ZMNOTERR")) != NULL)
		strncpy(errnot, cp, 71);
	if ((cp = getenv("ZMINVERR")) != NULL)
		strncpy(errinv, cp, 71);
	if ((cp = getenv("ZMPORT")) != NULL)
		strncpy(portstr, cp, 4);
	if ((cp = getenv("ZMAMPM")) != NULL) {
		strncpy(ampm, cp, 4);
		strncpy(am, cp, 2);
		cp = cp + 2;
		strncpy(pm, cp, 2);
	}
	cp = getenv("ZMMHILITE");
	strcpy(home, cp);
	if ((i = strcmp(home, "YES")) == 0)
		mhiflag = 1;
	else
		mhiflag = 0;
	cp = getenv("ZMBELL");
	strcpy(home, cp);
	if ((i = strcmp(home, "YES")) == 0)
		belflag = 1;
	else
		belflag = 0;
	cp = getenv("ZMHHILITE");
	strcpy(home, cp);
	if ((i = strcmp(home, "YES")) == 0)
		hhiflag = 1;
	else
		hhiflag = 0;
	cp = getenv("ZMOHILITE");
	strcpy(home, cp);
	if ((i = strcmp(home, "YES")) == 0)
		ohiflag = 1;
	else
		ohiflag = 0;
	cp = getenv("ZMCOLUMNS");
	strcpy(home, cp);
	if ((i = strcmp(home, "TWO")) == 0)
		colflag = 2;
	else
		colflag = 1;
	cp = getenv("ZMTIME");
	strcpy(home, cp);
	if ((i = strcmp(home, "AMPM")) == 0)
		tzflag = 1;
	else
		tzflag = 0;
	cp = getenv("ZMCENTER");
	strcpy(home, cp);
	if ((i = strcmp(home, "YES")) == 0)
		ctrflag = 1;
	else
		ctrflag = 0;
	if ((cp = getenv("ZMPROMPT")) != NULL)
		strcpy(prompt, cp);
	cp = getenv("HOME");
	strcpy(home, cp);
	if (strcmp(home, "/"))
		strcat(home, "/");
	strcpy(save, home);
	strcat(save, upath);
	strcpy(upath, save);
	save[0] = '\0';
	if (argc > 2) {
		fprintf(stderr, "%s: argument list too long.\n", argv[0]);
		exit(1);
	} else if (argc == 2)
		strcpy(file, argv[1]);
	initscr();
	if ((fp = menopn(file)) == NULL) {
		fprintf(stderr, "%s: can't open %s.\n", argv[0], file);
		endwin();
		exit(1);
	}
	for (;;) {
top:
		rewind(fp);
		vheader(nhdr, fp);
		if (wrkdir[0]) {
			if ((i = chdir(wrkdir)) != 0) {
				if (first) {
					fprintf(stderr, "\r%s: can't access menu home directory %s.\n", argv[0], wrkdir);
					fclose(fp);
					exit(1);
				}
				stdscr->_clear = 1;
				fclose(fp);
				message(errinv);
				fp = menopn(last);
				continue;
			}
		} else
			chdir(home);
		first = 0;
		nopts = getmen(fp);
		if (nopts > 16)
			colflag = 2;
		vload(nopts, sels);
	again:
		stdscr->_clear = 1;
		noecho();
		refresh();
		echo();
		stdscr->_clear = 0;
		buf[0] = '\0';
		i = 0;
		while ((c = getchar()) != '\n') {
			if (i >= 18)
				break;
			buf[i] = c;
			i++;
			buf[i] = '\0';
		}
		buf[i] = '\0';
		if ((sel = atou(buf)) < 0) {
			if (buf[0] == '?') {
				if ((sel = whelp(stdscr, buf)) != 0)
					continue;
				message(errhlp);
				goto again;
			}
			if (shflag && buf[0] == '!') {
				cp = buf;
				cp++;
				strcpy(buf, cp);
				clear();
				move(0, 0);
				printw(buf);
				move(2, 0);
				noecho();
				refresh();
				echo();
				if (shflag == 1)
					system(buf);
				else
					csystem(buf);
				sel = 0;
				sels[sel].type = -1;
				goto done;
			submenu:
				fclose(fp);
				if ((fp = menopn(sels[sel].cmd)) != NULL)
					goto ret;
				message(errnot);
				strcpy(file, save);
				fp = menopn(file);
				continue;
			}
			if ((sel = alpha(buf)) != 0) {
				fclose(fp);
				if ((fp = menopn(buf)) != NULL)
					continue;
				strcpy(file, save);
				fp = menopn(file);
			}
			sel = -1;
		}
		if (sel < 0 || sel >= nopts) {
			message(errinv);
			goto again;
		}
		if (sels[sel].type == 2) {
			clear();
			move(0, 0);
			printw(sels[sel].desc);
			move(2, 0);
			noecho();
			refresh();
			echo();
			csystem(sels[sel].cmd);
		} else if (sels[sel].type == 1) {
			clear();
			move(0, 0);
			printw(sels[sel].desc);
			move(2, 0);
			noecho();
			refresh();
			echo();
			system(sels[sel].cmd);
		} else
			sels[sel].type = 0;
	done:
		if (sels[sel].type == 0) {
			if (sels[sel].cmd[0])
				goto submenu;
			fclose(fp);
			clear();
			noecho();
			refresh();
			echo();
			endwin();
			exit(0);
		}
	ret:
		if (sels[sel].type) {
			printf("\n\n%s: ", retmsg);
			sel = getchar();
		}
	}
}

/*
 * a message in line 22 for two seconds
 */
message(msg)
char *msg;
{
	char buf[82];
	int i;
	int y, x;

	noecho();
	y = stdscr->_cury;
	x = stdscr->_curx;
	move(22, 0);
	strcpy(buf, msg);
	for (i = strlen(buf); i < 79; i++)
		buf[i] = ' ';
	buf[i] = '\0';
	if (belflag == 1)
		printw("\007");
	if (mhiflag == 1)
		standout();
	printw("%s", buf);
	if (mhiflag == 1)
		standend();
	refresh();
	sleep(2);
	move(22, 0);
	clrtoeol();
	move(y, x);
	refresh();
}

/*
 * the help file of the menu (menu.hlp), page by page
 */
whelp(win, sel)
WINDOW *win;
char *sel;
{
	char fname[82];
	char *user;
	FILE *fp;
	char line[81];
	char blank[81];
	int i;
	int row;
	int len;
	int n;

	for (i = 0; i < 80; i++)
		blank[i] = ' ';
	blank[i] = '\0';
	strcpy(fname, file);
	strcat(fname, ".hlp");
	if ((fp = fopen(fname, "r")) == NULL)
		return (0);
	wclear(win);
	i = 0;
	row = 2;
	wmove(win, 0, 0);
	user = getlogin();
	strcpy(line, "Help for ");
	strcat(line, save);
	strcat(line, ". User = ");
	strcat(line, user);
	strcat(line, ". ");
	len = strlen(line);
	if (wrkdir[0]) {
		if ((n = strlen(wrkdir)) + len + 12 < 81) {
			strcat(line, "Directory = ");
			strcat(line, wrkdir);
		}
	} else if ((n = strlen(home)) + len + 12 < 81) {
		strcat(line, "Directory = ");
		strcat(line, home);
	}
	len = strlen(line);
	if ((n = 79 - len) > 0)
		strncat(line, blank, n);
	if (hhiflag == 1)
		wstandout(win);
	printw("%s", line);
	if (hhiflag == 1)
		wstandend(win);
	while (fgets(line, 80, fp) != NULL) {
		wmove(win, row, i);
		printw("%s", line);
		if (++row < 19)
			continue;
		win->_clear = 1;
		if (row == 2)
			break;
		noecho();
		wrefresh(win);
		echo();
		printf("\n\n%s (%s; %s) : ", hlpmsg, hlpres, hlpxit);
		if ((row = getchar()) == 'b') {
			row = getchar();
			rewind(fp);
		} else if (row == 'x') {
			row = getchar();
			goto out;
		}
		row = 2;
	}
	while (row < 19) {
		wmove(win, row, i);
		printw("%s", blank);
		row++;
	}
	win->_clear = 1;
	noecho();
	wrefresh(win);
	echo();
	printf("\n\n%s (%s) : ", retmsg, hlpres);
	if ((row = getchar()) == 'b') {
		row = getchar();
		rewind(fp);
		whelp(win, sel);
	}
	fclose(fp);
out:
	return (1);
}

/*
 * a name of a menu: letters, digits and punctuation only
 */
alpha(s)
char *s;
{
	int c;
	int i;
	int t;

	if (!*s)
		return (0);
	for (i = 0; s[i]; i++) {
		c = s[i];
		if ((t = isalnum(c)) == 0 && (t = ispunct(c)) == 0)
			return (0);
	}
	return (1);
}

/*
 * open a menu in the menu directory (menupath(5): $MENUPATH, ~/.menupath, /etc/menupath, $HOME)
 */
FILE *
menopn(name)
char *name;
{
	int i;
	int found;
	char buf[80];
	FILE *fp;
	FILE *mfp;

	strcpy(buf, name);
	if (!gotpath) {
		if ((fp = fopen(upath, "r")) == NULL)
			found = 0;
		else {
			fgets(root, 80, fp);
			found = root[0] == '\0' ? 0 : 1;
			fclose(fp);
		}
		if (!found) {
			if ((fp = fopen(gpath, "r")) == NULL)
				found = 0;
			else {
				fgets(root, 80, fp);
				found = root[0] == '\0' ? 0 : 1;
				fclose(fp);
			}
		}
		if (found) {
			for (i = 0; root[i] != '\n'; i++)
				if (!root[i])
					break;
			root[i] = '/';
			i++;
			root[i] = '\0';
		} else
			strcpy(root, home);
		gotpath = 1;
	}
	strcpy(file, root);
	strcat(file, buf);
	if ((mfp = fopen(file, "r")) != NULL) {
		strcpy(last, save);
		strcpy(save, buf);
	}
	return (mfp);
}

/*
 * a number of digits only, else -1
 */
atou(s)
char *s;
{
	int n;

	n = 0;
	if (!*s)
		return (-1);
	while (*s) {
		if (*s < '0' || *s > '9')
			return (-1);
		n = n * 10 + *s - '0';
		s++;
	}
	return (n);
}

/*
 * the head of the screen: the home directory of the menu (@dir), the header lines of the menu file, date, time, port
 */
vheader(n, fp)
int n;
FILE *fp;
{
	int i;
	int c;
	int j;
	int k;
	int hour;
	int min;
	char ap[3];
	char field[27];
	char line[54];
	char *cp;
	char date[29];
	char tbuf[26];
	char tm[26];
	char sp[81];
	long now;

	clear();
	if (hhiflag == 1)
		standout();
	if ((c = getc(fp)) != '@') {
		ungetc(c, fp);
		wrkdir[0] = '\0';
	} else {
		for (i = 0; c != '\n'; i++) {
			c = getc(fp);
			wrkdir[i] = c;
		}
		i--;
		wrkdir[i] = '\0';
	}
	for (i = 0; i < n; i++) {
		move(i, 0);
		for (j = 0; (c = getc(fp)) != ':'; ) {
			if (c == '\n')
				continue;
			field[j] = c;
			j++;
		}
		for (; j < 26; j++)
			field[j] = ' ';
		field[26] = '\0';
		printw(field);
		move(i, 27);
		for (j = 0; (c = getc(fp)) != ':'; ) {
			if (c == '\n')
				continue;
			field[j] = c;
			j++;
		}
		if (ctrflag == 1 && j < 25) {
			c = (26 - j) / 2;
			for (k = 0; k < c; k++)
				sp[k] = ' ';
			sp[k] = '\0';
			strcat(sp, field);
			strcpy(field, sp);
			j += c;
		}
		for (; j < 26; j++)
			field[j] = ' ';
		field[26] = '\0';
		printw(field);
	}
	while ((c = getc(fp)) == '\n' || c == '\t' || c == ' ')
		;
	ungetc(c, fp);
	time(&now);
	cp = ctime(&now);
	strcpy(tbuf, cp);
	strncpy(date, tbuf, 10);
	date[10] = '\0';
	if (date[8] < '0' || date[8] > '9')
		date[8] = '0';
	for (c = 11, j = 0; c < 19; c++, j++)
		tm[j] = tbuf[c];
	tm[j] = '\0';
	if (tzflag == 1) {
		strncpy(ap, tm, 2);
#ifdef SHIPPED
		/* ap[2] is not set: the original reads what the frame holds there (a 0) */
		ap[2] = '\0';
#endif
		hour = atou(ap);
		for (c = 3, j = 0; c < 5; c++, j++)
			ap[j] = tm[c];
		ap[j] = '\0';
		min = atou(ap);
		strcpy(ap, am);
		if (hour == 12) {
			if (min)
				strcpy(ap, pm);
		} else if (hour == 0) {
			if (!min)
				strcpy(ap, pm);
			hour = 12;
		} else if (hour > 12) {
			strcpy(ap, pm);
			hour = hour - 12;
		}
	}
	move(0, 54);
	if (tzflag == 0)
		printw("%s.     (%s)", date, tm);
	else if (tzflag == 1)
		printw("%s.     (%02d:%02d %s)", date, hour, min, ap);
	c = ttyslot();
	c--;
	strcpy(date, save);
	strcat(date, "              ");
	date[14] = '\0';
	move(1, 54);
	if (c == 1)
		printw("[%s] %s: co.", date, portstr);
	else if (c < 0)
		printw("[%s] %s: ??.", date, portstr);
	else
		printw("[%s] %s: %02d.", date, portstr, c);
	if (hhiflag == 1)
		standend();
}

/*
 * the options of the menu file: command:type:description, at most MAXOPT
 */
getmen(fp)
FILE *fp;
{
	int c;
	int n;
	int i;
	char buf[82];

	for (n = 0; n < MAXOPT; n++) {
		sels[n].num = n;
		for (i = 0; i < 80; i++) {
			if ((c = getc(fp)) == ':')
				break;
			if (c == EOF)
				return (n);
			sels[n].cmd[i] = c;
		}
		sels[n].cmd[i] = '\0';
		for (i = 0; i < 80; i++) {
			if ((c = getc(fp)) == ':')
				break;
			if (c == EOF)
				return (n);
			buf[i] = c;
		}
		buf[i] = '\0';
		sels[n].type = atou(buf);
		for (i = 0; i < 80; i++) {
			if ((c = getc(fp)) == '\n')
				break;
			if (c == EOF)
				return (n);
			sels[n].desc[i] = c;
		}
		sels[n].desc[i] = '\0';
	}
	return (n);
}

/*
 * the options on the screen, in one or two columns, and the prompt
 */
vload(n, op)
int n;
struct option *op;
{
	int i;
	int row;
	int col;
	int two;

	row = 3;
	if (colflag == 1 || n <= 4) {
		for (i = 0; i < n; i++, row++) {
			move(row, 23);
			if (ohiflag == 1)
				standout();
			printw("%2d", op->num);
			if (ohiflag == 1)
				standend();
			printw(". %s", op->desc);
			if (n < 9)
				row++;
			op++;
		}
	} else {
		col = 0;
		two = 0;
		for (i = 0; i < n; i++, row++) {
			move(row, col);
			if (ohiflag == 1)
				standout();
			printw("%2d", op->num);
			if (ohiflag == 1)
				standend();
			printw(". %s", op->desc);
			if (!two && n / 2 < i) {
				col = 40;
				row = 2;
				two = 1;
			}
			op++;
		}
	}
	row++;
	if (colflag == 1 || n <= 4)
		move(row, 27);
	else
		move(row, 44);
	printw(prompt);
}

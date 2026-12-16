/*
 * zmprint - the documentation of a menu (mkmenu(1)): the screen of the menu, its options and its help screens, on the
 * standard output.
 * No source known: written from the binary (/usr/bin/zmprint of WEGA 3.1, no SCCS lines); a sibling of zmenu.c. The global
 * names are those of its symbol table; the locals are guessed.
 */

#include <stdio.h>

#define MAXOPT	32

struct option {
	int	num;		/* the number shown */
	int	type;		/* 0: a menu, 1: sh, 2: csh */
	char	cmd[81];	/* the command or the menu */
	char	desc[81];	/* the description */
};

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
int	intflag = 0;
char	file[80] = ".menu";
char	prompt[80] = "Please make a selection: ";

char	root[80];
char	home[80];
char	wrkdir[80];
struct option sels[MAXOPT];
char	save[80];

char	*getenv(), *getlogin();
FILE	*menopn();

main(argc, argv)
int argc;
char **argv;
{
	int i;
	int c;
	int j;
	int unused1;
	char buf[20];
	int unused2;
	int nhdr;
	int nopts;
	int line;
	int sel;
	int unused3;
	char *cp;
	FILE *fp;

	nhdr = 2;
	cp = getenv("ZMINTIGN");
	strcpy(home, cp);
	if ((i = strcmp(home, "YES")) == 0)
		intflag = 1;
	if ((cp = getenv("MENUPATH")) != NULL) {
		strcpy(root, cp);
		if (strcmp(root, "/"))
			strcat(root, "/");
		gotpath = 1;
	}
	cp = getenv("ZMSHELL");
	strcpy(home, cp);
	if ((i = strcmp(home, "/bin/sh")) == 0)
		shflag = 1;
	if ((i = strcmp(home, "/bin/csh")) == 0)
		shflag = 2;
	else
		shflag = 0;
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
	if ((fp = menopn(file)) == NULL) {
		fprintf(stderr, "%s: can't open %s.\n", argv[0], file);
		exit(1);
	}
	rewind(fp);
	pheader(nhdr, fp);
	nopts = getmen(fp);
	if (nopts > 16)
		colflag = 2;
	for (line = mprint(nopts, sels); line < 22; line++) {
		printf("|                                        ");
		printf("                                        |\n");
	}
	printf(".----------------------------------------");
	printf("----------------------------------------.\n");
	printf("\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n");
	printf("\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n");
	line = 7;
	printf("========================================");
	printf("========================================\n");
	printf("DOCUMENTATION FOR: %s\n\n", file);
	printf("Menu Home Directory = ");
	if (wrkdir[0] == '\0')
		printf("User's home directory.\n\n");
	else
		printf("%s\n\n", wrkdir);
	printf("Option  Command Type  Command           ");
	printf("                                        \n");
	printf("------  ------------  ------------------");
	printf("----------------------------------------\n");
	for (j = 0; j < nopts; j++) {
		printf("  %2d    ", sels[j].num);
		switch (sels[j].type) {
		case 0:
			if (sels[j].cmd[0] == '\0')
				printf("Exit        ");
			else
				printf("Menu        ");
			break;
		case 1:
			printf("Bourne shell");
			break;
		case 2:
			printf("C shell     ");
			break;
		default:
			printf("Invalid     ");
		}
		printf("  %s\n", sels[j].cmd);
	}
	for (line = line + nopts; line < 56; line++)
		printf("\n");
	line = phelp();
}

long	time();
char	*ctime();
int	atou(), ttyslot(), ungetc();

/*
 * the help file of the menu (menu.hlp) in boxes of 17 lines, two to a page
 */
phelp()
{
	char fname[82];
	char *user;
	FILE *fp;
	char line[81];
	char head[81];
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
	i = 0;
	user = getlogin();
	strcpy(head, "Help for ");
	strcat(head, save);
	strcat(head, ". User = ");
	strcat(head, user);
	strcat(head, ". ");
	len = strlen(head);
	if (wrkdir[0]) {
		if ((n = strlen(wrkdir)) + len + 12 < 81) {
			strcat(head, "Directory = ");
			strcat(head, wrkdir);
		}
	} else if ((n = strlen(home)) + len + 12 < 81) {
		strcat(head, "Directory = ");
		strcat(head, home);
	}
	len = strlen(head);
	if ((n = 80 - len) > 0)
		strncat(head, blank, n);
	for (;;) {
		if (fgets(line, 80, fp) == NULL) {
			if (i == 0)
				printf("Help file for this menu is empty.\n");
			return (1);
		}
		row = 1;
		len = strlen(line);
		if ((n = 80 - len) > 0) {
			len--;
			line[len] = '\0';
			strncat(line, blank, ++n);
		} else
			line[80] = '\0';
		printf("========================================");
		printf("========================================\n");
		printf("HELP SCREENS FOR %s\n", file);
		for (;;) {
			i++;
			printf("\n.----------------------------------------");
			printf("----------------------------------------.\n");
			printf("|%s|\n", head);
			printf("|%s|\n", blank);
			if (row) {
				printf("|%s|\n", line);
				row = 1;
			} else
				row = 0;
			while (fgets(line, 80, fp) != NULL) {
				len = strlen(line);
				if ((n = 80 - len) > 0) {
					len--;
					line[len] = '\0';
					strncat(line, blank, ++n);
				} else
					line[80] = '\0';
				printf("|%s|\n", line);
				if (++row >= 17)
					break;
			}
			if (row < 17) {
				for (; row < 17; row++)
					printf("|%s|\n", blank);
				printf("|%s|\n", blank);
				printf("|%s|\n", blank);
				printf("|Depress RETURN to continue ('b' will res");
				printf("tart) :                                 |\n");
				printf("|%s|\n", blank);
				printf("|%s|\n", blank);
				printf(".----------------------------------------");
				printf("----------------------------------------.\n");
				return (1);
			}
			printf("|%s|\n", blank);
			printf("|%s|\n", blank);
			printf("|Depress RETURN for more ('b' will restar");
			printf("t; 'x' will exit) :                     |\n");
			printf("|%s|\n", blank);
			printf("|%s|\n", blank);
			printf(".----------------------------------------");
			printf("----------------------------------------.\n");
			if (i % 2 == 0)
				break;
			row = 0;
		}
	}
}

/*
 * open a menu below the menu path (MENUPATH, $HOME/.menupath, /etc/menupath, else the home directory)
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
	if ((mfp = fopen(file, "r")) != NULL)
		strcpy(save, buf);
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
pheader(n, fp)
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
	printf(".----------------------------------------");
	printf("----------------------------------------.\n");
	for (i = 0; i < n; i++) {
		for (j = 0; (c = getc(fp)) != ':'; ) {
			if (c == '\n')
				continue;
			field[j] = c;
			j++;
		}
		for (; j < 26; j++)
			field[j] = ' ';
		field[26] = '\0';
		printf("|%s ", field);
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
		printf("%s ", field);
		if (i == 0) {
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
				/* ap[2] is not set: the original reads what the frame holds there */
				ap[2] = '\0';
#endif
				hour = atou(ap);
				for (c = 3, j = 0; c < 5; c++, j++)
					ap[j] = tm[c];
				ap[j] = '\0';
				min = atou(ap);
				strcpy(ap, "AM");
				if (hour == 12) {
					if (min)
						strcpy(ap, "PM");
				} else if (hour == 0) {
					if (!min)
						strcpy(ap, "PM");
					hour = 12;
				} else if (hour > 12) {
					strcpy(ap, "PM");
					hour = hour - 12;
				}
			}
			if (tzflag == 0)
				printf("%s.     (%s)|\n", date, tm);
			else if (tzflag == 1)
				printf("%s.     (%02d:%02d %s)|\n", date, hour, min, ap);
		} else {
			c = ttyslot();
			c--;
			strcpy(date, save);
			strcat(date, "              ");
			date[14] = '\0';
			if (c == 1)
				printf("[%s] Port: co.|\n", date);
			else if (c < 0)
				printf("  [%s] Port: ??.|\n", date);
			else
				printf("  [%s] Port: %02d.|\n", date, c);
		}
	}
	while ((c = getc(fp)) == '\n' || c == '\t' || c == ' ')
		;
	ungetc(c, fp);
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
 * the options in the box of the screen, in one or two columns, and the prompt; the number of lines
 */
mprint(n, op)
int n;
struct option *op;
{
	int i;
	int row;
	char buf[122];
	struct option *p1;
	struct option *p2;
	int half;
	int cnt;

	row = 0;
	if (colflag == 1 || n <= 4) {
		printf("|                                        ");
		printf("                                        |\n");
		row++;
		for (i = 0; i < n; i++) {
			printf("|                       ");
			printf("%2d", op->num);
			strcpy(buf, op->desc);
			strcat(buf, "                              ");
			strcat(buf, "                              ");
			buf[53] = '\0';
			printf(". %s|\n", buf);
			row++;
			if (n < 17) {
				printf("|                                        ");
				printf("                                        |\n");
				row++;
			}
			op++;
		}
		printf("|                                        ");
		printf("                                        |\n");
		printf("|                                        ");
		printf("                                        |\n");
		strcpy(buf, "                           ");
		strcat(buf, prompt);
		strcat(buf, "                                        ");
		strcat(buf, "                    ");
		buf[80] = '\0';
		printf("|%s|\n", buf);
		row += 3;
	} else {
		half = n / 2;
		cnt = 0;
		printf("|                                        ");
		printf("                                        |\n");
		row++;
		for (i = 0; i < half + 2; i++) {
			p1 = &op[i];
			p2 = p1 + half + 2;
			strcpy(buf, p1->desc);
			strcat(buf, "                                      ");
			buf[36] = '\0';
			printf("|%2d", p1->num);
			printf(". %s", buf);
			if (i + half + 2 < n) {
				strcpy(buf, p2->desc);
				strcat(buf, "                                      ");
				buf[36] = '\0';
				printf("%2d", p2->num);
				printf(". %s|\n", buf);
			} else if (++cnt != 2)
				printf("                                        |\n");
			else {
				strcpy(buf, prompt);
				strcat(buf, "                    ");
				strcat(buf, "                    ");
				buf[36] = '\0';
				printf("    %s|\n", buf);
			}
			row++;
		}
	}
	return (row);
}

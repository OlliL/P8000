/*
 * getfield - the input of one field of a trouble report (str.c); the type of problem.
 * No source known: written from the binary (/usr/bin/str of WEGA 3.1: getfield.c 1.1 09/12/83); the names are guessed.
 */

#include <stdio.h>

static char sccsid[] = "@[$]getfield.c\t1.1  09/12/83 21:59:46 - 87wega3.2";
char	*helptab[] = {
	"d[isaster]\n",
	"ma[jor]\n",
	"mi[nor]\n",
	"s[uggestion]\n",
	0
};

extern int field, last, again;

/*
 * a valid type of problem; '?' lists them
 */
chktype(s)
char *s;
{
	register char **p;

	if (*s == '?') {
		p = helptab;
		goto test;
	loop:
		printf("%s\n", *p++);
	test:
		if (*p)
			goto loop;
	} else if (matchsev(s))
		return (1);
	return (0);
}

/*
 * the answer to prompt up to the character delim (or the end of the input) into buf; "!e" calls for the editor
 */
getfield(prompt, delim, buf)
char *prompt;
char delim;
char *buf;
{
	register char *p;
	char c;
	int bang;
	int edit;

	bang = 0;
	edit = 0;
	p = buf;
	clearerr(stdin);
	printf("%s", prompt);
	while (!edit) {
		c = getchar();
		if (c == delim)
			break;
		if (feof(stdin))
			break;
		if (ferror(stdin))
			fatal("error on input: aborted", -3);
		if (c == 'e' && bang) {
			neweditor();
			edit++;
			if (last == field)
				again++;
			else
				again = 0;
			continue;
		}
		if (c == '!' && bang) {
			*p++ = c;
			bang = 0;
			continue;
		}
		if (c == '!' && !bang && p == buf) {
			bang++;
			continue;
		}
		*p++ = c;
	}
	*p = '\0';
	return (edit);
}

char	*sevtab[] = {
	"disaster",
	"major",
	"minor",
	"suggestion",
	0
};
int	sevlen[] = { 1, 2, 2, 1 };

/*
 * the type of problem by its abbreviation: the full name into s
 */
matchsev(s)
char *s;
{
	register char **tp;
	register int i;
	int unused1;
	int unused2;

	for (tp = sevtab, i = 0; *tp; tp++, i++)
		if (strncmp(s, *tp, sevlen[i]) == 0)
			break;
	if (*tp) {
		strcpy(s, *tp);
		return (1);
	}
	return (0);
}

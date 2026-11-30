static char sccsid[] = "@[$]datem.c\t1.6  03/03/83 19:56:37 - 87wega3.2";

#include <stdio.h>
#include <ctype.h>
#include <signal.h>
#include <time.h>

char *months[] = {
	0, "jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec"
};

char dbuf[11];		/* the argument of date(1): mmddhhmmyy */
int year;

struct tm *localtime();
char *ctime();
long time();

timeout()
{
	printf("\nTimeout - No user reply after 2 minutes\n");
	exit(0);
}

main()
{
	int ok;
	char line[512];
	long now;
	struct tm *tm;
	char *s;

	signal(SIGINT, SIG_IGN);
	signal(SIGQUIT, SIG_IGN);
	dbuf[10] = 0;
	ok = 0;
	time(&now);
	tm = localtime(&now);
	sprintf(&dbuf[8], "%02d", tm->tm_year);
	sprintf(&dbuf[0], "%02d", tm->tm_mon + 1);
	sprintf(&dbuf[2], "%02d", tm->tm_mday);
	s = ctime(&now);
	printf("Last known date and time: %s\n", s);
	signal(SIGALRM, timeout);
	alarm(120);
	while (!ok) {
		printf("Enter Date (MM/DD/YY or <cr>): ");
		if (gets(line) == NULL) {
			clearerr(stdin);
			continue;
		}
		alarm(0);
		if (line[0] == 0)
			break;
		ok = date(line);
	}
	ok = 0;
	while (!ok) {
		printf("Enter Time (HH:MM): ");
		if (gets(line) == NULL) {
			clearerr(stdin);
			continue;
		}
		if (line[0] == 0) {
			printf("A time must be specified!  Try again\n\n");
			continue;
		}
		ok = tim(line);
	}
	sprintf(&dbuf[8], "%2d", year);
	execl("/bin/date", "/bin/date", dbuf, 0);
	perror("date");
	exit(0);
}

date(str)
char *str;
{
	register char *s;
	char *f[6];
	register n;
	int mon, day;

	s = str;
	day = 0;
	mon = 0;
	for (n = 0; n < 6; n++) {
		f[n] = s;
		while (*s != '-' && *s != '/' && *s)
			s++;
		if (*s == 0)
			break;
		*s++ = 0;
	}
	if (n != 2) {
		printf("Invalid date, format is MM/DD/YY; Try again\n\n");
		return (0);
	}
	if (isdigit(*f[1])) {
		n = atoi(f[1]);
		if (n < 1 || n > 31) {
			printf("Invalid day specified; Try again\n\n");
			return (0);
		}
		day = n;
	} else {
		for (n = 1; n < 13; n++) {
			for (s = f[1]; *s; s++)
				if (isupper(*s))
					*s = *s + 'a' - 'A';
			if (strcmp(months[n], f[1]) == 0) {
				mon = n;
				break;
			}
		}
		if (n >= 13) {
			printf("Invalid month specified; Try again\n\n");
			return (0);
		}
	}
	if (day == 0) {
		n = atoi(f[0]);
		if (n < 1 || n > 31) {
			printf("Invalid day specified; Try again\n\n");
			return (0);
		}
		day = n;
	} else {
		n = atoi(f[0]);
		if (n < 1 || n > 12) {
			printf("Invalid month specified; Try again\n\n");
			return (0);
		}
		mon = n;
	}
	sprintf(&dbuf[0], "%02d", mon);
	sprintf(&dbuf[2], "%02d", day);
	if (strlen(f[2]) > 2) {
		printf("Invalid year specified; Try again\n\n");
		return (0);
	}
	if (!isdigit(f[2][0]) || !isdigit(f[2][1])) {
		printf("Invalid year specified; Try again\n\n");
		return (0);
	}
	if (atoi(f[2]) < 81 || atoi(f[2]) > 99) {
		printf("Invalid year specified; Try again\n\n");
		return (0);
	}
	year = atoi(f[2]);
	return (1);
}

tim(str)
char *str;
{
	int t[6];
	register char *s;
	register char *p;
	register n;

	s = str;
	for (n = 0; n < 6; n++) {
		p = s;
		while (*s != ':' && *s)
			s++;
		if (*s) {
			*s++ = 0;
			t[n] = atoi(p);
		} else {
			t[n] = atoi(p);
			break;
		}
	}
	if (n >= 3 || n < 1) {
		printf("Invalid time specified; Try again\n\n");
		return (0);
	}
	if (t[0] < 0 || t[0] >= 24) {
		printf("Invalid hour specified (24 hour clock); Try again\n\n");
		return (0);
	}
	sprintf(&dbuf[4], "%02d", t[0]);
	if (t[1] < 0 || t[1] >= 60) {
		printf("Invalid minutes specified; Try again\n\n");
		return (0);
	}
	sprintf(&dbuf[6], "%02d", t[1]);
	return (1);
}

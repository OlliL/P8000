/*
 * pnpsplit splits interval into prime & nonprime portions
 * ONLY ROUTINE THAT KNOWS ABOUT HOLIDAYS AND DEFN OF PRIME/NONPRIME
 * WEGA (acctcon1 of 03/83): the year and the holidays are read from /usr/lib/acct/holidays at every call
 */
#include "acctdef.h"
#include <stdio.h>
#include <time.h>
static	thisyear = 0;
static	holidays[50] = {0};

/*
 *	prime(0) and nonprime(1) times during a day
 *	for BTL, prime time is 9AM to 5PM
 */
static struct hours {
	int	h_sec;
	int	h_min;
	int	h_hour;
	int	h_type;		/* prime/nonprime of previous period */
} h[] = {
	0,	0,	9,	NP,	/* 9AM, BTL prime starts */
	0,	0,	17,	P,	/* 5PM, BTL prime ends */
	60,	59,	23,	NP,	/* daysend */
	-1
};
int	daysend[]	= {60, 59, 23};

struct tm *localtime();
long	tmsecs();

/*
 * split interval of length etime, starting at start into prime/nonprime
 * values, return as result
 * input values in seconds
 */
pnpsplit(start, etime, result)
long start, etime, result[2];
{
	struct tm cur, end;
	long tcur, tend;
	long tmp;
	register sameday;
	register struct hours *hp;
	FILE *fp;
	char buf[100];
	int i;

	if ((fp = fopen("/usr/lib/acct/holidays", "r")) == NULL) {
		perror("/usr/lib/acct/holidays");
		exit(1);
	}
	fgets(buf, 100, fp);
	sscanf(buf, "%d", &thisyear);
	i = 0;
	do {
		fgets(buf, 100, fp);
		sscanf(buf, "%d", &holidays[i]);
	} while (holidays[i++] != -1);
	fclose(fp);
	if (thisyear)
		checkhol();

	tcur = start;
	tend = start+etime;
	copyn(&end, localtime(&tend), sizeof(end));
	result[P] = 0;
	result[NP] = 0;

	while (tcur < tend) {	/* one iteration per day or part thereof */
		copyn(&cur, localtime(&tcur), sizeof(cur));
		sameday = cur.tm_yday == end.tm_yday;
		if (ssh(&cur)) {	/* ssh:only NP */
			if (sameday) {
				result[NP] += tend-tcur;
				break;
			} else {
				tmp = tmsecs(&cur, daysend);
				result[NP] += tmp;
				tcur += tmp;
			}
		} else {	/* working day, P or NP */
			for (hp = h; tmless(hp, &cur); hp++);
			for (; hp->h_sec >= 0; hp++) {
				if (sameday && tmless(&end, hp)) {
					result[hp->h_type] = tend-tcur;
					tcur = tend;
					break;	/* all done */
				} else {	/* time to next P/NP change */
					tmp = tmsecs(&cur, hp);
					result[hp->h_type] += tmp;
					tcur += tmp;
					cur.tm_sec = hp->h_sec;
					cur.tm_min = hp->h_min;
					cur.tm_hour = hp->h_hour;
				}
			}
		}
	}
}

/*
 *	starting day after Christmas, complain if holidays not yet updated
 */
checkhol()
{
	register struct tm *tp;
	long t;

	time(&t);
	tp = localtime(&t);
	tp->tm_year += 1900;
	if ((tp->tm_year == thisyear && tp->tm_yday > 359) ||
		tp->tm_year > thisyear)
		fprintf(stderr, "*** EDIT /usr/lib/acct/holidays WITH NEW HOLIDAYS ***\n");
	thisyear = 0;
}

/*
 * ssh returns 1 if Sat, Sun, or Holiday
 */
ssh(ltp)
register struct tm *ltp;
{
	register i;

	if (ltp->tm_wday == 0 || ltp->tm_wday == 6)
		return(1);
	for (i = 0; holidays[i] >= 0; i++)
		if (ltp->tm_yday ==  holidays[i])
			return(1);
	return(0);
}

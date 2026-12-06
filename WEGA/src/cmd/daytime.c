static char sccsid[] = "@[$]daytime.c\t1.1  07/23/82 23:05:35 - 87wega3.2";
/* Copyright (c) 1979 Regents of the University of California */
/*
 * Print out the time to a human desirable
 * accuracy.
 *
 * Author: Kurt Shoens (UCB) July 11, 1978
 */

char *hourNames[] {
	"midnight",
	"one",
	"two",
	"three",
	"four",
	"five",
	"six",
	"seven",
	"eight",
	"nine",
	"ten",
	"eleven",
	"noon",
	0
};

char *quadrants[] {
	"o' clock",
	"five after",
	"ten after",
	"quarter past",
	"20 after",
	"25 after",
	"half past",
	"25 'til",
	"20 'til",
	"quarter 'til",
	"10 'til",
	"5 'til",
	0
};

main(argc, argv)
	char **argv;
{
	int hour, min, q, tv[2];
	int *t;
	char *hs, *qs;

	time(tv);
	t = localtime(tv);
	hour = t[2];
	min = t[1];
	if (argc >= 3) {
		hour = atoi(argv[1]);
		min = atoi(argv[2]);
	}
	q = (min+3) / 5;
	if (q >= 12) {
		q = 0;
		hour++;
	}
	if (q > 6)
		hour++;
	if (hour >= 24)
		hour = 0;
	if (hour > 12)
		hour =- 12;
	hs = hourNames[hour];
	qs = quadrants[q];
	if ((hour == 12 || hour == 0) && q == 0) {
		*hs = raise(*hs);
		printf("%s\n", hs);
		exit(0);
	}
	if (q == 0) {
		*hs = raise(*hs);
		printf("%s %s\n", hs, qs);
		exit(0);
	}
	*qs = raise(*qs);
	printf("%s %s\n", qs, hs);
	exit(0);
}

/*
 * Return the upper case version of the possibly
 * lower case letter.
 */

raise(c)
{
	if (c >= 'a' && c <= 'z')
		c =+ 'A' - 'a';
	return(c);
}

static char sccsid[] = "@[$]shut.c\t1.6  11/24/82 10:49:09 - 87wega3.2";

#include <stdio.h>
#include <signal.h>
#include <setret.h>
#include <utmp.h>

#define NUSERS	50

struct utmp utmp[NUSERS];
char tty[50];
char buf[1024];
ret_buf env;

main(argc, argv)
int argc;
char **argv;
{
	int dtime, btime;
	char c;

	printf("AUTOMATIC SYSTEM SHUTDOWN PROGRAM\n");
	if (argc != 3) {
		if (!isatty(fileno(stdin)))
			error("Standard input is not a tty");
		for (;;) {
			printf("HOW MANY MINUTES UNTIL SYSTEM SHUTDOWN?\007 ");
			scanf("%d%c", &dtime, &c);
			if (dtime >= 5)
				break;
			warn("Minimum time is 5; use halt(m) for fast take_down");
		}
		for (;;) {
			printf("HOW MANY MINUTES BETWEEN WARNING MESSAGES?\007 ");
			scanf("%d%c", &btime, &c);
			if (btime > 0)
				break;
			warn("Time between warnings cannot be <= 0");
		}
	} else {
		sscanf(argv[1], "%d", &dtime);
		sscanf(argv[2], "%d", &btime);
		if (dtime < 5)
			warn("Default minimum down time is 5 minutes");
		if (btime <= 0)
			error("%s", "Time between messages cannot be <= 0");
	}
	shutdown(dtime, btime);
	exit(0);
}

shutdown(dtime, btime)
int dtime, btime;
{
	register secs, t;

	secs = btime * 60;
	for (t = dtime; t > 5; t -= btime) {
		warning(t);
		sleep(t - btime <= 5 ? (t - 5) * 60 : secs);
	}
	for (t = 5; t > 0; t--) {
		warning(t);
		sleep(60);
	}
	printf("FINAL WARNING SENT\n");
	broadcast("\n\n\007\007\007\007Broadcast Message ...\n\n");
	broadcast("FINAL WARNING! SYSTEM WILL SHUT DOWN! \n\n");
}

timeout()
{
	longret(env, 1);
}

broadcast(msg)
char *msg;
{
	int i;
	int j;
	struct utmp *u;
	FILE *f, *tf;
	int n;

	if ((f = fopen("/etc/utmp", "r")) == NULL) {
		fprintf(stderr, "Cannot open /etc/utmp\n");
		exit(1);
	}
	fread(utmp, sizeof(struct utmp), NUSERS, f);
	fclose(f);
	for (i = 0; i < NUSERS; i++) {
		u = &utmp[i];
		if (u->ut_name[0] == 0)
			continue;
		strcpy(tty, "/dev/");
		strcat(tty, u->ut_line);
		if (setret(env)) {
			fclose(tf);
			printf("Timed out on write to '%s'\n", tty);
			continue;
		}
		signal(SIGALRM, timeout);
		alarm(60);
		if ((tf = fopen(tty, "w")) == NULL) {
			fprintf(stderr, "cannot open %s\n", tty);
			exit(1);
		}
		setbuf(tf, buf);
		n = strlen(msg);
		fwrite(msg, n, 1, tf);
		fflush(tf);
		fclose(tf);
		alarm(0);
	}
}

warning(t)
int t;
{
	char msg[100];
	char num[6];

	sprintf(num, "%d", t);
	strcpy(msg, "\007\007\007\007\007SYSTEM GOING DOWN IN ");
	strcat(msg, num);
	strcat(msg, " MINUTES, PLEASE FINISH UP\n");
	console("%s MINUTE WARNING SENT", num);
	broadcast("\n\n\007\007\007\007Broadcast Message ...\n\n");
	broadcast(msg);
}

console(fmt, a)
char *fmt;
{
	register FILE *fp;

	if ((fp = fopen("/dev/console", "w")) == NULL)
		error("Cannot open console");
	fprintf(fp, fmt, a);
	fprintf(fp, "\n");
	fflush(fp);
	fclose(fp);
}

error(fmt, a, b)
char *fmt;
{
	fprintf(stderr, fmt, a, b);
	fprintf(stderr, "\n");
	exit(1);
}

warn(fmt, a, b)
char *fmt;
{
	fprintf(stderr, fmt, a, b);
	fprintf(stderr, "\n");
}

char *dev = "/dev/lp";
static char sccsid[] = "@[$]setlp.c\t1.3  10/25/83 13:56:19 - 87wega3.2";

#include <stdio.h>
#include <sgtty.h>

extern char *optarg;
extern int optind;

main(argc, argv)
int argc;
char **argv;
{
	int lines, cols, indent;
	int fd, c;
	int lflag, wflag, sflag;
	struct lparms lp;

	lflag = 0;
	wflag = 0;
	sflag = 0;
	while ((c = getopt(argc, argv, "l:w:s:d:")) != EOF)
		switch (c) {
		case 'l':
			lflag++;
			lines = number(optarg);
			break;
		case 'w':
			wflag++;
			cols = number(optarg);
			break;
		case 's':
			sflag++;
			indent = number(optarg);
			break;
		case 'd':
			dev = optarg;
			break;
		case '?':
		default:
			usage();
		}
	if (optind < argc)
		usage();
	if ((fd = open(dev, 2)) < 0) {
		fprintf(stderr, "can't open device %s\n", dev);
		exit(-1);
	}
	if (ioctl(fd, SHOWLPR, &lp)) {
		fprintf(stderr, "can't read device parameters\n");
		close(fd);
		exit(-1);
	}
	if (!lflag && !wflag && !sflag) {
		printf("device %s: lines = %d, cols = %d, indent = %d\n", dev, lp.lines, lp.cols, lp.indent);
		close(fd);
		exit(0);
	}
	if (lflag)
		lp.lines = lines;
	if (wflag)
		lp.cols = cols;
	if (sflag)
		lp.indent = indent;
	if (ioctl(fd, SETLPR, &lp)) {
		fprintf(stderr, "can't set device parameters\n");
		close(fd);
		exit(-1);
	}
	close(fd);
	exit(0);
}

usage()
{
	fprintf(stderr, "usage: setlp [-l length] [-w width] [-s start-column] [-d devname]\n");
	exit(-1);
}

number(s)
char *s;
{
	char *p;
	int n;

	n = 0;
	for (p = s; *p; p++)
		if ('0' <= *p && *p <= '9')
			n = n * 10 + (*p - '0');
		else {
			fprintf(stderr, "%s: not a valid decimal number\n", s);
			exit(-1);
		}
	return (n);
}

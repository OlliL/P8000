static char sccsid[] = "@[$]code.c\t1.3  07/23/82 22:28:21 - 87wega3.2";
/*
 * code: the code of every key typed, in raw mode without echo, until DEL.
 * WEGA's own program (no System III source); written from the binary /usr/bin/code.
 */

#include <stdio.h>
#include <ctype.h>
#include <sgtty.h>

char	*names[] = {
	"null", "soh", "stx", "etx", "eot", "enq", "ack", "bel",
	"bs", "ht", "nl", "vt", "np", "cr", "so", "si",
	"dle", "dc1", "dc2", "dc3", "dc4", "nak", "syn", "etb",
	"can", "em", "sub", "esc", "fs", "gs", "rs", "us",
	"sp"
};

main(argc, argv)
char **argv;
{
	struct sgttyb tty, save;
	int i;
	char c;

	if (argc > 1)
		usage("Usage: code");
	gtty(0, &tty);
	save = tty;
	tty.sg_flags |= RAW;
	tty.sg_flags &= ~ECHO;
	stty(0, &tty);
	setbuf(stdin, NULL);
	for (c = getc(stdin), c &= 0177, i = c & 0177; c != '\261'; c = getc(stdin), c &= 0177, i = c & 0177) {
		if (isprint(c) && !isspace(c))
			printf("%c           %02x", c, i);
		else if (c == 0177) {
			printf("<del>       7f\n\r");
			break;
		} else if (isspace(c))
			printf("<%s> ( )  %02x", names[i], i);
		else
			printf("<%s> (^%c)  %02x", names[i], c | 0100, i);
		printf("\r\n");
	}
	stty(0, &save);
}

usage(s)
char *s;
{
	fprintf(stderr, "%s", s);
	fprintf(stderr, "\n");
	exit(-1);
}

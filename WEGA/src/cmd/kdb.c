static char sccsid[] = "@[$]kdb.c\t1.1  08/31/83 11:10:37 -          ";

#include <stdio.h>
#include <nlist.h>

long lseek();

struct nlist nl[] = {
	{ "_kdebug" },
	{ "" }
};
char *namelist = "/wega";
char *kmem = "/dev/kmem";

main(argc, argv)
int argc;
char **argv;
{
	int flag, val, fd;

	if (argc > 2) {
		fprintf(stderr, "usage: %s [on] [off] [y] [n]\n", argv[0]);
		exit(2);
	}
	nlist(namelist, nl);
	if (nl[0].nl_type == 0) {
		fprintf(stderr, "%s: no namelist\n", argv[0]);
		exit(2);
	}
	if (argc == 2) {
		if (*argv[1] == 'y' || strncmp(argv[1], "on") == 0)
			val = 1;
		else if (*argv[1] == 'n' || strncmp(argv[1], "off") == 0)
			val = 0;
		else {
			fprintf(stderr, "bad argument '%s'; must be one of y, n, on, or off\n", argv[1]);
			exit(2);
		}
		if ((fd = open(kmem, 2)) == -1) {
			fprintf(stderr, "%s: could not open %s (read/write)\n", argv[0], kmem);
			perror(kmem);
			exit(2);
		}
	} else if ((fd = open(kmem, 0)) == -1) {
		fprintf(stderr, "%s: could not open %s (read only)\n", argv[0], kmem);
		perror(kmem);
		exit(2);
	}
	if (lseek(fd, nl[0].nl_value, 0) == -1) {
		fprintf(stderr, "%s: lseek failed\n", argv[0]);
		perror(kmem);
		exit(2);
	}
	if (read(fd, &flag, 2) != 2) {
		fprintf(stderr, "%s: could not read %s\n", argv[0], kmem);
		perror(kmem);
		exit(2);
	}
	if (argc == 1) {
		switch (flag) {
		case 0:
			fprintf(stdout, "%s off\n", argv[0]);
			exit(1);
		case 1:
			fprintf(stdout, "%s on\n", argv[0]);
			exit(0);
		default:
			fprintf(stderr, "bad debug flag (%x)\n", flag);
			exit(2);
		}
	} else
		switch (flag) {
		case 0:
		case 1:
			break;
		default:
			fprintf(stderr, "bad debug flag (%x)\n", flag);
			exit(2);
		}
	if (lseek(fd, nl[0].nl_value, 0) == -1) {
		fprintf(stderr, "%s: lseek failed\n", argv[0]);
		perror(kmem);
		exit(2);
	}
	if (write(fd, &val, 2) != 2) {
		fprintf(stderr, "%s: unable to set flag\n", argv[0]);
		perror(kmem);
		exit(2);
	}
	if (lseek(fd, nl[0].nl_value, 0) == -1) {
		fprintf(stderr, "%s: lseek failed\n", argv[0]);
		perror(kmem);
		exit(2);
	}
	if (read(fd, &flag, 2) != 2) {
		fprintf(stderr, "%s: could not reread %s\n", argv[0], kmem);
		perror(kmem);
		exit(2);
	}
	if (val != flag) {
		fprintf(stderr, "%s: write did not stick %x != %x\n", argv[0], val, flag);
		exit(2);
	}
	switch (flag) {
	case 0:
		fprintf(stdout, "%s off\n", argv[0]);
		exit(1);
	case 1:
		fprintf(stdout, "%s on\n", argv[0]);
		exit(0);
	default:
		fprintf(stderr, "bad debug flag (%x)\n", flag);
		exit(2);
	}
}

#include <isam.h>
/* mkisam NAME N: a C-ISAM file NAME with N records of 20 bytes, a primary index (bytes 0-3, long) and a second one
   (bytes 4-13, char, duplicates); every third record deleted */
main(argc, argv)
char **argv;
{
	struct keydesc k, k2;
	char rec[20];
	int fd, i, n;

	n = atoi(argv[2]);
	k.k_flags = ISNODUPS;
	k.k_nparts = 1;
	k.k_start = 0;
	k.k_leng = 4;
	k.k_type = LONGTYPE;
	if ((fd = isbuild(argv[1], 20, &k, ISINOUT + ISEXCLLOCK)) < 0) {
		printf("isbuild %d\n", iserrno);
		exit(1);
	}
	k2.k_flags = ISDUPS;
	k2.k_nparts = 1;
	k2.k_start = 4;
	k2.k_leng = 10;
	k2.k_type = CHARTYPE;
	if (isaddindex(fd, &k2) < 0)
		printf("isaddindex %d\n", iserrno);
	for (i = 1; i <= n; i++) {
		stlong((long)(i * 7 % 101), rec);
		sprintf(rec + 4, "name%05d", i % 13);
		sprintf(rec + 14, "%5d", i);
		if (iswrite(fd, rec) < 0)
			printf("iswrite %d %d\n", i, iserrno);
	}
	for (i = 3; i <= n; i += 3) {
		stlong((long)(i * 7 % 101), rec);
		if (isdelete(fd, rec) < 0)
			printf("isdelete %d %d\n", i, iserrno);
	}
	isclose(fd);
	exit(0);
}

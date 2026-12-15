/*
 * scgov.c: /usr/bin/plzcg 0x0044..0x021a, the overlay loader of plzcg: reads the data of a pass (/usr/lib/plzcg2d,
 * plzcg3d) into the data space from base on and execs its code (/usr/lib/plzcg2, plzcg3). Written from the binary;
 * ccv0z without -O, as plz/asm/dsasov.c.
 */
char sccsid[] = "@[$]/plz/cg/cg0/scgov.c	1.1 12/03/81 17:44:51 87wega3.2c.";
char *ovfiles[] = {
	"/usr/bin/plzcg", "/usr/lib/plzcg2", "/usr/lib/plzcg3",
	"/usr/lib/plzcgd", "/usr/lib/plzcg2d", "/usr/lib/plzcg3d"
};
char *datafile;
char *codefile;
extern int errno;

scgov(base, pass)
{
	register int err;
	register char *msg;

	if ((err = scgdov(base, pass)) == 0) {
		err = 7;
		execve(codefile, 0, 0);
		printf("errno: %d\n", errno);
	}
	switch (err) {
	case 1:
		msg = "File not found";
		break;
	case 2:
	case 4:
	case 5:
		msg = "Read error";
		break;
	case 3:
	case 6:
		msg = "Invalid overlay file format";
		break;
	case 7:
		msg = "I-space overlay error";
		break;
	}
	printf("Overlay file: %s\n%s\n", codefile, msg);
	if (err < 4)
		return (err);
	exit(99);
}

scgdov(base, pass)
{
	register int err;
	register int n;
	unsigned hdr[12];
	unsigned segs[8];
	int fd;
	int x;
	long off;
	char *p;

	switch (pass) {
	case 1:
		codefile = ovfiles[0];
		datafile = ovfiles[3];
		break;
	case 2:
		codefile = ovfiles[1];
		datafile = ovfiles[4];
		break;
	case 3:
		codefile = ovfiles[2];
		datafile = ovfiles[5];
		break;
	default:
		printf("scgdov: bad ovfflag %d\n", pass);
		exit(0);
	}
	p = 0;
	err = 1;
	if ((fd = open(datafile, 0)) == -1)
		goto out;
	err++;
	if (read(fd, hdr, 24) != 24)
		goto out;
	err++;
	if (hdr[0] != 0xE705)
		goto out;
	err++;
	if (read(fd, segs, 16) != 16)
		goto out;
	err++;
	off = segs[2] + (long)base;
	lseek(fd, off, 1);
	n = segs[3] - base - 2;
	if (n != read(fd, p + base, n))
		goto out;
	err++;
	if (*(int *)(p + base) != 0x8E38)
		goto out;
	err = 0;
out:
	close(fd);
	return (err);
}

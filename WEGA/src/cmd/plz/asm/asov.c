/*
 * asov.c: /bin/as 0x0052..0x01de, the overlay loader of as: reads the data of pass 2 (/lib/as2d, /lib/asz2d)
 * into the data space from base on and execs the code (/lib/as2, /lib/asz2). Written from the binary; compiled by
 * ccv0 without -O it is equal but for the moves of a register to itself of the compiler of Zilog (`ld r7,r7`,
 * `ld r6,r6` at the start of overlay; increment 170 step 5).
 */
char *ovfiles[] = { "/lib/as2", "/lib/asz2", "/lib/as2d", "/lib/asz2d" };
char *codefile;
char *datafile;
extern int errno;

overlay(base, zflag)
{
	register int err;
	register char *msg;

	if ((err = ovdata(base, zflag)) == 0) {
		err = 6;
		execve(codefile, 0, 0);
		printf("errno: %d\n", errno);
	}
	switch (err) {
	case 1:
		msg = "File not found";
		break;
	case 2:
	case 4:
		msg = "Read error";
		break;
	case 3:
	case 5:
		msg = "Invalid overlay file format";
		break;
	case 6:
		msg = "I-space overlay error";
		break;
	}
	printf("Overlay file: %s\n%s\n", codefile, msg);
	if (err < 4)
		return (err);
	exit(99);
}

ovdata(base, zflag)
{
	register int err;
	register int n;
	unsigned hdr[12];
	unsigned segs[16];
	int fd;
	int x;
	long off;
	char *p;

	p = 0;
	err = 1;
	if (zflag) {
		codefile = ovfiles[1];
		datafile = ovfiles[3];
	} else {
		codefile = ovfiles[0];
		datafile = ovfiles[2];
	}
	if ((fd = open(datafile, 0)) != -1) {
		err++;
		if (read(fd, hdr, 24) == 24) {
			err++;
			if (hdr[0] == 0xE705) {
				err++;
				if (read(fd, segs, hdr[5]) == hdr[5]) {
					err++;
					off = segs[2] + (long)base;
					lseek(fd, off, 1);
					if (hdr[5] > 16)
						n = segs[11] - base;
					else
						n = segs[3] - base;
					if (n == read(fd, p + base, n))
						err = 0;
				}
			}
			close(fd);
		}
	}
	return (err);
}

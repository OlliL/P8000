static char sccsid[] = "@[$]SEND.c	1.2  07/23/82 21:54:46 - 87wega3.2";

/*
 * SEND: started by the monitor of the P8000 emulator; reads the memory
 * of the emulator as records "/AAAA LL CC data CC" from the standard
 * input and writes it as an s.out file (N_MAGIC1 header, SF_SEND).
 * Answers to the monitor: "0\r" ok, "7\r" checksum error, "9\r" error.
 */

#include <stdio.h>
#include <s.out.h>

int	sum = 0;
int	count;
char	data[60];
struct s_exec hdr;
struct segt seg;
extern char hbuf[], nbuf[];

char *
substr(n, s)
int n;
char *s;
{
	int i;

l:	if (n > 2)
		n = 2;
	for (i = 0; i < n; i++)
		hbuf[i] = *s++;
	hbuf[i] = 0;
	return(hbuf);
}

htoi(s)
char *s;
{
	int n;

	n = 0;
	while (*s) {
		if (*s >= 'a' && *s <= 'z')
			*s &= ~040;
		if (*s >= 'A' && *s <= 'Z')
			*s -= 7;
		n *= 16;
		n += *s - '0';
		s++;
	}
	return(n);
}

char *
getn(n)
int n;
{
	int i;

l:	if (n > 4) {
		printf("9\r");
		exit(1);
	}
	for (i = 0; i < n; i++) {
		nbuf[i] = getch();
		nbuf[i+1] = 0;
		sum += htoi(&nbuf[i]);
	}
	return(nbuf);
}

chksum()
{
	int s, ok;
	char *p;

	ok = 1;
	s = sum & 0377;
	p = getn(2);
	if (htoi(p) != s)
		ok = -1;
	sum = 0;
	return(ok);
}

skip()
{
	char *p;

	p = getn(1);
	getn(1);
	if (*p == '/') {
		printf("9\r");
		exit(1);
	}
	getn(1);
	getn(1);
}

char
getrec()
{
	int i, c1, c2;
	char *p;

	if (getch() != '/') {
		printf("9\r");
		exit(1);
	}
	skip();
	p = getn(2);
	if ((count = htoi(p) * 2) > 60) {
		printf("9\r");
		exit(1);
	}
	c1 = chksum();
	for (i = 0; i < count; i++)
		data[i] = *getn(1);
	if (count > 0)
		c2 = chksum();
	if (getch() != '\n') {
		printf("9\r");
		exit(1);
	}
	if (count == 0)
		return(0);
	if (c1 == -1 || c2 == -1)
		return(-1);
	return(count);
}

putrec(fd, n)
int fd, n;
{
	char c;
	int i;
	char *p;

	for (i = 0; i < n; i += 2) {
		p = substr(count - i, &data[i]);
		c = htoi(p);
		write(fd, &c, 1);
	}
}

header(start, end, fd)
unsigned start, end;
int fd;
{
	hdr.s_magic = X_MAGIC1;
	hdr.s_imsize = end - start + 1;
	hdr.s_bss = 0L;
	hdr.s_segt = 16;
	hdr.s_syms = 0;
	hdr.s_flag = SF_SEND;
	hdr.s_codesz = 0;
	hdr.s_lines = 0;
	seg.sg_segno = 0;
	if ((start & 0xff00) != start) {
		printf("9\r");
		exit(1);
	}
	seg.sg_coff = (start >> 8) & 0377;
	seg.sg_doff = 0;
	seg.sg_boff = 0;
	seg.sg_code = end - start + 1;
	seg.sg_data = 0;
	seg.sg_bss = 0;
	seg.sg_atr = SG_CODE|SG_OCODE;
	seg.sg_unused = 0L;
	write(fd, &hdr, sizeof hdr);
	write(fd, &seg, sizeof seg);
}

main(argc, argv)
int argc;
char *argv[];
{
	unsigned start, end;
	int fd, c;

	if (argc < 4) {
		printf("9\r");
		exit(1);
	}
	if ((fd = creat(argv[1], 0644)) <= 0) {
		printf("9\r");
		exit(1);
	}
	start = htoi(argv[2]);
	end = htoi(argv[3]) + start;
	hdr.s_entry = argc > 4 ? htoi(argv[4]) : start;
	header(start, end, fd);
	printf("0\r");
	while ((c = getrec()) != 0) {
		if (c == -1)
			printf("7\r");
		else {
			printf("0\r");
			putrec(fd, c);
		}
	}
	printf("0\r");
	chmod(argv[1], 0755);
}

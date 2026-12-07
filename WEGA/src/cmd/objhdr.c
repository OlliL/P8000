static char sccsid[] = "@[$]objhdr.c	1.5  11/18/83 13:51:18 - 87wega3.2";

/*
 * objhdr: the header and the segment table of an s.out file in hex (objhdr.1). A binary of Zilog (ZEUS 3.21 has a later
 * build of the same objhdr.c 1.5); no source in WEGA 3.1: written from the binary, the names are guesses.
 */

#include <stdio.h>
#include <s.out.h>

static char usage[] = "Usage: %s infile\n";
static struct s_exec hdr;
static struct segt seg;
static struct {
	int	magic;
	char	*name;
} mtab[9] = {
	S_MAGIC1, "segmented",
	S_MAGIC3, "segmented separate I & D",
	S_MAGIC4, "segmented overlay",
	N_MAGIC1, "nonsegmented",
	N_MAGIC3, "nonsegmented separate I & D",
	N_MAGIC4, "nonsegmented overlay",
	X_MAGIC1, "8 - bit",
	X_MAGIC3, "8 - bit separate I & D",
	X_MAGIC4, "8 - bit overlay",
};

FILE	*fp;
char	*progname;
int	swapped;
char	*basename();

main(argc, argv)
int argc;
char *argv[];
{
	register char *p;
	register int i;
	register int x;
	int nseg;

	setup(argc, argv);
	p = (char *)&hdr;
	for (i = 0; i < sizeof hdr; i++)
		*p++ = getc(fp);
	if ((i = lookup(hdr.s_magic)) < 0) {
		swab(&hdr, &hdr, sizeof hdr);
		swapped++;
		if ((i = lookup(hdr.s_magic)) < 0) {
			fprintf(stderr, "File is not in a.out format\n");
			exit(1);
		}
	}
	printf("magic:\t%x\t%s%s\nimsize:\t", hdr.s_magic, mtab[i].name, swapped ? " byte swapped" : "");
	if (hdr.s_imsize & 0xffff0000L)
		printf("%08X\nbss:\t", hdr.s_imsize);
	else
		printf("%04x\nbss:\t", (unsigned)hdr.s_imsize);
	if (hdr.s_bss & 0xffff0000L)
		printf("%08X", hdr.s_bss);
	else
		printf("%04x", (unsigned)hdr.s_bss);
	printf("\nsegt:\t%04x\n", hdr.s_segt);
	printf("syms:\t%04x\nentry:\t", hdr.s_syms);
	if (hdr.s_entry & 0xffff0000L)
		printf("%08X\n", hdr.s_entry);
	else
		printf("%04x\n", (unsigned)hdr.s_entry);
	printf("flag:\t%04x", i = hdr.s_flag);
	if (i)
		printf(":\t%s%s%s%s%s",
			i & SF_STRIP ? "no relocation info; " : "",
			i & SF_7FSTK ? "stack in segt 0x7f; " : "",
			i & SF_OPREP ? "oprepped" : "",
			i & SF_Z8 ? "z8 file" : "",
			i & SF_Z80 ? "z80 file" : "");
	printf("\n");
	if (hdr.s_magic == X_MAGIC3)
		printf("codesz:\t%04x\n", hdr.s_codesz);
	printf("lines:\t%u\n", hdr.s_lines);
	nseg = hdr.s_segt / sizeof(struct segt);
	while (nseg--) {
		p = (char *)&seg;
		i = sizeof seg;
		x = 0;
		while (i--)
			x |= (*p++ = getc(fp));
		if (x == 0)
			continue;
		if (swapped)
			swapsegt(&seg);
		printf("\nSegment %d\n", seg.sg_segno);
		i = seg.sg_atr;
		printf("atr:\t%04x\t%s%s%s%s%s%s%s%s\n", i,
			i & SG_CODE ? "SG_CODE " : "",
			i & SG_DATA ? "SG_DATA " : "",
			i & SG_BSS ? "SG_BSS " : "",
			i & SG_STACK ? "SG_STACK " : "",
			i & SG_OCODE ? "SG_OCODE " : "",
			i & SG_ODATA ? "SG_ODATA " : "",
			i & SG_OBSS ? "SG_OBSS " : "",
			i & SG_BOUND ? "SG_BOUND" : "");
		if ((i & SG_OCODE) || seg.sg_coff)
			printf("coff:\t%04x\n", seg.sg_coff << 8);
		if ((i & SG_ODATA) || seg.sg_doff)
			printf("doff:\t%04x\n", seg.sg_doff << 8);
		if ((i & SG_OBSS) || seg.sg_boff)
			printf("boff:\t%04x\n", seg.sg_boff << 8);
		printf("code:\t%04x\ndata:\t%04x\nbss:\t%04x\n", seg.sg_code, seg.sg_data, seg.sg_bss);
	}
	fclose(fp);
}

setup(argc, argv)
int argc;
char *argv[];
{
	progname = basename(argv[0]);
	if (argc > 2) {
		fprintf(stderr, usage, progname);
		exit('a');
	}
	if (argc > 1) {
		if ((fp = fopen(argv[1], "r")) == NULL) {
			fprintf(stderr, "%s: input file not found: %s\n", progname, argv[1]);
			exit('c');
		}
	} else if ((fp = fopen("a.out", "r")) == NULL) {
		fprintf(stderr, usage, progname);
		exit('a');
	}
}

char *
basename(s)
register char *s;
{
	register char *p;

	p = s;
	while (*p)
		if (*p++ == '/' && *p)
			s = p;
	return(s);
}

lookup(m)
int m;
{
	register int i;

	for (i = 0; i < 9; i++)
		if (mtab[i].magic == m)
			break;
	return(i >= 9 ? -1 : i);
}

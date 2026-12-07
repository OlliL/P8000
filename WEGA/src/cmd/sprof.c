static char sccsid[] = "@[$]sprof.c\t2.1  11/01/82 15:13:29 - 87wega3.2";

/*
 *  Print execution profile of a segmented program (the mon.out of segmon(3)); prof.c for segmented addresses:
 *  the symbols are N_CODE|N_SEG with long values, mon.out holds a table of up to 10 segment buffers.
 */

#include <stdio.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <s.out.h>

typedef	short UNIT;		/* unit of profiling */

#define	SEGOF(v)	(((v) & 0x7f000000L) >> 24)

struct stat stbuf;
struct	nl {
	char	name[8];
	long	value;
	float	time;
	long	ncall;
};

struct hdr {
	long	lowpc;
	long	highpc;
	long	ncount;
	int	unused;
	int	nseg;
};

struct seg {
	long	slowpc;
	long	shighpc;
	long	sbufsize;
	long	segno;
} sbuf[10];

struct nl nl[1200];

struct cnt {
	unsigned long cvalue;
	long	cncall;
} cbuf[350];

FILE	*pfile, *nfile;
unsigned highpc;
unsigned lowpc;
double	ransca;
double	ranoff;
unsigned pcl;
unsigned pch;
unsigned bufs;
int	nname;
double	ftime;
double	actime;
double	totime;
double	maxtime;
long	scale;
double	lastx;
double	lasty;
struct nl *np;
struct nl *npe;
int	aflg;
int	vflg;
int	lflg;
long	symoff;

main(argc, argv)
char **argv;
{
	char *namfil;
	int timcmp(), valcmp();
	int i, overlap;
	long pfpos;
	double lastsx;
	struct cnt *cp;
	double tx, ty;
	struct s_exec xbuf;
	struct hdr h;
	int nseg;
	unsigned tv, tv2;
	struct seg *p;

	lowpc = -1;
	highpc = -1;
	argv++;
	namfil = "a.out";
	while (argc>1) {
		if (**argv == '-') {
			if (*++*argv == 'l')
				lflg++;
			if (**argv == 'a')
				aflg = 040;
		} else
			namfil = *argv;
		argc--;
		argv++;
	}
	if (lowpc >= 100)
		lowpc = 0;
	if(highpc <= lowpc || highpc > 100)
		highpc = 100;
	if((nfile=fopen(namfil,"r"))==NULL) {
		fprintf(stderr, "%s: not found\n", namfil);
		done();
	}
	fread((char *)&xbuf, 1, sizeof(xbuf), nfile);
	if (xbuf.s_magic!=S_MAGIC1 && xbuf.s_magic!=S_MAGIC3) {
		fprintf(stderr, "%s: bad format\n", namfil);
		done();
	}
	symoff = (long)xbuf.s_segt + xbuf.s_imsize;
	if ((xbuf.s_flag&SF_STRIP) == 0)
		symoff += xbuf.s_imsize;
	fseek(nfile, symoff+sizeof(xbuf), 0);
	npe = nl;
	for (nname = 0; xbuf.s_syms > 0; xbuf.s_syms -= sizeof(struct s_nlist)) {
		struct s_nlist nbuf;
		fread((char *)&nbuf, sizeof(nbuf), 1, nfile);
		if (nbuf.sn_type!=N_CODE+N_SEG && nbuf.sn_type!=N_CODE+N_EXT+N_SEG)
			continue;
		if (aflg==0 && nbuf.sn_type!=N_CODE+N_EXT+N_SEG)
			continue;
		npe->value = nbuf.sn_value;
		for (i=0; i<8; i++)
			npe->name[i] = nbuf.sn_name[i];
		npe++;
		nname++;
	}
	if (nname == 0) {
		fprintf(stderr, "%s: no symbols\n", namfil);
		done();
	}
	npe->value = -1;
	npe++;
	if((pfile = fopen("mon.out","r")) == NULL) {
		fprintf(stderr, "No mon.out\n");
		done();
	}
	fstat(fileno(pfile), &stbuf);
	fread((char *)&h, sizeof(struct hdr), 1, pfile);
	nseg = h.nseg;
	fread((char *)cbuf, sizeof(struct cnt), (int)h.ncount, pfile);
	fread((char *)sbuf, sizeof(struct seg), 10, pfile);
	for (cp = cbuf; cp < &cbuf[h.ncount]; cp++)
		for (np = nl; np < npe; np++)
			if (cp->cvalue - np->value <= 16)
				if (cp->cvalue > np->value) {
					np->ncall = cp->cncall;
					break;
				}
	qsort(nl, nname, sizeof(struct nl), valcmp);
	for (p = sbuf; nseg-- > 0; p++) {
		bufs = p->shighpc - p->slowpc;
		pfpos = ftell(pfile);
		lowpc = p->slowpc;
		highpc = p->shighpc;
		scale = p->shighpc - p->slowpc;
		scale /= bufs/sizeof(UNIT);
		for(i=0; i < bufs/sizeof(UNIT); i++) {
			register j;
			unsigned UNIT ccnt;
			fread((char *)&ccnt, sizeof(ccnt), 1, pfile);
			if(feof(pfile))
				break;
			if (ccnt == 0)
				continue;
			pcl = lowpc + scale*i;
			pch = lowpc + scale*(i+1);
			ftime = ccnt;
			totime += ftime;
			if(ftime > maxtime)
				maxtime = ftime;
			for (j=0; j<nname; j++) {
				if (SEGOF(nl[j].value) != p->segno)
					continue;
				tv = nl[j].value;
				if (pch < tv)
					break;
				if (SEGOF(nl[j+1].value) == p->segno) {
					tv2 = nl[j+1].value;
					if (pcl >= tv2)
						continue;
				} else
					tv2 = p->shighpc;
				overlap=(min(pch,tv2)-max(pcl,tv));
				nl[j].time += overlap*ftime/scale;
				break;
			}
		}
	}
	if (totime==0.0) {
		fprintf(stderr, "No time accumulated\n");
		done();
	}
	actime = 0;
	printf("    name %%time  cumsecs  #call  ms/call\n");
	if (!lflg)
		qsort(nl, nname, sizeof(struct nl), timcmp);
	for (np = nl; np<npe-1; np++) {
		ftime = np->time/totime;
		actime += np->time;
		printf("%8.8s%6.1f%9.2f", np->name, 100*ftime, actime/60);
		if(np->ncall!=0) {
			printf("%6ld", np->ncall);
			printf(" %7.2f\n", np->time/(np->ncall*.06));
		} else
			printf("\n");
	}
	done();
}

min(a, b)
unsigned a, b;
{
	if (a<b)
		return(a);
	return(b);
}

max(a, b)
unsigned a, b;
{
	if (a>b)
		return(a);
	return(b);
}

valcmp(p1, p2)
struct nl *p1, *p2;
{
	if (p1->value < p2->value)
		return(-1);
	if (p1->value > p2->value)
		return(1);
	return(0);
}

timcmp(p1, p2)
struct nl *p1, *p2;
{
	float d;

	d = p2->time - p1->time;
	if (d > 0.0)
		return(1);
	if (d < 0.0)
		return(-1);
	return(0);
}

done()
{

	exit(0);
}

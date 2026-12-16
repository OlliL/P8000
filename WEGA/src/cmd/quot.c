static char sccsid[] = "@[$]quot.c\t2.4 11/18/83 16:28:27 - 87wega3.2";
/*
 * Disk usage by user
 */

#include <stdio.h>
#include <ctype.h>
#include <pwd.h>
#include <sys/param.h>
#include <sys/ino.h>
#include <sys/inode.h>
#include <sys/filsys.h>
#include <mnttab.h>
#include <nlist.h>

#define	ITABSZ	256
#define	ISIZ	(BSIZE/sizeof(struct dinode))
#define	NUID	1000
struct	mnttab	*M, *Mp;
struct	filsys	sblock;
struct	dinode	itab[ITABSZ];
struct du
{
	long	blocks;
	long	nfiles;
	int	uid;
	char	*name;
} du[NUID];
#define	TSIZE	500
long	overflow;
int	sizes[TSIZE];
long	overflow;

int	nflg;
int	fflg;
int	cflg;

int	nmount;
int	fi;
unsigned	ino;
unsigned	nfiles;
int	checked;	/* not used (a word of the bss of the original; the name a guess, as in the quot of Ultrix) */

struct	passwd	*getpwent();
char	*malloc();
char	*copy();
char	*calloc();
int	optind;
char	*optarg;

main(argc, argv)
char **argv;
{
	register fd, i;
	register int n;
	register struct passwd *lp;
	register char **p;
	int	j;
	int	c;
	char	dev[32];

	while ((c = getopt(argc, argv, "nfc")) != EOF)
		switch (c) {
		case 'n':
			nflg++;
			break;
		case 'f':
			fflg++;
			break;
		case 'c':
			cflg++;
			break;
		case '?':
			fprintf(stderr, "Usage: quot [-ncf] ... filesystem ...\n");
			exit(1);
		}
	if (optind >= argc) {
		fprintf(stderr, "Usage: quot [-ncf] ... filesystem ...\n");
		exit(1);
	} else {
		nmount = getnmount(&M);
		for(n=0; n<NUID; n++)
			du[n].uid = -1;
		setpwent();
		while((lp=getpwent()) != 0) {
			if ((n = uidindex(lp->pw_uid)) >= NUID) {
				fprintf(stderr, "user table overflow: more than");
				fprintf(stderr, " %d users to be accounted for.\n", NUID);
				continue;
			}
			du[n].name = copy(lp->pw_name);
		}
		if((fd = open("/etc/mnttab", 0)) < 0) {
			fprintf(stderr,"df: cannot open /etc/mnttab\n");
			exit(1);
		}
		i = read(fd, M, nmount * sizeof(struct mnttab));
		close(fd);

		for(Mp = M; Mp < &M[nmount]; Mp++) {
			if(!Mp->mt_dev[0])
				continue;
			for(n=0; n<NUID; n++) {
				du[n].blocks = 0;
				du[n].nfiles = 0;
			}
			sprintf(dev, "/dev/%.8s", Mp->mt_dev);
			for(j = optind; j < argc; j++)
				if(strcmp(argv[j], dev) == 0
				|| strcmp(argv[j], Mp->mt_dev) == 0
				|| strcmp(argv[j], Mp->mt_filsys) == 0) {
					check(dev);
					argv[j][0] = '\0';
					report();
				}
		}
		for(i = optind; i < argc; i++) {
			for(n=0; n<NUID; n++) {
				du[n].blocks = 0;
				du[n].nfiles = 0;
			}
			if(argv[i][0]) {
				check(argv[i]);
				report();
			}
		}
	}
	return(0);
}

check(file)
char *file;
{
	register unsigned i, j;
	register c;

	fi = open(file, 0);
	if (fi < 0) {
		fprintf(stderr, "cannot open %s\n", file);
		return;
	}
	printf("%s:\n", file);
	sync();
	bread(1, (char *)&sblock, sizeof sblock);
	nfiles = (sblock.s_isize-2)*(BSIZE/sizeof(struct dinode));
	ino = 0;
	if (nflg) {
		if (isdigit(c = getchar()))
			ungetc(c, stdin);
		else while (c!='\n' && c != EOF)
			c = getchar();
	}
	for(i=2; ino<nfiles; i += ITABSZ/ISIZ) {
		bread(i, (char *)itab, sizeof itab);
		for (j=0; j<ITABSZ && ino<nfiles; j++) {
			ino++;
			acct(&itab[j]);
		}
	}
	close(fi);
}

acct(ip)
register struct dinode *ip;
{
	register n, u;
	register char *np;
	static fino;

	if ((ip->di_mode&IFMT) == 0)
		return;
	if (cflg) {
		if ((ip->di_mode&IFMT)!=IFDIR && (ip->di_mode&IFMT)!=IFREG)
			return;
		n = (ip->di_size+BSIZE-1)/BSIZE;
		if (n >= TSIZE) {
			overflow += n;
			n = TSIZE-1;
		}
		sizes[n]++;
		return;
	}
	if ((u = uidindex(ip->di_uid)) >= NUID)
		return;
	du[u].blocks += (ip->di_size+BSIZE-1)/BSIZE;
	du[u].nfiles++;
	if (nflg) {
	tryagain:
		if (fino==0)
			if (scanf("%d", &fino)<=0)
				return;
		if (fino > ino)
			return;
		if (fino<ino) {
			while ((n=getchar())!='\n' && n!=EOF)
				;
			fino = 0;
			goto tryagain;
		}
		if (np = du[u].name)
			printf("%.7s	", np);
		else
			printf("%d	", ip->di_uid);
		while ((n = getchar())==' ' || n=='\t')
			;
		putchar(n);
		while (n!=EOF && n!='\n') {
			n = getchar();
			putchar(n);
		}
		fino = 0;
	}
}

bread(bno, buf, cnt)
unsigned bno;
char *buf;
{

	lseek(fi, (long)bno*BSIZE, 0);
	if (read(fi, buf, cnt) != cnt) {
		fprintf(stderr, "read error %u\n", bno);
		exit(1);
	}
}

qcmp(p1, p2)
register struct du *p1, *p2;
{
	if (p1->blocks > p2->blocks)
		return(-1);
	if (p1->blocks < p2->blocks)
		return(1);
	return(strcmp(p1->name, p2->name));
}

report()
{
	register i;

	if (nflg)
		return;
	if (cflg) {
		long t = 0;
		for (i=0; i<TSIZE-1; i++)
			if (sizes[i]) {
				t += i*sizes[i];
				printf("%d	%d	%D\n", i, sizes[i], t);
			}
		printf("%d	%d	%D\n", TSIZE-1, sizes[TSIZE-1], overflow+t);
		return;
	}
	qsort(du, NUID, sizeof(du[0]), qcmp);
	for (i=0; i<NUID; i++) {
		if (du[i].blocks==0)
			return;
		printf("%5D\t", du[i].blocks);
		if (fflg)
			printf("%5D\t", du[i].nfiles);
		if (du[i].name)
			printf("%s\n", du[i].name);
		else
			printf("#%d\n", du[i].uid);
	}
}

char *
copy(s)
char *s;
{
	register char *p;
	register n;

	for(n=0; s[n]; n++)
		;
	p = malloc((unsigned)n+1);
	for(n=0; p[n] = s[n]; n++)
		;
	return(p);
}

uidindex(uid)
{
	register i;

	for (i = 0; i < NUID; i++)
		if (du[i].uid == uid)
			break;
		else if (du[i].uid == -1)
			break;
	if (i < NUID && du[i].uid == -1)
		du[i].uid = uid;
	return(i);
}

struct	nlist nl[] = {
	{ "_Nmount" },
	{ "" }
};

getnmount(mp)
struct mnttab **mp;
{
	int	kfd;
	int	n;

	nlist("/wega", nl);
	if(nl[0].nl_value == 0) {
		fprintf(stderr, "%s: No namelist\n", "/wega");
		exit(2);
	}
	if((kfd = open("/dev/kmem", 0)) == -1) {
		fprintf(stderr, "%s: Cannot open\n", "/dev/kmem");
		exit(2);
	}
	if(lseek(kfd, nl[0].nl_value, 0) == -1) {
		fprintf(stderr, "%s: Cannot reposition\n", "/dev/kmem");
		exit(2);
	}
	if(read(kfd, &n, 2) != 2) {
		fprintf(stderr, "%s: Cannot read\n", "/dev/kmem");
		exit(2);
	}
	*mp = (struct mnttab *)calloc(n, sizeof(struct mnttab));
	if(mp == 0) {	/* sic: the pointer, not the result of calloc */
		fprintf(stderr, "cannot allocate space for tables\n");
		exit(2);
	}
	close(kfd);
	return(n);
}

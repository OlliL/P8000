/*
 * ranlib - create table of contents (__.SYMDEF) for an archive.
 * Reconstruction of WEGA ranlib 1.1 (07/24/82), derived from the
 * 4.1BSD ranlib adapted to the s.out object format.
 */
static char sccsid[] = "@[$]ranlib.c\t1.1  07/24/82 02:49:23 - 87wega3.2";

#include <stdio.h>
#include <ar.h>
#include <s.out.h>

#define	TABSZ	700
FILE	*fo;
int	longnm, new;
FILE	*fi, *fo;
struct	tab {
	long	cloc;
	char	cname[8];
} tab[TABSZ];
int	swap_flg;
struct	ar_hdr	archdr;
long	off, offdelta;
char	*av0;
char	firstname[18];
long	oldoff;
struct	s_exec	exp;
int	tnum;
char	tempnm[] = "__.SYMDEF";

char	*trim();

#ifdef SHIPPED
/* readsym of the old libc (src/lib/oldlibc/readsym/0_1.c): the pieces of a long name are read over the symbol, not behind it as
 * the readsym of the shipped libc.a does; the original ranlib has this one */
readsym(sym, stream)
struct s_nlist *sym;
FILE *stream;
{
	register int foo2;
	char foo1;

	if(fread(sym,14,1,stream)!=1)
		return(0xffff);

	if(!((*sym->sn_name)&128))
		return(0);

	foo2 = ((foo1 = ((*sym->sn_name)&127)-8)+13)/14;

	if(fread(sym,14,foo2,stream) != foo2)
		foo2 = 0xffff;

	return(foo2);
}
#endif
long	offdelta;

char *
trim(p1)
register char *p1;
{
	register char *p2;

	p2 = p1;
	while(*p2) {
		if(*p2++ == '/')
			if(*p2)
				p1 = p2;
	}
	return(p1);
}

main(argc, argv)
char **argv;
{
	char cmdbuf[256];
	long o;
	struct s_nlist sym;
	char more[128];
	register n;

	av0 = trim(argv[0]);

	--argc;
	while(argc--) {
		fi = fopen(*++argv,"r");
		if (fi == NULL) {
			fprintf(stderr, "%s: cannot open %s\n", av0, *argv);
			continue;
		}
		off = 2L;
		fread((char *)&exp, 1, 2, fi);
		if(exp.s_magic != ARMAG) {
			fprintf(stderr, "not archive: %s\n", *argv);
			continue;
		}
		fseek(fi, 0L, 0);
		new = tnum = 0;
		if(nextel(fi) == 0) {
			fclose(fi);
			continue;
		}
		do {
			fread((char *)&exp, 1, sizeof(struct s_exec), fi);
			if(!goodmagic(exp.s_magic))
				continue;
			if(swap_flg)
				swab((char *)&exp, (char *)&exp, sizeof(struct s_exec));
			o = (long) exp.s_imsize;
			if((exp.s_flag & 01) == 0)
				o *= 2;
			o += exp.s_segt;
			fseek(fi, o, 1);
			n = exp.s_syms / sizeof(struct s_nlist);
			if (n == 0) {
				fprintf(stderr, "%s: %s-- no name list\n", av0, archdr.ar_name);
				continue;
			}
			while (--n >= 0) {
				longnm = readsym((char *)&sym, fi);
				n -= longnm;
				if((sym.sn_type & N_EXT) != 0)
					if((sym.sn_type & N_TYPE) != 0)
						stash(&sym);
			}
		} while(nextel(fi));
		new = fnew();
		fclose(fi);
		fo = fopen(tempnm, "w");
		if(fo == NULL) {
			fprintf(stderr, "can't create temporary\n");
			exit(1);
		}
		fwrite((char *)tab, tnum, sizeof(struct tab), fo);
		fclose(fo);
		if(new)
			sprintf(cmdbuf, "ar rlb %s %s %s\n", firstname, *argv, tempnm);
		else
			sprintf(cmdbuf, "ar rl %s %s\n", *argv, tempnm);
		if(system(cmdbuf))
			fprintf(stderr, "can't execute %s\n", cmdbuf);
		else
			fixdate(*argv);
		unlink(tempnm);
	}
	exit(0);
}

nextel(af)
FILE *af;
{
	register r;

	oldoff = off;
	fseek(af, off, 0);
	r = fread((char *)&archdr, 1, sizeof(struct ar_hdr), af);
	if (r <= 0)
		return(0);
	if ((archdr.ar_size & 1) != 0)
		archdr.ar_size++;
	off = ftell(af) + archdr.ar_size;
	return(1);
}

stash(s)
struct s_nlist *s;
{
	int i, n;
	if(tnum >= TABSZ) {
		fprintf(stderr, "symbol table overflow\n");
		exit(1);
	}
	if(longnm == 0)
		n = SHORTNAME;
	else
		n = s->sn_name[0] & 0x7F;
	for(i = 0; i < n; i++)
		tab[tnum].cname[i] = s->sn_name[i];
	tab[tnum].cloc = oldoff;
	tnum++;
	if(longnm) {
		tnum += ((n = n - SHORTNAME) + 11) / 12;
	}
}

fnew()
{
	int i, n;
	offdelta = tnum * sizeof(struct tab) + sizeof(archdr);
	off = 2L;
	nextel(fi);
	if(strncmp(archdr.ar_name, tempnm, sizeof(archdr.ar_name)) == 0) {
		new = 0;
		offdelta -= archdr.ar_size + sizeof(archdr);
	} else {
		new = 1;
		strncpy(firstname, archdr.ar_name, sizeof(archdr.ar_name));
	}
	for(i=0; i<tnum; i++) {
		tab[i].cloc += offdelta;
		if(swap_flg)
			longswap(&tab[i]);
		if((tab[i].cname[0] & 0x80) != 0) {
			n = tab[i].cname[0] & 0x7F;
			i += ((n = n - SHORTNAME) + 11) / 12;
		}
	}
	return(new);
}

/* patch time */
fixdate(s)
char *s;
{
	long date;
	int fd;
	long time();
	fd = open(s, 1);
	if(fd < 0) {
		fprintf(stderr, "can't reopen %s\n", s);
		return;
	}
	date = time(NULL) + 5;
	lseek(fd, (long)((char *)&archdr.ar_date - (char *)&archdr) + 2, 0);
	write(fd, (char *)&date, 4);
	close(fd);
}

static char sccsid[] = "@[$]/z/joseph/u/nplz.c\t1.2 12/10/81 18:15:23 - 87wega3.2c.";

/*
 * plz: the driver of the PLZ/SYS compiler (/usr/bin/plz): cpp, plzsys, plzcg, uimage, as and ld.
 * Written from the binary /usr/bin/plz (no source known; the names are guesses), increment 170.
 */

#include <stdio.h>

char	sfxs[] = "pPsSzZtoa";	/* the suffixes of the files plz takes */
int	vflag = 0;
int	unused1 = 0;
int	lflag = 0;
int	unused2 = 0;
int	unused3 = 0;
int	unused4 = 0;
int	unused5 = 0;
int	Eflag = 0;
int	Pflag = 0;
int	intr = 0;
int	cpponly = 0;
int	zflag = 0;
int	tflag = 0;
int	cflag = 0;
int	unused6 = 0;
char	*nilstr = "nil";
char	*target = "u8000ns";
int	ndefs = 0;
int	np = 0;
int	ns = 0;
int	nz = 0;
int	nt = 0;
int	nobj = 0;
int	nfiles = 0;

char	*cppargs[10];
char	*ofile;
char	*ldargs[10];
char	*uiargs[10];
char	*sfiles[50];
char	*asargs[10];
char	*cgargs[10];
char	**vec[51];
char	*objs[50];
char	*tfiles[50];
char	*progname;
char	*unused7[50];
char	*sysargs[10];
char	*pfiles[50];
char	*zfiles[50];

char	**cppp = cppargs;
char	**sysp = sysargs;
char	**asp = asargs;
char	**cgp = cgargs;
char	**uip = uiargs;
char	**ldp = ldargs;
char	**unp = unused7;
char	**pp = pfiles;
char	**sp = sfiles;
char	**zp = zfiles;
char	**tp = tfiles;
char	**objp = objs;

char	*libname(), *newsuf(), *zname(), *addsuf(), *salloc();

main(argc, argv)
register char **argv;
{
	register int i;
	char c;
	char k;
	char *lib;
	int fd;
	int flag;
	char *lname;

	i = 0;
	if ((progname = rindex(*argv, '/')) != 0)
		progname++;
	else
		progname = *argv;
	setsig();
	initargs();
	while (++i < argc) {
		if (*argv[i] == '-') {
			switch (argv[i][1]) {
			case 'L':
				if (lflag == 0) {
					lflag = 1;
					*cgp++ = "-l";
					*asp++ = "-l";
				}
				break;
			case 'V':
			case 'v':
				if (vflag == 0) {
					vflag = 1;
					*cgp++ = "-v";
					*sysp++ = "-v";
					*asp++ = "-v";
					*uip++ = "-v";
				}
				break;
			case 'o':
				if (++i < argc) {
					ofile = argv[i];
					*ldp++ = argv[i - 1];
					*ldp++ = argv[i];
					if ((fd = open(ofile, 1)) != -1) {
						close(fd);
						if ((c = suffix(ofile, &flag)) == 'p' || c == 'P' || c == 's' || c == 'o' ||
						    c == 'S' || c == 'Z' || c == 't' || c == 'z')
							error("-o option: would overwrite %s", ofile);
					}
				} else
					error("-o option: no output file specified");
				break;
			case 'C':
			case 'D':
			case 'I':
			case 'U':
				*cppp++ = argv[i];
				if (++ndefs >= 100)
					error("too many DIUC options");
				break;
			case 'E':
				Eflag = 1;
				ndefs++;
				cpponly = 1;
				break;
			case 'P':
				Pflag = 1;
				*cppp++ = "-P";
				ndefs++;
				cpponly = 1;
				break;
			case 'z':
				zflag = 1;
				break;
			case 'c':
				cflag = 1;
				break;
			case 't':
				tflag = 1;
				break;
			case 'e':
				if (++i < argc) {
					*ldp++ = argv[i - 1];
					*ldp++ = argv[i];
				}
				break;
			case 'l':
				lib = argv[i] + 2;
				lname = libname(lib);
				addobj(lname);
				break;
			default:
				*ldp++ = argv[i];
				break;
			}
		} else {
			switch (k = suffix(argv[i], &flag) & 0377) {
			case 'p':
			case 'P':
				np++;
				*pp = argv[i];
				addobj(*pp);
				pp++;
				break;
			case 's':
			case 'S':
				ns++;
				*sp = argv[i];
				addobj(*sp);
				sp++;
				break;
			case 'z':
			case 'Z':
				*zp = argv[i];
				addobj(*zp);
				zp++;
				break;
			case 't':
				*tp = argv[i];
				addobj(*tp);
				tp++;
				break;
			case 'a':
			case 'o':
				addobj(argv[i]);
				break;
			case 'x':
				error("plz/sys filename length not <= 12 chars: %s", argv[i]);
				break;
			default:
				error("illegal or missing suffix: %s", argv[i]);
				break;
			}
		}
	}
	chkintr();
	smark();
	nfiles = np + ns + nz + nt;
	dopfiles();
	dosfiles();
	dozfiles();
	dotfiles();
	doload();
	if (vflag)
		fprintf(stdout, "%s: done\n", progname);
	exit(0);
}

onintr()
{
	intr = 1;
	signal(2, 1);
	signal(15, 1);
}

setsig()
{
	if (signal(2, 1) != 1)
		signal(2, onintr);
	if (signal(15, 1) != 1)
		signal(15, onintr);
}

nothing()
{
}

chkintr()
{
	if (intr == 1)
		done(1);
}

initargs()
{
	*cppp++ = "/lib/cpp";
	if (ndefs == 0)
		*cppp++ = "-P";
	*sysp++ = "/usr/bin/plzsys";
	*asp++ = "/bin/as";
	*cgp++ = "/usr/bin/plzcg";
	*uip++ = "/usr/bin/uimage";
	*ldp++ = "/bin/ld";
	*ldp++ = "-e";
	*ldp++ = "start";
	*ldp++ = "/lib/crt0.o";
	*ldp++ = "-x";
}

error(s, a, b, c)
char *s;
{
	fprintf(stderr, "%s: ", progname);
	fprintf(stderr, s, a, b, c);
	putc('\n', stderr);
	intr = 1;
}

done(n)
{
	fprintf(stderr, "%s abort\n", progname);
	exit(n);
}

suffix(name, upper)
register char *name;
register int *upper;
{
	register char *s;
	register int n;
	register char *p, *q;
	char c;
	int up;
	int x;

	*upper = 0;
	n = 0;
	p = name;
	q = sfxs;
	while (c = *p++)
		if (c == '/')
			n = 0;
		else
			n++;
	if (n > 14)
		return(0);
	while (*--p != '.' && p > name)
		;
	if (*p != '.') {
		*upper = 1;
		up = isup(*p);
		return(up ? 'P' : 'p');
	}
	p++;
	while (*q) {
		if (*q++ == *p) {
			if ((*p == 'p' || *p == 'P') && n > 12)
				return('x');
			return(*p & 0377);
		}
	}
	return(0);
}

isup(c)
char c;
{
	return(c >= 'A' && c <= 'Z' ? 1 : 0);
}

dopfiles()
{
	register char *f, *i, *c, *z, *t, *o;
	int n;
	int err;
	char k;
	int upper;

	for (n = 0; pfiles[n] != 0; n++) {
		chkintr();
		k = suffix(pfiles[n], &upper);
		if (nfiles > 1)
			printf("%s:\n", pfiles[n]);
		sreset();
		if (upper)
			f = addsuf(pfiles[n], k);
		else
			f = pfiles[n];
		i = newsuf(f, 'i');
		c = addsuf(i, k);
		err = cpp(f, c);
		if (err)
			done(err);
		if (cpponly)
			continue;
		chkintr();
		z = zname(c, k == 'p' ? 'z' : 'Z');
		err = plzsys(c, z);
		rm(c);
		if (err)
			done(err);
		chkintr();
		if (zflag)
			continue;
		t = newsuf(z, 't');
		err = plzcg(z, t);
		rm(z);
		if (err)
			done(err);
		chkintr();
		if (tflag)
			continue;
		o = newsuf(t, 'o');
		err = uimage(t, o);
		rm(t);
		if (err)
			done(err);
	}
}

dosfiles()
{
	register char *s, *o;
	int n;

	for (n = 0; sfiles[n] != 0; n++) {
		if (nfiles > 1)
			printf("%s:\n", sfiles[n]);
		sreset();
		s = sfiles[n];
		o = newsuf(s, 'o');
		as(s, o);
		chkintr();
	}
}

dozfiles()
{
	register char *z, *t, *o;
	int n;
	int err;

	if (zflag)
		return;
	for (n = 0; zfiles[n] != 0; n++) {
		if (nfiles > 1)
			printf("%s:\n", zfiles[n]);
		sreset();
		z = zfiles[n];
		t = newsuf(z, 't');
		err = plzcg(z, t);
		if (err)
			done(err);
		chkintr();
		if (tflag)
			continue;
		o = newsuf(t, 'o');
		err = uimage(t, o);
		rm(t);
		if (err)
			done(err);
		chkintr();
	}
}

dotfiles()
{
	register char *t, *o;
	int n;

	if (zflag || tflag)
		return;
	for (n = 0; tfiles[n] != 0; n++) {
		if (nfiles > 1)
			printf("%s:\n", tfiles[n]);
		sreset();
		t = tfiles[n];
		o = newsuf(t, 'o');
		uimage(t, o);
		chkintr();
	}
}

doload()
{
	int n;
	int err;
	char ***v;

	if (zflag || tflag || cflag || cpponly || unused6)
		return;
	nothing();
	addobj("/usr/lib/libp.a");
	addobj("/lib/libc.a");
	if (vflag) {
		for (n = 0; ldargs[n] != 0; n++)
			fprintf(stdout, "%s ", ldargs[n]);
		for (n = 0; objs[n] != 0; n++)
			fprintf(stdout, "%s ", objs[n]);
		putc('\n', stdout);
	}
	v = vec;
	*v = ldargs;
	for (n = 0; objs[n] != 0 && n < 50; n++)
		*(v + n + 1) = (char **)objs[n];
	if (n >= 50) {
		fprintf("%s: too many object files\n");
		done(1);
	}
	*(v + n + 1) = 0;
	err = run(v);
	if (err)
		done(err);
	if (nobj == 1)
		rm(objs[0]);
}

cpp(in, out)
register char *in, *out;
{
	int n;
	char ***v;

	if (vflag) {
		for (n = 0; cppargs[n] != 0; n++)
			fprintf(stdout, "%s ", cppargs[n]);
		fprintf(stdout, "%s ", in);
		fprintf(stdout, "%s\n", out);
	}
	v = vec;
	*v = cppargs;
	v[1] = (char **)in;
	v[2] = (char **)out;
	v[3] = 0;
	return(run(v));
}

plzsys(in, out)
register char *in, *out;
{
	int n;
	char ***v;

	if (vflag) {
		for (n = 0; sysargs[n] != 0; n++)
			fprintf(stdout, "%s ", sysargs[n]);
		fprintf(stdout, "%s ", in);
		fprintf(stdout, "-o %s\n", out);
	}
	v = vec;
	*v = sysargs;
	v[1] = (char **)in;
	v[2] = (char **)"-o";
	v[3] = (char **)out;
	v[4] = 0;
	return(run(v));
}

plzcg(in, out)
register char *in, *out;
{
	int n;
	char ***v;

	if (vflag) {
		for (n = 0; cgargs[n] != 0; n++)
			fprintf(stdout, "%s ", cgargs[n]);
		fprintf(stdout, "%s ", in);
		fprintf(stdout, "-o %s\n", out);
	}
	v = vec;
	*v = cgargs;
	v[1] = (char **)in;
	v[2] = (char **)"-o";
	v[3] = (char **)out;
	v[4] = 0;
	return(run(v));
}

uimage(in, out)
register char *in, *out;
{
	int n;
	char ***v;

	if (vflag) {
		for (n = 0; uiargs[n] != 0; n++)
			fprintf(stdout, "%s ", uiargs[n]);
		fprintf(stdout, "%s ", in);
		fprintf(stdout, "-o %s\n", out);
	}
	v = vec;
	*v = uiargs;
	v[1] = (char **)in;
	v[2] = (char **)"-o";
	v[3] = (char **)out;
	v[4] = 0;
	return(run(v));
}

as(in, out)
register char *in, *out;
{
	int n;
	char ***v;

	if (vflag) {
		for (n = 0; asargs[n] != 0; n++)
			fprintf(stdout, "%s ", asargs[n]);
		fprintf(stdout, "%s ", in);
		fprintf(stdout, "-o %s\n", out);
	}
	v = vec;
	*v = asargs;
	v[1] = (char **)in;
	v[2] = (char **)"-o";
	v[3] = (char **)out;
	v[4] = 0;
	return(run(v));
}

addobj(name)
char *name;
{
	register int i;
	register char *o;
	char k;
	int upper;
	char *f;

	k = suffix(name, &upper);
	if (upper)
		f = addsuf(name, k);
	else
		f = name;
	if (k != 'a' && k != 'o')
		o = newsuf(f, 'o');
	else
		o = salloc(f);
	for (i = 0; objs[i] != 0; i++)
		if (strcmp(o, objs[i]) == 0) {
			sfree(o);
			return(0);
		}
	*objp++ = o;
	nobj++;
	return(1);
}

run(v)
char ***v;
{
	register int i;
	register char **p;
	int pid;
	int status;
	char *argv[50];
	char *path;

	p = (char **)&v[1];
	path = **v;
	argv[0] = rindex(**v, '/') + 1;
	for (i = 1; (*v)[i] != 0; i++)
		argv[i] = (*v)[i];
	while (*p != 0)
		argv[i++] = *p++;
	argv[i] = 0;
	if ((pid = fork()) == 0) {
		execv(path, argv);
		fprintf(stderr, "%s: can't find %s\n", progname, argv[0]);
		done(1);
	} else if (pid == -1) {
		perror(progname);
		done(1);
	}
	while (wait(&status) != pid)
		;
	if ((pid = status & 0377) != 0 && pid != 2) {
		fprintf(stderr, "%s: fatal error in %s\n", progname, argv[0]);
		done(1);
	}
	return((status >> 8) & 0377);
}

char *
libname(name)
register char *name;
{
	static char libbuf[128];
	static char *libp = libbuf;
	register char *q, *r;

	r = libp;
	q = "/lib/lib";
	while (*q)
		*libp++ = *q++;
	q = name;
	while (*q)
		*libp++ = *q++;
	*libp++ = '.';
	*libp++ = 'a';
	if (libp >= &libbuf[128])
		error("too many libraries\n");
	*libp++ = 0;
	return(r);
}

char	*hcur = 0;
char	*hend = 0;
char	*hmark = 0;
int	hfirst = 1;

char *
newsuf(name, c)
char *name;
char c;
{
	register char *p, *r;

	r = p = salloc(name);
	while (*p++)
		;
	p--;
	p--;
	*p = c;
	return(r);
}

char *
zname(name, c)
char *name;
char c;
{
	register char *p, *r;

	r = p = salloc(name);
	while (*p++)
		;
	while (*--p != '.')
		;
	while (*--p != '.')
		;
	p++;
	*p = c;
	*++p = 0;
	*++p = 0;
	return(r);
}

mv(from, to)
char *from, *to;
{
	if (vflag)
		printf("mv %s %s\n", from, to);
	if (link(from, to) == -1)
		fprintf("%s: can't link %s to %s\n", progname, to, from);
	if (unlink(from) == -1)
		fprintf("%s: can't unlink %s\n", progname, from);
}

rm(name)
char *name;
{
	if (vflag)
		printf("rm %s\n", name);
	if (unlink(name) == -1)
		fprintf("%s: can't unlink %s\n", progname, name);
}

char *
addsuf(name, c)
char *name;
char c;
{
	register char *p, *r;

	r = p = salloc(name);
	while (*p++)
		;
	p--;
	*p = '.';
	*++p = c;
	*++p = 0;
	return(r);
}

char *
salloc(s)
register char *s;
{
	char *x, *r;

	if (hfirst) {
		hcur = sbrk(256);
		if (hcur == (char *)-1) {
			perror(progname);
			done();
		}
		hmark = (char *)-1;
		hend = hcur + 256;
		hfirst = 0;
	}
	r = hcur;
	if (hend - 14 <= hcur) {
		x = sbrk(256);
		if (x == (char *)-1) {
			perror(progname);
			done();
		}
		hend += 256;
	}
	while (*hcur++ = *s++)
		;
	*hcur++ = 0;
	*hcur++ = 0;
	return(r);
}

sfree(p)
register char *p;
{
	if (hmark == (char *)-1)
		return(0);
	if (p >= hmark && p < hend)
		hcur = p;
}

sreset()
{
	if (hmark == (char *)-1)
		return(0);
	hcur = hmark;
}

smark()
{
	hmark = hcur;
}

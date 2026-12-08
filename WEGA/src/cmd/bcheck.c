/*
 * bcheck - the C-ISAM B-tree checker (version 1.00, C-ISAM of Informix): checks the dictionary, the data records, the
 * indexes and the free lists of C-ISAM files and repairs them on request.
 * No source known: written from the binary (/usr/bin/bcheck of WEGA 3.1, no SCCS lines, crt0 3.1 03/06/83); the names
 * are guessed (the binary is stripped). The internals of C-ISAM: ../lib/libcisam/isint.h.
 */

#include <stdio.h>
#include <isam.h>
#include "../lib/libcisam/isint.h"

int	level = 0;
char	iflag = 0;
char	lflag = 0;
char	nflag = 0;
char	yflag = 0;
char	*idxmap = 0;
char	*datmap = 0;
char	*idxtmp = 0;
char	*dattmp = 0;
char	*keystat = 0;
int	idxsize = 0;
int	datsize = 0;
long	nidx = 0;
long	ndat = 0;
long	badidx = 0;
long	dupidx = 0;
long	missidx = 0;
long	baddat = 0;
long	dupdat = 0;
long	missdat = 0;
char	badtree = 0;
char	order = 0;
char	ifree = 0;
char	dfree = 0;

extern long	isserial;
extern int	sys_nerr;
extern char	*sys_errlist[];
long	lseek(), countbits(), ldlong();
double	ldfloat(), lddbl();
char	*malloc();

main(argc, argv)
int argc;
char **argv;
{
	register int i;
	register char *cp;
	long n;

	printf("\nBCHECK  C-ISAM B-tree Checker version 1.00\n");
	printf("xxxxxxxxx (C) 1982, xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx\n");
	printf("xxxxxxxxxxxxxxxxxxxxxx %ld\n", isserial);
	printf("\n");
	if (argc <= 1) {
		printf("usage: bcheck -ilny cisamfiles ...\n");
		printf("      -i   check index file only\n");
		printf("      -l   list entries in b-trees\n");
		printf("      -n   answer no to all questions\n");
		printf("      -y   answer yes to all questions\n");
		printf("\n");
		exit(1);
	}
	argv++;
	if (*(cp = *argv) == '-') {
		argv++;
		argc--;
		while (*++cp) {
			switch (*cp) {
			case 'i':
				iflag++;
				break;
			case 'l':
				lflag++;
				break;
			case 'n':
				nflag++;
				break;
			case 'y':
				yflag++;
				break;
			default:
				printf("ERROR: illegal option -%c\n", *cp);
			}
		}
	}
	for (i = 1; i < argc; i++, argv++) {
		printf("\nC-ISAM File: %s\n\n", *argv);
		if (check(*argv) == 0) {
			n = countbits(idxmap, idxsize);
			printf("%ld index node(s) used, %ld free -- ", n, nidx - n);
			n = countbits(datmap, datsize);
			printf("%ld data record(s) used, %ld free\n", n, ndat - n);
		}
	}
	printf("\n");
}

/*
 * one C-ISAM file: name without .dat or .idx
 */
check(name)
char *name;
{
	int mode;
	int n;
	int status;
	register char *p;

	for (p = name; *p; p++)
		;
	p -= 4;
	if (stcmpr(p, ".dat") == 0 || stcmpr(p, ".idx") == 0)
		*p = '\0';
	if ((n = allocopen()) < 0)
		goto ret;
	if (0) {
nofile:
		bcerr("cannot open C-ISAM file");
out:
		freeopen(openp);
ret:
		return (-1);
	}
	mode = nflag ? ISINPUT : ISINOUT;
	openp->o_mode = mode + ISEXCLLOCK;
	if ((filep = openp->o_filep = allocfile(name, mode)) == 0)
		goto nofile;
	if (lksemaphore(1) == -1)
		goto bad;
	status = lkopenlock(ISEXCLLOCK);
	lksemaphore(0);
	if (status == -1)
		goto bad;
	filep->f_dictbp = bfread(1L);
	if (filep->f_dictbp == 0) {
		lkopenlock(0);
bad:
		cisamerr();
		goto out;
	}
	dictp = filep->f_dictbp->bf_buf;
	if (chkdict())
		goto fail;
	chkdata();
	if (chkindex())
		goto fail;
	chkfree();
	chkifree();
	if (ifree == 2)
		mkifree();
	if (dfree == 2)
		mkdfree();
	for (n = ldint(dictp + 8); n > 0; n--) {
		switch (keystat[n]) {
		case 0:
			break;
		case 1:
			delindex(n);
			break;
		case 2:
			mkindex(n);
			break;
		}
	}
	status = 0;
done:
	lksemaphore(1);
	lkopenlock(0);
	isexit();
	bfflush(filep->f_fileid);
	if (openp->o_flags & 0100)
		lksemaphore(0);
	freeopen(openp);
	return (status);
fail:
	status = -1;
	goto done;
}

/*
 * the dictionary: magic number, record sizes, file sizes; the maps of the index nodes and data records
 */
chkdict()
{
	register int n;
	long blk;
	long size;
	register struct buf *bp;

	printf("** Check Dictionary and File Sizes\n");
	if ((n = ((char)*(unsigned char *)dictp << 8) + ((char)((unsigned char *)dictp)[1] & 0377)) != 0xFE53) {
		bcerr("bad magic number");
		return (-1);
	}
	filep->f_nodsiz = n = ldint(dictp + 6);
	if (n > 512 || n < 127) {
		bcerr("bad index record size");
		return (-1);
	}
	filep->f_recsize = n = ldint(dictp + 13);
	if (n > 2048 || n < 1) {
		bcerr("bad data record size");
		return (-1);
	}
	size = lseek(filep->f_idxfd, 0L, 2) / (filep->f_nodsiz + 1);
	if ((nidx = ldlong(dictp + 37)) > size) {
		bcerr("warning: bad index file size");
		nidx = size;
		if (ask("Fix size ? ")) {
			stlong(nidx, dictp + 37);
			filep->f_dictbp->bf_flags |= BFMODF;
		}
	}
	idxsize = (nidx >> 3) + 1;
	size = lseek(filep->f_datfd, 0L, 2) / (filep->f_recsize + 1);
	if ((ndat = ldlong(dictp + 33)) > size) {
		bcerr("warning: bad data file size");
		ndat = size;
		if (ask("Fix size ? ")) {
			stlong(ndat, dictp + 33);
			filep->f_dictbp->bf_flags |= BFMODF;
		}
	}
	datsize = (ndat >> 3) + 1;
	if (idxmap)
		free(idxmap);
	if (datmap)
		free(datmap);
	if (idxtmp)
		free(idxtmp);
	if (dattmp)
		free(dattmp);
	if (keystat)
		free(keystat);
	idxmap = malloc(idxsize);
	datmap = malloc(datsize);
	idxtmp = malloc(idxsize);
	dattmp = malloc(datsize);
	keystat = malloc(ldint(dictp + 8) + 3);
	if (idxmap == 0 || datmap == 0 || idxtmp == 0 || dattmp == 0 || keystat == 0) {
		bcerr("cannot allocate main memory");
		return (-1);
	}
	clrbits(idxmap, idxsize);
	clrbits(datmap, datsize);
	clrbits(idxtmp, idxsize);
	clrbits(dattmp, datsize);
	setbit(idxmap, 1L);
	if (blk = ldlong(dictp + DI_AUDIT) & 0x7FFFFFFFL)
		setbit(idxmap, blk);
	for (blk = ldlong(dictp + 15); blk != 0; ) {
		if (blk <= 0 || blk > nidx) {
			bcerr("bad index node in key descriptors");
			return (-1);
		}
		if (setbit(idxmap, blk)) {
			bcerr("duplicate index node in key descriptors");
			return (-1);
		}
		if ((bp = bfread(blk)) == 0) {
			cisamerr();
			break;
		}
		blk = ldlong(bp->bf_buf + 2);
		bfrelease(bp);
	}
	return (0);
}

/*
 * the data records: those that can be read (-i: those not in the free list)
 */
chkdata()
{
	long rec;
	long blk;
	register int st;
	register int n;
	register char *p;
	register struct buf *bp;

	if (!iflag) {
		printf("** Check Data File Records\n");
		for (rec = 1; rec <= ndat; rec++) {
			if ((st = dataread(temprecord, rec)) == 0)
				setbit(datmap, rec);
			else if (st != -1)
				bcerr("bad data record");
		}
		return;
	}
	blk = ldlong(dictp + 25);
	setbits(datmap, datsize - 1);
	for (rec = ndat & ~7L; rec <= ndat; rec++)
		setbit(datmap, rec);
	clrbit(datmap, 0L);
	while (blk) {
		if (blk <= 0 || blk > nidx)
			return;
		if ((bp = bfread(blk)) == 0) {
			cisamerr();
			return;
		}
		if ((n = bp->bf_used - 6) < 0 || n > filep->f_nodsiz - 8) {
			bcerr("bad data free list format");
			return;
		}
		for (p = bp->bf_buf + 6; n > 0; p += 4, n -= 4) {
			rec = ldlong(p);
			if (rec > 0 && rec <= ndat)
				clrbit(datmap, rec);
		}
		blk = ldlong(bp->bf_buf + 2);
		bfrelease(bp);
	}
}

/*
 * the indexes: the key descriptions and the b-trees
 */
chkindex()
{
	struct keydesc kd;
	register int j;
	register int i;
	register struct keypart *kp;
	struct item *zero;

	printf("** Check Indexes and Key Descriptions\n");
	for (i = 1; keystat[i] = 0, kysearch(&kd, i) >= 0; i++) {
		if (kylegal(&kd, filep->f_recsize)) {
			bcerr("bad key description format");
			return (-1);
		}
		printf("**   Index %d = %s  ", i, kd.k_flags & ISDUPS ? "duplicates" : "unique key");
		for (kp = kd.k_part, j = 0; j < kd.k_nparts; j++, kp++)
			printf("(%d,%d,%d) ", kp->kp_start, kp->kp_leng, kp->kp_type);
		printf("\n");
		level = 0;
		clrbits(idxtmp, idxsize);
		clrbits(dattmp, datsize);
		order = 0;
		badtree = 0;
		dupdat = 0;
		baddat = 0;
		dupidx = 0;
		badidx = 0;
		zero = 0;
		chktree(kd.k_rootnode, &kd, zero, zero);
		{
			long n;

			n = countbits(dattmp, datsize);
			missdat = countbits(datmap, datsize) - n;
		}
		if (badidx || dupidx || baddat || dupdat || missdat || order) {
			if (badidx)
				errorl("%ld bad index node(s)", badidx);
			if (dupidx)
				errorl("%ld duplicate index node(s)", dupidx);
			if (baddat)
				errorl("%ld bad data record(s)", baddat);
			if (dupdat)
				errorl("%ld duplicate data record(s)", dupdat);
			if (missdat)
				errorl("%ld missing data record(s)", missdat);
			if (order)
				bcerr("index out of order");
			badtree = 1;
		}
		if (badtree && ask("Delete index ? ")) {
			clrbits(idxtmp, idxsize);
			keystat[i] = 1;
			if (ask("Remake index ? ")) {
				setbit(idxtmp, kd.k_rootnode);
				keystat[i] = 2;
			}
		}
		orbits(idxmap, idxtmp, idxsize);
	}
	if (ldint(dictp + 8) != --i) {
		bcerr("bad number of indexes");
		if (ask("Fix number ? ")) {
			stint(i, dictp + 8);
			filep->f_dictbp->bf_flags |= BFMODF;
		}
	}
	return (0);
}

/*
 * one node of a b-tree and the nodes below it; lo and hi bound its keys
 */
chktree(blk, kp, lo, hi)
long blk;
struct keydesc *kp;
struct item *lo, *hi;
{
	struct item it;
	struct item last;
	struct buf *bp;
	char *p;
	register struct item *ip;
	int off;
	int next;
	int used;

	ip = &it;
	if (blk <= 0 || blk > nidx) {
		badidx++;
		return;
	}
	if (setbit(idxtmp, blk)) {
		dupidx++;
		return;
	}
	if ((bp = bfread(blk)) == 0) {
		cisamerr();
		return;
	}
	p = bp->bf_buf + 2;
	if ((used = bp->bf_used - 2) < 0 || filep->f_nodsiz - 4 < used)
		goto bad;
	if (lflag) {
		printf("\nbtree level: %d, node: %ld, used: %d\n", level, blk, used);
		printf("flag totln keyln dupnm recptr  leadc tailc key\n");
	}
	itclear(ip);
	for (off = 0; off < used; off = next) {
		next = itunpack(p, off, ip, kp);
		if (ip->it_keylen < 0)
			goto bad;
		if (lo && itcompare(lo, ip, kp, 0) > 0)
			order = 1;
		if (bp->bf_level) {
			level++;
			chktree(ip->it_ptr, kp, lo, next < used ? ip : hi);
			level--;
			if (lflag)
				printf("\nbtree level: %d\n", level);
		} else if (ip->it_ptr <= 0 || ip->it_ptr > ndat || !tstbit(datmap, ip->it_ptr))
			baddat++;
		else if (setbit(dattmp, ip->it_ptr))
			dupdat++;
		if (lflag)
			prtitem(ip, kp);
		itcopy(ip, &last);
		lo = &last;
	}
	if (hi && itcompare(ip, hi, kp, 0) > 0)
		order = 1;
	goto out;
bad:
	errorl("bad b-tree node (%ld) format", blk);
	badtree = 1;
out:
	bfrelease(bp);
}

/*
 * an item of a b-tree (-l)
 */
prtitem(ip, kp)
register struct item *ip;
register struct keydesc *kp;
{
	printf("%3o  %4d  %4d  %4d  %6ld  %4d  %4d  ", ip->it_flags, ip->it_totlen, ip->it_keylen, ip->it_dupnum,
	    ip->it_ptr, ip->it_leadcnt, ip->it_trailcnt);
	switch (kp->k_type & TYPEMASK) {
	case CHARTYPE:
		ip->it_key[kp->k_len] = '\0';
		printf("%s\n", ip->it_key);
		break;
	case INTTYPE:
		printf("%d\n", ldint(ip->it_key));
		break;
	case LONGTYPE:
		printf("%ld\n", ldlong(ip->it_key));
		break;
	case FLOATTYPE:
		printf("%f\n", ldfloat(ip->it_key));
		break;
	case DOUBLETYPE:
		printf("%f\n", lddbl(ip->it_key));
		break;
	}
}

/*
 * the free list of the index nodes
 */
chkifree()
{
	register char *p;
	register int n;
	long blk;
	long b;
	register struct buf *bp;

	clrbits(idxtmp, idxsize);
	missidx = 0;
	badidx = 0;
	dupidx = 0;
	for (blk = ldlong(dictp + 29); blk; ) {
		if (blk <= 0 || blk > nidx) {
			badidx++;
			break;
		}
		if (setbit(idxtmp, blk) || tstbit(idxmap, blk)) {
			dupidx++;
			break;
		}
		if ((bp = bfread(blk)) == 0) {
			cisamerr();
			ifree = 1;
			break;
		}
		if ((n = bp->bf_used - 6) < 0 || n > filep->f_nodsiz - 8) {
			bcerr("bad index free list format");
			ifree = 1;
			break;
		}
		for (p = bp->bf_buf + 6; n > 0; p += 4, n -= 4) {
			b = ldlong(p);
			if (b <= 0 || b > nidx)
				badidx++;
			else if (setbit(idxtmp, b) || tstbit(idxmap, b))
				dupidx++;
		}
		blk = ldlong(bp->bf_buf + 2);
		bfrelease(bp);
	}
	orbits(idxtmp, idxmap, idxsize);
	missidx = nidx - countbits(idxtmp, idxsize);
	if (badidx || dupidx || missidx) {
		if (badidx)
			errorl("%ld bad index node(s)", badidx);
		if (dupidx)
			errorl("%ld duplicate index node(s)", dupidx);
		if (missidx)
			errorl("%ld missing index node(s)", missidx);
		ifree = 1;
	}
	if (ifree && ask("Fix index node free list ? ")) {
		clrbits(idxtmp, idxsize);
		ifree = 2;
	}
	orbits(idxmap, idxtmp, idxsize);
}

/*
 * the free list of the data records (its nodes are index nodes)
 */
chkfree()
{
	register char *p;
	register int n;
	long blk;
	long rec;
	register struct buf *bp;

	printf("** Check Data Record and Index Node Free Lists\n");
	clrbits(dattmp, datsize);
	dfree = 0;
	ifree = 0;
	missdat = 0;
	baddat = 0;
	dupdat = 0;
	for (blk = ldlong(dictp + 25); blk; ) {
		if (blk <= 0 || blk > nidx) {
			bcerr("bad index node");
			dfree = 1;
			ifree = 1;
			break;
		}
		if (setbit(idxtmp, blk) || tstbit(idxmap, blk)) {
			bcerr("duplicate index node");
			dfree = 1;
			ifree = 1;
			break;
		}
		if ((bp = bfread(blk)) == 0) {
			cisamerr();
			dfree = 1;
			break;
		}
		if ((n = bp->bf_used - 6) < 0 || n > filep->f_nodsiz - 8) {
			bcerr("bad data record free list format");
			dfree = 1;
			break;
		}
		for (p = bp->bf_buf + 6; n > 0; p += 4, n -= 4) {
			rec = ldlong(p);
			if (rec <= 0 || rec > ndat)
				baddat++;
			else if (setbit(dattmp, rec) || tstbit(datmap, rec))
				dupdat++;
		}
		blk = ldlong(bp->bf_buf + 2);
		bfrelease(bp);
	}
	orbits(dattmp, datmap, datsize);
	missdat = ndat - countbits(dattmp, datsize);
	if (baddat || dupdat || missdat) {
		if (baddat)
			errorl("%ld bad data record(s)", baddat);
		if (dupdat)
			errorl("%ld duplicate data record(s)", dupdat);
		if (missdat)
			errorl("%ld missing data record(s)", missdat);
		dfree = 1;
	}
	if (dfree && ask("Fix data record free list ? ")) {
		clrbits(idxtmp, idxsize);
		dfree = 2;
	}
	orbits(idxmap, idxtmp, idxsize);
}

mkifree()
{
	long blk;

	printf("** Recreate Index Node Free List\n");
	stlong(0L, dictp + 29);
	for (blk = 1; blk <= nidx; blk++)
		if (!tstbit(idxmap, blk))
			freerec(blk, 0);
}

mkdfree()
{
	long rec;

	printf("** Recreate Data Record Free List\n");
	stlong(0L, dictp + 25);
	for (rec = 1; rec <= ndat; rec++)
		if (!tstbit(datmap, rec))
			freerec(rec, 1);
}

delindex(n)
{
	struct keydesc kd;

	printf("** Delete Index %d\n", n);
	if (kysearch(&kd, n) < 0 || kydelete(&kd))
		cisamerr();
}

mkindex(n)
{
	register struct buf *bp;
	long rec;
	struct keydesc kd;
	struct item it;

	printf("** Recreate Index %d\n", n);
	if (kysearch(&kd, n)) {
		bcerr("cannot find key for index");
		return;
	}
	bp = bfgetclr(kd.k_rootnode);
	bp->bf_used = 2;
	bp->bf_level = 0;
	bp->bf_type = 0;
	bfdwrite(bp);
	for (rec = 1; rec <= ndat; rec++) {
		if (dataread(temprecord, rec) < 0)
			continue;
		itmake(temprecord, &it, &kd);
		it.it_ptr = rec;
		if (btadditem(&it, &kd)) {
			if (iserrno == EDUPL)
				errorl("duplicate key value, record %ld", rec);
			else
				cisamerr();
			iserrno = 0;
		}
	}
}

/*
 * the bit maps: bit n of map
 */
setbit(map, n)
register char *map;
long n;
{
	register int old;
	register int mask;

	map += n >> 3;
	mask = 1 << (n & 7);
	old = (*map & mask) != 0;
	*map |= mask;
	return (old);
}

clrbit(map, n)
register char *map;
long n;
{
	register int old;
	register int mask;

	map += n >> 3;
	mask = 1 << (n & 7);
	old = (*map & mask) != 0;
	*map &= ~mask;
	return (old);
}

tstbit(map, n)
register char *map;
long n;
{
	register int old;
	register int mask;

	map += n >> 3;
	mask = 1 << (n & ~0xfff8);
	return ((*map & mask) != 0);
}

long
countbits(map, n)
register char *map;
register int n;
{
	register unsigned c;
	long cnt;

	cnt = 0;
	while (n--) {
		c = *map++ & 0377;
		if (c == 0377) {
			cnt += 8;
			continue;
		}
		while (c) {
			if (c & 1)
				cnt++;
			c >>= 1;
		}
	}
	return (cnt);
}

orbits(to, from, n)
register char *to, *from;
register int n;
{
	while (n--)
		*to++ |= *from++;
}

clrbits(map, n)
register char *map;
register int n;
{
	while (n--)
		*map++ = 0;
}

setbits(map, n)
register char *map;
register int n;
{
	while (n--)
		*map++ = 0377;
}

bcerr(s)
char *s;
{
	printf("\nERROR: %s\n", s);
}

errorl(fmt, l)
char *fmt;
long l;
{
	printf("\nERROR: ");
	printf(fmt, l);
	printf("\n");
}

/*
 * the error of C-ISAM (iserrno, iserrio)
 */
cisamerr()
{
	register char *msg;
	register char *what;

	if (iserrno == 0)
		return;
	if (iserrno <= 99) {
		switch (iserrio & 0360) {
		case 0020:
			msg = "open";
			break;
		case 0040:
			msg = "creat";
			break;
		case 0060:
			msg = "lseek";
			break;
		case 0100:
			msg = "read";
			break;
		case 0120:
			msg = "write";
			break;
		case 0140:
			msg = "locking";
			break;
		case 0160:
			msg = "ioctl";
			break;
		default:
			msg = "";
		}
		switch (iserrio & 017) {
		case 1:
			what = "index";
			break;
		case 2:
			what = "data";
			break;
		case 3:
			what = "audit";
			break;
		case 4:
			what = "lock";
			break;
		case 5:
			what = "semaphore";
			break;
		default:
			what = "";
		}
		printf("\nSYSTEM ERROR: ");
		if (iserrio)
			printf("%s(%s): ", msg, what);
		if (iserrno <= sys_nerr)
			printf("%s", sys_errlist[iserrno]);
		printf("\n");
	} else {
		switch (iserrno) {
		case EDUPL:
			msg = "duplicate record";
			break;
		case ENOTOPEN:
			msg = "file not open";
			break;
		case EBADARG:
			msg = "illegal argument";
			break;
		case EBADKEY:
			msg = "illegal key desc";
			break;
		case ETOOMANY:
			msg = "too many files open";
			break;
		case EBADFILE:
			msg = "bad isam file format";
			break;
		case ENOTEXCL:
			msg = "non-exclusive access";
			break;
		case ELOCKED:
			msg = "record locked";
			break;
		case EKEXISTS:
			msg = "key already exists";
			break;
		case EPRIMKEY:
			msg = "is primary key";
			break;
		case EENDFILE:
			msg = "end/begin of file";
			break;
		case ENOREC:
			msg = "no record found";
			break;
		case ENOCURR:
			msg = "no current record";
			break;
		case EFLOCKED:
			msg = "file locked";
			break;
		case EFNAME:
			msg = "file name too long";
			break;
		case ENOLOK:
			msg = "can't create lock file";
			break;
		default:
			msg = "unknown error code";
		}
		printf("\nC-ISAM ERROR: %s\n", msg);
	}
	iserrio = 0;
	iserrno = 0;
}

/*
 * a question: 1 for yes (-y), 0 for no (-n, the end of the input)
 */
ask(s)
char *s;
{
	char buf[10];

	printf(s);
	if (nflag) {
		printf("no\n\n");
		return (0);
	}
	if (yflag) {
		printf("yes\n\n");
		return (1);
	}
	for (;;) {
		if (fgets(buf, 10, stdin) == NULL)
			return (0);
		printf("\n");
		switch (buf[0]) {
		case 'N':
		case 'n':
			return (0);
		case 'Y':
		case 'y':
			return (1);
		}
		printf("Answer yes or no ? ");
	}
	return (0);
}

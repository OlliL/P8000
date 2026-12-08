/*
 *	Huffman encoding program 
 *	Adapted April 1979, from program by T.G. Szymanski, March 1978
 *	Usage:	pack [[ - ] filename ... ] filename ...
 *		- option: enable/disable listing of statistics
 */

/*
 * Host version (Linux, macOS; gcc, clang): made from WEGA/src/cmd/pack.c by the port rules in
 * host/HANDOFF_wega_disasm.md; the same packed files, messages and exit status.
 * Differences to the WEGA source: fixed width types for the WEGA long (int32_t, uint32_t), the four bytes of the
 * mask are taken big endian by shifting (the Z8000 is big endian), ANSI prototypes, utime with a struct utimbuf,
 * outfile starts as -1 (the original closes file 0 when the first file fails before its output file exists).
 */
static char sccsid[] __attribute__((unused)) = "@[$]pack.c\t2.1  07/28/82 14:45:34 - 87wega3.2";

#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <unistd.h>
#include <fcntl.h>
#include <utime.h>
#include <sys/types.h>
#include <sys/stat.h>

#define	END	256
#define	BLKSIZE	512
#define NAMELEN 80
#define PACKED 017436 /* <US><RS> - Unlikely value */
#define	SUF0	'.'
#define	SUF1	'z'

struct stat status, ostatus;

/* character counters */
int32_t	count [END+1];
int32_t	insize;
int32_t	outsize;
int32_t	dictsize;
int	diffbytes;

/* i/o stuff */
char	vflag = 0;
char	filename [NAMELEN];
int	infile;		/* unpacked file */
int	outfile = -1;	/* packed file */
char	inbuff [BLKSIZE];
char	outbuff [BLKSIZE+4];

/* variables associated with the tree */
int	maxlev;
int	levcount [25];
int	lastnode;
int	parent [2*END+1];

/* variables associated with the encoding process */
char	length [END+1];
uint32_t	bits [END+1];
uint32_t	mask;
uint32_t	inc;
/* byte k of mask, most significant first (the Z8000 order of c0..c3) */
#define maskbyte(k) ((char) ((mask >> (24 - 8*(k))) & 0377))

/* the heap */
int	n;
struct	heap {
	long int count;
	int node;
} heap [END+2];
#define hmove(a,b) {(b).count = (a).count; (b).node = (a).node;}

static int input (void);
static int output (void);
static void heapify (int i);
static int packfile (void);

/* gather character frequency statistics */
/* return 1 if successful, 0 otherwise */
static int input (void)
{
	int i;
	for (i=0; i<END; i++)
		count[i] = 0;
	while ((i = read(infile, inbuff, BLKSIZE)) > 0)
		while (i > 0)
			count[inbuff[--i]&0377] += 2;
	if (i == 0)
		return (1);
	printf (": read error");
	return (0);
}

/* encode the current file */
/* return 1 if successful, 0 otherwise */
static int output (void)
{
	int c, i, inleft;
	char *inp = inbuff;
	int q;
	char *outp;
	int bitsleft;
	int32_t temp;
	ssize_t got;

	/* output ``PACKED'' header */
	outbuff[0] = 037; 	/* ascii US */
	outbuff[1] = 036; 	/* ascii RS */
	/* output the length and the dictionary */
	temp = insize;
	for (i=5; i>=2; i--) {
		outbuff[i] =  (char) (temp & 0377);
		temp >>= 8;
	}
	outp = &outbuff[6];
	*outp++ = maxlev;
	for (i=1; i<maxlev; i++)
		*outp++ = levcount[i];
	*outp++ = levcount[maxlev]-2;
	for (i=1; i<=maxlev; i++)
		for (c=0; c<END; c++)
			if (length[c] == i)
				*outp++ = c;
	dictsize = outp-&outbuff[0];

	/* output the text */
	lseek(infile, 0L, 0);
	outsize = 0;
	bitsleft = 8;
	inleft = 0;
	do {
		if (inleft <= 0) {
			got = read(infile, inp = &inbuff[0], BLKSIZE);
			inleft = (int) got;
			if (inleft < 0) {
				printf (": read error");
				return (0);
			}
		}
		c = (--inleft < 0) ? END : (*inp++ & 0377);
		mask = bits[c]<<bitsleft;
		q = 0;
		if (bitsleft == 8)
			*outp = maskbyte(q++);
		else
			*outp |= maskbyte(q++);
		bitsleft -= length[c];
		while (bitsleft < 0) {
			*++outp = maskbyte(q++);
			bitsleft += 8;
		}
		if (outp >= &outbuff[BLKSIZE]) {
			if (write(outfile, outbuff, BLKSIZE) != BLKSIZE) {
wrerr:				printf (".z: write error");
				return (0);
			}
			memcpy(outbuff, &outbuff[BLKSIZE], 4);
			outp -= BLKSIZE;
			outsize += BLKSIZE;
		}
	} while (c != END);
	if (bitsleft < 8)
		outp++;
	c = outp-outbuff;
	if (write(outfile, outbuff, c) != c)
		goto wrerr;
	outsize += c;
	return (1);
}

/* makes a heap out of heap[i],...,heap[n] */
static void heapify (int i)
{
	int k;
	int lastparent;
	struct heap heapsubi;
	hmove (heap[i], heapsubi);
	lastparent = n/2;
	while (i <= lastparent) {
		k = 2*i;
		if (heap[k].count > heap[k+1].count && k < n)
			k++;
		if (heapsubi.count < heap[k].count)
			break;
		hmove (heap[k], heap[i]);
		i = k;
	}
	hmove (heapsubi, heap[i]);
}

/* return 1 after successful packing, 0 otherwise */
static int packfile (void)
{
	int c, i, p;
	int32_t bitsout;

	/* gather frequency statistics */
	if (input() == 0)
		return (0);

	/* put occurring chars in heap with their counts */
	diffbytes = -1;
	count[END] = 1;
	insize = n = 0;
	for (i=END; i>=0; i--) {
		parent[i] = 0;
		if (count[i] > 0) {
			diffbytes++;
			insize += count[i];
			heap[++n].count = count[i];
			heap[n].node = i;
		}
	}
	if (diffbytes == 1) {
		printf (": trivial file");
		return (0);
	}
	insize >>= 1;
	for (i=n/2; i>=1; i--)
		heapify(i);

	/* build Huffman tree */
	lastnode = END;
	while (n > 1) {
		parent[heap[1].node] = ++lastnode;
		inc = heap[1].count;
		hmove (heap[n], heap[1]);
		n--;
		heapify(1);
		parent[heap[1].node] = lastnode;
		heap[1].node = lastnode;
		heap[1].count += inc;
		heapify(1);
	}
	parent[lastnode] = 0;

	/* assign lengths to encoding for each character */
	bitsout = maxlev = 0;
	for (i=1; i<=24; i++)
		levcount[i] = 0;
	for (i=0; i<=END; i++) {
		c = 0;
		for (p=parent[i]; p!=0; p=parent[p])
			c++;
		levcount[c]++;
		length[i] = c;
		if (c > maxlev)
			maxlev = c;
		bitsout += c*(count[i]>>1);
	}
	if (maxlev > 24) {
		/* can't occur unless insize >= 2**24 */
		printf (": Huffman tree has too many levels");
		return(0);
	}

	/* don't bother if no compression results */
	outsize = ((bitsout+7)>>3)+6+maxlev+diffbytes;
	if ((insize+BLKSIZE-1)/BLKSIZE <= (outsize+BLKSIZE-1)/BLKSIZE) {
		printf (": no saving");
		return(0);
	}

	/* compute bit patterns for each character */
	inc = 1L << 24;
	inc >>= maxlev;
	mask = 0;
	for (i=maxlev; i>0; i--) {
		for (c=0; c<=END; c++)
			if (length[c] == i) {
				bits[c] = mask;
				mask += inc;
			}
		mask &= ~inc;
		inc <<= 1;
	}

	return (output());
}

int main(int argc, char *argv[])
{
	int i;
	char *cp;
	int k, sep;
	int fcount =0; /* count failures */
	int got;
	struct utimbuf times;

	for (k=1; k<argc; k++)
	{       if (argv[k][0] == '-' && argv[k][1] == '\0')
		{       vflag = 1 - vflag;
			continue;
		}
		fcount++; /* increase failure count - expect the worst */
		/* the corpus starts the host tool by its path; the original is started by its word */
		{
			const char *p = strrchr (argv[0], '/');
			printf ("%s: %s", p ? p + 1 : argv[0], argv[k]);
		}
		sep = -1;  cp = filename;
		for (i=0; i < (NAMELEN-3) && (*cp = argv[k][i]); i++)
			if (*cp++ == '/') sep = i;
		if (cp[-1]==SUF1 && cp[-2]==SUF0)
		{	printf (": already packed\n");
			continue;
		}
		if (i >= (NAMELEN-3) || (i-sep) > 13)
		{       printf (": file name too long\n");
			continue;
		}
		if ((infile = open (filename, 0)) < 0)
		{       printf (": cannot open\n");
			continue;
		}
		fstat(infile,&status);
		if (status.st_mode&040000)
		{       printf (": cannot pack a directory\n");
			goto closein;
		}
		if( status.st_nlink != 1 )
		{	printf(": has links\n");
			goto closein;
		}
		*cp++ = SUF0;  *cp++ = SUF1;  *cp = '\0';
		if( stat(filename, &ostatus) != -1)
		{
			printf(".z: already exists\n");
			goto closein;
		}
		if ((outfile = creat (filename, status.st_mode&07777)) < 0)
		{       printf (".z: cannot create\n");
			goto closein;
		}
		got = chown (filename, status.st_uid, status.st_gid);
		(void) got;

		if (packfile())
		{       unlink(argv[k]);
			fcount--;  /* success after all */
			printf (": %.1f%% Compression\n",
				((double)(-outsize+(insize))/(double)insize)*100);
			/* output statistics */
			if (vflag) {
				printf("	from %ld to %ld bytes\n",  (long) insize, (long) outsize);
				printf("	Huffman tree has %d levels below root\n", maxlev);
				printf("	%d distinct bytes in input\n", diffbytes);
				printf("	dictionary overhead = %ld bytes\n", (long) dictsize);
				printf("	effective  entropy  = %.2f bits/byte\n", 
					((double) outsize / (double) insize) * 8 );
				printf("	asymptotic entropy  = %.2f bits/byte\n", 
					((double) (outsize-dictsize) / (double) insize) * 8 );
			}
		}
		else
		{       printf (" - file unchanged\n");
			unlink(filename);
		}

      closein:	close (outfile);
		close (infile);
		times.actime = status.st_atime;
		times.modtime = status.st_mtime;
		utime(filename, &times);/* preserve acc & mod times */
	}
	return (fcount);
}


/* drv_md.c - md, the hard disk (src/uts/dev/md.c): block (b0) and raw (c0), the partition by the minor.
 *
 * A partition has the size of md_sizes (src/uts/conf/wpar.c, h/mdsize.h: blocks of 512 bytes); its bytes are the backend
 * the case gives the device (a model line of the block or of the raw name: md3 and rmd3 are one partition), else the
 * partition is empty: a file of the run directory, DIR/disk.mdN, sparse, of the partition's size, kept for the run.
 * An image smaller than its partition reads as zeros behind its end. mdstrat: a request with a block behind the end of the
 * partition (blkno + count > nblocks) fails as a whole: EIO (physio for the raw device, bread for the block device; the
 * kernel's u_deverr is DEMEDIA). A minor without a partition (md5..md9: 0 blocks, and behind the table): every request
 * fails the same way; the open succeeds (mdopen checks nothing). */
#include "wega.h"

#define NMD 20
static const long md_nblocks[NMD] = {	/* md_sizes of conf/wpar.c: USR SWAP ROOT TMP Z MD5..MD9, MD10..MD19 (unit 1) */
	13000, 3000, 7000, 4000, 60732, 0, 0, 0, 0, 0,
	40000, 47732, 0, 0, 0, 0, 0, 0, 0, 0
};

static long md_size(int e)	/* the bytes of the partition of device e */
{
	unsigned m = devent[e].minor;
	return m < NMD ? md_nblocks[m] * 512L : 0;
}

/* the other name of the same partition (the raw device of a block device, the block device of a raw one) */
static int md_twin(int e)
{
	return dev_find(devent[e].type == 'b' ? 'c' : 'b', devent[e].major, devent[e].minor);
}

static int md_open(int e, int mode)
{
	char f[1200], n[32];
	int t = md_twin(e), fd;
	if (devent[e].model[0]) return backend_open(e, mode);
	if (t >= 0 && devent[t].model[0]) {	/* the model given to the other name of the partition */
		fd = backend_open(t, mode);
		if (fd >= 0) { devent[t].opens--; devent[e].opens++; }
		return fd;
	}
	snprintf(n, sizeof n, "disk.md%u", devent[e].minor);
	if (!run_file(n, f, sizeof f)) return -ENXIO;	/* no machine: no disk */
	if ((fd = open(f, O_RDWR | O_CREAT, 0644)) < 0) return -errno;	/* made at the first open, of the partition's size */
	if (md_size(e) > 0) {
		struct stat st;
		if (fstat(fd, &st) == 0 && st.st_size < md_size(e) && ftruncate(fd, md_size(e)) < 0) { close(fd); return -errno; }
	}
	close(fd);
	if ((fd = open(f, mode & 3)) < 0) return -errno;
	devent[e].opens++;
	return fd;
}

static int md_rw(int e, int fd, int wr, uint8_t *buf, int n)
{
	off_t off = lseek(fd, 0, SEEK_CUR);
	long nb = md_size(e) / 512;
	int k;
	if (off < 0) return -errno;
	if (n <= 0) return 0;
	/* the blocks of the request: raw (physio) blkno = offset / 512 and count / 512 rounded up; block (readi, writei)
	   every block the bytes touch */
	if ((off >> 9) + ((devent[e].type == 'c' ? 0 : (off & 511)) + n + 511) / 512 > nb)
		return -EIO;	/* a block behind the end of the partition */
	k = wr ? write(fd, buf, n) : read(fd, buf, n);
	if (k < 0) return -errno;
	if (!wr && k < n) {	/* an image smaller than its partition: zeros behind its end */
		memset(buf + k, 0, n - k);
		if (lseek(fd, off + n, SEEK_SET) < 0) return -errno;
		k = n;
	}
	return k;
}

const Driver drv_md = { "md", md_open, backend_close, drv_noioctl, md_rw };

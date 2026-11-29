/*
 * dev.h - the devices of the guest (increment 162 step 2), as the kernel has them (src/uts/conf/conf.c, h/conf.h):
 *
 *   special file   a host file of exactly SPEC_LEN bytes, one record "#z8k-emu special file c 006 001\n" (the type b or c,
 *                  major and minor in three digits): the name of a device, in any directory (dev.c)
 *   devfs          the machine's /dev: the directory devfs of the run directory, one special file per name of the table
 *                  dev of the machine (devtab.wega and its model lines), made by the first process of a run (dev.c)
 *   device         one per entry of the table: type, major, minor and the model a case gives it (DevEnt)
 *   switch         bdevsw and cdevsw by major (devsw.c); a major without a driver: ENXIO, as nodev
 *   driver         open, close, ioctl of a device (drv_*.c); reads and writes go to the host fd the open gave, or
 *                  through the driver's rw (md: the end of a partition)
 *   backend        what a driver opens: an image file, a host file, a stream to a model program, the console (backend.c)
 */
#ifndef DEV_H
#define DEV_H

#define SPEC_LEN 32

typedef struct { char type; unsigned major, minor; } Spec;

int spec_get(const char *hp, const struct stat *st, Spec *s);	/* 1: hp (st its host stat) is a special file */
int spec_put(const char *hp, char type, unsigned major, unsigned minor, unsigned mode);	/* 0 or -errno */
int spec_stat(const char *hp, struct stat *st);	/* the host stat st of hp as the guest sees it; 1: a special file */

typedef struct Driver {
	const char *name;
	int (*open)(int e, int mode);				/* the host fd or -errno (e: the device, devent) */
	void (*close)(int e, int fd);
	int (*ioctl)(Z8K *c, int e, int fd, unsigned cmd, Ad p);	/* 0 or -errno */
	int (*rw)(int e, int fd, int wr, uint8_t *buf, int n);		/* read or write: the count or -errno; NULL: the host fd */
} Driver;

extern const Driver *const bdevsw[16];
extern const Driver *const cdevsw[16];
extern const Driver drv_md, drv_fd, drv_ud, drv_mm, drv_sy, drv_sio, drv_lp;

int drv_noioctl(Z8K *c, int e, int fd, unsigned cmd, Ad p);	/* ENOTTY */
int backend_open(int e, int mode);				/* the model of the device: image, host, proc, console */
void backend_close(int e, int fd);
void backend_exit(void);

int dev_find(char type, unsigned major, unsigned minor);	/* the device of these numbers, -1 */
int dev_add(char type, unsigned major, unsigned minor);		/* a device not in the table (mknod): its index, -1 */
int dev_rw(int fd, int wr, uint8_t *buf, int n);		/* a read or write by the driver of a device fd: count, -errno; -2: not one */
int dev_open_file(const char *hp, int mode);			/* hp a special file: its device opened (fd or -errno), -2: no special file */
int devfs_rank(const char *name);				/* the line of name in the table, -1 */
const char *devfs_dir(void);					/* the machine's /dev (host path), NULL: the host's /dev */

#endif

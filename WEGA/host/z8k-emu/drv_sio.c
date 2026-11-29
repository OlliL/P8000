/* drv_sio.c - sio, the terminals (src/uts/dev/siok.c, tty.c), and sy, /dev/tty (sys.c): today the console only (minor 1):
 * the minimal terminal of the machine; its tty ioctls keep the settings (the terminal does not act on them yet). The other
 * terminals (tty0, tty2..tty7) and a /dev/tty of their own come after increment 175. */
#include "wega.h"

static const char *con_statefile(void);
static void con_load(void);
static void con_save(void);

/* the tty ioctls of the console: the settings are kept (the minimal terminal does not act on them yet) */
static uint8_t con_sgtty[6] = { 13, 13, '#', '@', 0, 010 | 020 };	/* B9600, erase #, kill @, ECHO|CRMOD */
static uint8_t con_tchars[6] = { 0177, 034, 021, 023, 004, 0377 };
static uint8_t con_termio[18] = { 0x05, 0x26, 0x00, 0x05, 0x00, 0xbd, 0x00, 0x3b, 0, 0177, 034, '#', '@', 004, 0, 0, 0, 0 };

/* "console keep" of the machine: the settings of the console live in its file console (sgtty, tchars, termio: 30 bytes), read before every
   get and written after every set, so that every process of the run (a fork is a host fork) and every later run with the
   same FILE sees what one of them set; without FILE (or before the first set) the settings are the model's above */
static const char *con_statefile(void)
{
	static int done;
	static char f[1100];
	static int on;
	if (!done) { done = 1; on = run_console_keep() && run_file("console", f, sizeof f); }	/* "console keep" */
	return on ? f : NULL;
}

static void con_load(void)
{
	const char *f = con_statefile();
	uint8_t b[30];
	FILE *fp;
	if (!f || !(fp = fopen(f, "rb"))) return;
	if (fread(b, 1, 30, fp) == 30) {
		memcpy(con_sgtty, b, 6);
		memcpy(con_tchars, b + 6, 6);
		memcpy(con_termio, b + 12, 18);
	}
	fclose(fp);
}

static void con_save(void)
{
	const char *f = con_statefile();
	char tmp[1100];
	FILE *fp;
	if (!f) return;
	snprintf(tmp, sizeof tmp, "%s.%d", f, (int)getpid());	/* written whole and renamed: a reader never sees half of it */
	if (!(fp = fopen(tmp, "wb"))) return;
	fwrite(con_sgtty, 1, 6, fp);
	fwrite(con_tchars, 1, 6, fp);
	fwrite(con_termio, 1, 18, fp);
	fclose(fp);
	rename(tmp, f);
}

static int sio_ioctl(Z8K *c, int e, int fd, unsigned cmd, Ad p)
{
	(void)fd;
	if (e != console_ent())
		return -ENOTTY;
	con_load();
	switch (cmd) {
	case ('t' << 8) | 8: gwrite(c, p, con_sgtty, 6); return 0;			/* TIOCGETP */
	case ('t' << 8) | 9: case ('t' << 8) | 10: gread(c, p, con_sgtty, 6); con_save(); return 0;	/* TIOCSETP, TIOCSETN */
	case ('t' << 8) | 18: gwrite(c, p, con_tchars, 6); return 0;			/* TIOCGETC */
	case ('t' << 8) | 17: gread(c, p, con_tchars, 6); con_save(); return 0;	/* TIOCSETC */
	case ('t' << 8) | 16: case ('t' << 8) | 2: return 0;				/* TIOCFLUSH, TIOCHPCL */
	case ('T' << 8) | 1: gwrite(c, p, con_termio, 18); return 0;			/* TCGETA */
	case ('T' << 8) | 2: case ('T' << 8) | 3: case ('T' << 8) | 4: gread(c, p, con_termio, 18); con_save(); return 0;	/* TCSETA, TCSETAW, TCSETAF */
	case ('T' << 8) | 5: case ('T' << 8) | 6: case ('T' << 8) | 7: return 0;	/* TCSBRK, TCXONC, TCFLSH */
	}
	return -EINVAL;
}

const Driver drv_sio = { "sio", backend_open, backend_close, sio_ioctl, NULL };
const Driver drv_sy = { "sy", backend_open, backend_close, drv_noioctl, NULL };

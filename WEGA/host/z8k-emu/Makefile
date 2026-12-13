# z8k-emu: user-mode Z8000 emulator that runs original WEGA binaries on Linux.
CC     ?= cc
CFLAGS ?= -O2 -Wall

all: z8k-emu

# the WEGA side, one file per subject (increment 162): main, the system call entry, s.out, the file system, mounts,
# signals, processes, the devices (special files, the switch, the drivers, the backends), users, the machine of a run,
# the host differences
WEGA_SRC = main.c sys.c sout.c fs.c mount.c sig.c proc.c dev.c devsw.c drv_md.c drv_fd.c drv_ud.c drv_mm.c drv_sio.c drv_lp.c \
	backend.c user.c run.c host.c devtab_gen.c ktab.c cover.c

z8k-emu: z8k.c epu.c fpe_gen.c $(WEGA_SRC) z8k.h z8k_int.h wega.h host.h dev.h
	$(CC) $(CFLAGS) -o $@ z8k.c epu.c $(WEGA_SRC)

# devtab_gen.c is checked in (the /dev of the machine); regenerate after changing devtab.wega
devtab:
	{ echo '/* generated from devtab.wega by make devtab: the /dev of WEGA 3.1 (dev.c) */'; \
	  echo 'const char devtab_wega[] ='; sed -e '/^#/d' -e 's/.*/	"&\\n"/' devtab.wega; echo '	"";'; } > devtab_gen.c

# fpe_gen.c is checked in; regenerate after changing fpe.s or fpe2c.py
fpe:
	python3 fpe2c.py ../../src/uts/conf/fpe.s > fpe_gen.c

clean:
	rm -f z8k-emu *.o

.PHONY: all clean fpe devtab

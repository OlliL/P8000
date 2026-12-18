# WEGA src: the libraries and the commands, each with the compiler and the libc of its time.
#
#   make                  everything, in this order:
#   make stage1           the old compilers including their cas, with the shipped tools and the shipped /lib/libc.a; installed below OLDROOT.
#                         printf, fprintf, sprintf and _doprnt come from the old libc (OLDPRINTF): popt uses the value of sprintf, the
#                         buffer (the shipped one returns a count); the shipped _doprnt reads base and val of the last conversion
#                         for a %s (uninitialised: "r2" came out as "-2" behind the old printf, libl reject.c). With the old
#                         _doprnt the dummy _fegcvt of ffltioc.o (from /lib/libc.a) is linked in front of libc.a, otherwise the
#                         first _fegcvt of libc.a, the real fltioc.o with the floating point output, comes in (text overflow of
#                         the vc scodgen); the shipped _doprnt.o stands behind fltioc.o in libc.a and gets them from ffltioc.o.
#   make lib              lib/libc/libc.a and lib/libc-vN.a, with the shipped tools and the old compilers
#   make stage2           the old compilers once more, now with the libc of their time; installed below OLDROOT
#   make cmds             cmd/
#   make uts              the kernel (uts/)
#   make install          the shipped programs and libc.a of cmd/ and lib/, stripped as the originals, and the kernel (uts/), below PREFIX
#   make floppies         what the installation floppies need besides the install tree (boot0.fd), below FLOPPIES (host/floppies)
#   make clean
#
# OLDROOT: where the old compilers go (bin/ccvN, lib/vN/, lib/old/cas). PREFIX: the root of make install.

CC = cc
CAS = cas
PREFIX = /
FLOPPIES = /floppies
OLDROOT = /
OLDPRINTF  = ../../../../lib/stage1lib.a
# the same seen from the passes (cmd/cc/PASS/build/X, one level deeper than the driver cmd/cc/build/X)
OLDPRINTF5 = ../../../../../lib/stage1lib.a
MAKEARGS =

all: stage1 lib stage2 cmds uts

lib/stage1lib.a:
	cd lib/oldlibc/printf ; cp 0_5.c s1p.c ; $(CC) -O -c s1p.c ; rm -f s1p.c
	cd lib/oldlibc/doprnt ; cp 0_5.s s1d.s ; $(CAS) -u -o s1d.o s1d.s ; rm -f s1d.s
	cd lib/oldlibc/doprnt ; ar x /lib/libc.a ffltioc.o ; mv ffltioc.o s1f.o
	ar cr lib/stage1lib.a lib/oldlibc/printf/s1p.o lib/oldlibc/doprnt/s1d.o lib/oldlibc/doprnt/s1f.o

stage1: lib/stage1lib.a
	cd cmd/cas    ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) oldinstall PREFIX=$(OLDROOT)

	cd cmd/cc/cparse ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) oldinstall PREFIX=$(OLDROOT) LIBC='$(OLDPRINTF5) /lib/libc.a'
	cd cmd/cc/codgen ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) oldinstall PREFIX=$(OLDROOT) LIBC='$(OLDPRINTF5) /lib/libc.a' VQCC=cc
	cd cmd/cc/popt   ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) oldinstall PREFIX=$(OLDROOT) LIBC='$(OLDPRINTF5) /lib/libc.a'
	cd cmd/cc        ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) oldinstall PREFIX=$(OLDROOT) LIBC='$(OLDPRINTF)  /lib/libc.a'

# not everything in lib/ is threadsafe
lib: FORCE
	cd lib ; $(MAKE) MAKEARGS=$(MAKEARGS)

stage2:
	cd cmd/cc/cparse ; $(MAKE) clean ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) old
	cd cmd/cc/codgen ; $(MAKE) clean ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) old
	cd cmd/cc/popt   ; $(MAKE) clean ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) old
	cd cmd/cc        ; $(MAKE) clean ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) old

	cd cmd/cc/cparse ; $(MAKE) oldinstall PREFIX=$(OLDROOT)
	cd cmd/cc/codgen ; $(MAKE) oldinstall PREFIX=$(OLDROOT)
	cd cmd/cc/popt   ; $(MAKE) oldinstall PREFIX=$(OLDROOT)
	cd cmd/cc        ; $(MAKE) oldinstall PREFIX=$(OLDROOT)
	cd cmd/sld       ; $(MAKE) oldinstall PREFIX=$(OLDROOT)

cmds:
	cd cmd ; $(MAKE) all

uts:
	cd uts ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) all

install:
	cd lib  ; $(MAKE) install PREFIX=$(PREFIX)
	cd cmd  ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) install PREFIX=$(PREFIX)
	cd etc  ; $(MAKE) install PREFIX=$(PREFIX)
	cd man  ; $(MAKE) install PREFIX=$(PREFIX)
	cd head ; $(MAKE) install PREFIX=$(PREFIX)
	cd uts  ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) install PREFIX=$(PREFIX)
	cd etc  ; $(MAKE) dirs PREFIX=$(PREFIX)

floppies:
	sh mkdirs.sh $(PREFIX)$(FLOPPIES)
	cd cmd/BOOT0 ; $(MAKE) floppies FLOPPIES=$(PREFIX)$(FLOPPIES)

clean:
	rm -f lib/stage1lib.a
	cd lib ; $(MAKE) clean
	cd cmd ; $(MAKE) clean
	cd uts ; $(MAKE) clean

FORCE:

.PHONY: all stage1 lib stage2 cmds uts install floppies clean

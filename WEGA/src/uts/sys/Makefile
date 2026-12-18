# uts/sys: the kernel proper, library LIB1 (usr/sys/sys/LIB1).
# The modules of Zilog (with a version string) by sccvk, the compiler of the kernel (../../../host/OLDCC.md), those of WEGA by scc.
#
#   make                       build LIB1
#   make install PREFIX=dir    install below dir (default /)
#   make clean                 remove the objects and LIB1

SHELL = /bin/sh

SCCVK = sccvk
CC = scc
CFLAGS = -O
CAS = cas
PREFIX = /
IDIR = $(PREFIX)/usr/sys/sys

# the order of the members is the order of the shipped LIB1
OBJ = main.o trap.o sig.o iget.o prf.o slp.o subr.o rdwri.o fio.o malloc.o \
	alloc.o machdep.o nami.o pipe.o sysent.o sys3.o sys1.o sys4.o sys2.o \
	acct.o text.o ureg.o break.o lock.o mkseg.o debug.o timer.o

all: LIB1

# the headers of the shipped archive: arhdr.s, ../mkar.sh
LIB1: $(OBJ) arhdr.s ../mkar.sh
	$(CAS) -u -o arhdr.o arhdr.s
	sh ../mkar.sh LIB1 arhdr.o $(OBJ)

.c.o:
	$(SCCVK) $(CFLAGS) -c $<

# the modules of WEGA (no version string): the shipped scc
machdep.o: machdep.c
	$(CC) $(CFLAGS) -c machdep.c

main.o: main.c
	$(CC) $(CFLAGS) -c main.c

prf.o: prf.c
	$(CC) $(CFLAGS) -c prf.c

rdwri.o: rdwri.c
	$(CC) $(CFLAGS) -c rdwri.c

timer.o: timer.c
	$(CC) $(CFLAGS) -c timer.c

trap.o: trap.c
	$(CC) $(CFLAGS) -c trap.c

install: LIB1
	test -d $(PREFIX)/usr || mkdir $(PREFIX)/usr
	test -d $(PREFIX)/usr/sys || mkdir $(PREFIX)/usr/sys
	test -d $(IDIR) || mkdir $(IDIR)
	cp LIB1 $(IDIR)/LIB1

clean:
	rm -f $(OBJ) arhdr.o LIB1

.PHONY: all install clean

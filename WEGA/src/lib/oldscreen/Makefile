# oldscreen: libscreen-v1.a in .., the libscreen of vnews and vls (vnews.c, vls.c 1.2 07/26/82): the sources of ../libscreen
# (Library.SC 01/30/83, written from the shipped members) by v0 (ccv0) with the curses.h of ../oldcurses and the stdio.h of
# ../../head/oldv7. The shipped /usr/lib/libscreen.a is the later build by v1 (../libscreen). The order of the archive is
# the order of the members in vnews. Open (6 bytes): wsavescrn takes r4 for scrn->_y[i] in the copy of the window, the
# original r6 (no source form found).
#
#   make        ../libscreen-v1.a
#   make clean

CCV0 = ccv0
# the symbol order of the PLZ assembler (the old cas, -:a-H)
PLZ = -:a-H
AR = ar
SRC = ../libscreen
CFLAGS = -O -I../oldcurses -I../../head/oldv7 -I../../head
OBJS = io.o mesg.o mvcursor.o scrn.o

all: ../libscreen-v1.a

../libscreen-v1.a: $(OBJS)
	rm -f $@
	$(AR) r $@ $(OBJS)

$(OBJS): ../oldcurses/curses.h ../../head/screen.h

io.o: $(SRC)/io.c
	$(CCV0) $(PLZ) $(CFLAGS) -c $(SRC)/io.c
mesg.o: $(SRC)/mesg.c
	$(CCV0) $(PLZ) $(CFLAGS) -c $(SRC)/mesg.c
mvcursor.o: $(SRC)/mvcursor.c
	$(CCV0) $(PLZ) $(CFLAGS) -c $(SRC)/mvcursor.c
scrn.o: $(SRC)/scrn.c
	$(CCV0) $(PLZ) $(CFLAGS) -c $(SRC)/scrn.c

clean:
	rm -f ../libscreen-v1.a $(OBJS)

.PHONY: all clean

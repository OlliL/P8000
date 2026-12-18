# termv7.d: the nroff terminal driving tables of /usr/lib/termv7 (the V7 format), V7's sources (unix-history-archive
# V7/usr/src/cmd/troff/term; code.300 included by the tab300 tables): each table compiled alone and stripped, as V7's
# makefile (cc -c, strip): the file is an object without symbols (magic E711, the segment attribute DATA).
#
#   make install PREFIX=dir    install below dir/usr/lib/termv7 (mode 644)

SHELL = /bin/sh

CC = cc
STRIP = strip
PREFIX = /
TABS = tab300 tab300-12 tab300s tab300s-12 tab37 tab450 tab450-12 tab450-12-8 tab832 taba1 tablp tabtn300

all: $(TABS)

tab300: tab300.c code.300
	$(CC) -c tab300.c ; $(STRIP) tab300.o ; mv tab300.o tab300
tab300-12: tab300-12.c code.300
	$(CC) -c tab300-12.c ; $(STRIP) tab300-12.o ; mv tab300-12.o tab300-12
tab300s: tab300s.c code.300
	$(CC) -c tab300s.c ; $(STRIP) tab300s.o ; mv tab300s.o tab300s
tab300s-12: tab300s-12.c code.300
	$(CC) -c tab300s-12.c ; $(STRIP) tab300s-12.o ; mv tab300s-12.o tab300s-12
tab37: tab37.c
	$(CC) -c tab37.c ; $(STRIP) tab37.o ; mv tab37.o tab37
tab450: tab450.c code.300
	$(CC) -c tab450.c ; $(STRIP) tab450.o ; mv tab450.o tab450
tab450-12: tab450-12.c code.300
	$(CC) -c tab450-12.c ; $(STRIP) tab450-12.o ; mv tab450-12.o tab450-12
tab450-12-8: tab450-12-8.c code.300
	$(CC) -c tab450-12-8.c ; $(STRIP) tab450-12-8.o ; mv tab450-12-8.o tab450-12-8
tab832: tab832.c code.300
	$(CC) -c tab832.c ; $(STRIP) tab832.o ; mv tab832.o tab832
taba1: taba1.c code.300
	$(CC) -c taba1.c ; $(STRIP) taba1.o ; mv taba1.o taba1
tablp: tablp.c
	$(CC) -c tablp.c ; $(STRIP) tablp.o ; mv tablp.o tablp
tabtn300: tabtn300.c
	$(CC) -c tabtn300.c ; $(STRIP) tabtn300.o ; mv tabtn300.o tabtn300

install: all
	sh ../../../../mkdirs.sh $(PREFIX)/usr/lib/termv7
	for f in $(TABS) ; do cp $$f $(PREFIX)/usr/lib/termv7/$$f ; chmod 644 $(PREFIX)/usr/lib/termv7/$$f ; done

clean:
	rm -f $(TABS) tab300.o tab300-12.o tab300s.o tab300s-12.o tab37.o tab450.o tab450-12.o tab450-12-8.o tab832.o taba1.o tablp.o tabtn300.o

.PHONY: all install clean

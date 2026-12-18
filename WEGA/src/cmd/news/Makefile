# news: the program /usr/bin/news (news.c of System III with the WEGA changes, the shipped cc and libc.a) and the items of
# /usr/lib/news (items/: the files of the WEGA root; no source in System III, Plexus or 4.4BSD).
#
#   make                       build ./news
#   make install PREFIX=dir    install dir/usr/bin/news (755, stripped) and the items below dir/usr/lib/news (mode 664)
#   make clean

SHELL = /bin/sh

CC = cc
CAS = cas
LD = ld
CFLAGS = -O
PREFIX = /
STRIP = strip
LIBC = /lib/libc.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file is the one of the system (/lib/crt0.o), copied by the cp of the guest
# ($(RUN): the emulator; empty on WEGA itself)
CRT0MODE =

all: news

news: crt0.o news.o
	$(LD) -e start -o $@ crt0.o news.o $(LIBC)

crt0.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh news > $@

crt0.o: crt0.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0.s; fi

news.o: news.c
	$(CC) $(CFLAGS) -c news.c

install: news
	sh ../../mkdirs.sh $(PREFIX)/usr/bin $(PREFIX)/usr/lib/news
	cp news $(PREFIX)/usr/bin/news ; $(STRIP) $(PREFIX)/usr/bin/news ; chmod 755 $(PREFIX)/usr/bin/news
	for f in news wega ; do cp items/$$f $(PREFIX)/usr/lib/news/$$f ; chmod 664 $(PREFIX)/usr/lib/news/$$f ; done

clean:
	rm -f crt0.o news.o crt0.s news

.PHONY: all install clean

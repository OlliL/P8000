# spell: the spelling checker of System III (usr/src/cmd/spell), so far the data of /usr/dict: the hash tables of the word lists, made as
# System III's spell.mk makes them: spellin makes hlist from list, hlista from hlist and american + local, hlistb from hlist and
# british + local, hstop from stop (spellin is a program of the WEGA system that make runs itself: RUN is "wrun" under the emulator, empty
# on WEGA; the spellin built below, byte-identical with /usr/bin/spellin). The word lists are those of System III, changed until the tables of the WEGA root come out (the tables are bit sets, the
# model of the hash found the words in them):
#   list      24000 words: without "network" (hlistb of the WEGA root does not have it)
#   local     the 16 words of System III's local that both tables have, and Zilog and motwork (not in System III's lists)
#   american  System III's, plus 17 words of System III's local that only hlista has, "network", and the words of /usr/dict/words that no other
#             list has (the 5769 words of that file are all in hlista)
#   british   System III's
#   stop      System III's without the word "vis"
# The 123 other words of System III's local (words of Bell Laboratories: Aho, Amdahl, awk, AFIPS, ...) are not in the tables of the WEGA root.
# words and spellhist are copied (no source in System III builds them).
#
# spellprog: /usr/lib/spell (spell.c 1.1 07/23/82) from V7's spell.c (unix-history-archive V7/usr/src/cmd/spell), ccv0 with the old cas order (-:a-H),
# libc-v1.a (07/82), the old crt0.
#
#   make install PREFIX=dir    install below dir/usr/dict and dir/usr/lib/spell

SHELL = /bin/sh

CC = cc
CCV0 = ccv0
CAS = cas
LD = ld
STRIP = strip
CFLAGS = -O -I../../head/oldv7
# the symbols in the order of the PLZ assembler (the old cas -H, host/OLDCC.md D17); make shipped: empty
PLZ = -:a-H
LIBC = ../../lib/libc-v1.a
CRT = ../../lib/libc/nonseg/crt
# make shipped: CRT0MODE=1, the start-up file of the system (/lib/crt0.o), copied by the cp of the guest
CRT0MODE =
# make shipped: SPLIT=-i (separate I and D): the larger shipped libc leaves too little stack under the hash table
# (bss) of 52 KB, printf of -x ran into it (Memory fault)
SPLIT =
PREFIX = /

all: hlista hlistb hstop spellprog spellin spellout

spellprog: crt0.o spell.o $(LIBC)
	$(LD) $(SPLIT) -e start -o $@ crt0.o spell.o $(LIBC)

spell.o: spell.c spell.h
	$(CCV0) $(PLZ) $(CFLAGS) -c spell.c

crt0.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh spell > $@

crt0.o: crt0.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ crt0.s; fi

# spellin, spellout: /usr/bin/spellin, /usr/bin/spellout (07/82): System III's sources without the version strings
# notusedVER, notusedVRS (not in the originals) and with the WEGA sccsid, ccv0, libc-v1.a, the old crt0 of each
spellin: crt0-spellin.o spellin.o $(LIBC)
	$(LD) $(SPLIT) -e start -o $@ crt0-spellin.o spellin.o $(LIBC)
spellin.o: spellin.c spell.h
	$(CCV0) $(PLZ) $(CFLAGS) -c spellin.c
spellout: crt0-spout.o spellout.o $(LIBC)
	$(LD) $(SPLIT) -e start -o $@ crt0-spout.o spellout.o $(LIBC)
spellout.o: spellout.c spell.h
	$(CCV0) $(PLZ) $(CFLAGS) -c spellout.c
crt0-spellin.s crt0-spout.s: $(CRT)/crt0.s.in $(CRT)/crt0.list $(CRT)/mkcrt0.sh
	sh $(CRT)/mkcrt0.sh `echo $@ | sed -e 's/^crt0-//' -e 's/\.s$$//'` > $@
crt0-spellin.o crt0-spout.o: crt0-spellin.s crt0-spout.s
	if [ -n "$(CRT0MODE)" ]; then $(RUN) /bin/cp /lib/crt0.o $@; else $(CAS) -u -o $@ `echo $@ | sed -e 's/\.o$$/.s/'`; fi

hlist: spellin list
	$(RUN) ./spellin < list > hlist
hlista: hlist american local
	cat american local | $(RUN) ./spellin hlist > hlista
hlistb: hlist british local
	cat british local | $(RUN) ./spellin hlist > hlistb
hstop: spellin stop
	$(RUN) ./spellin < stop > hstop

install: all
	sh ../../mkdirs.sh $(PREFIX)/usr/dict
	for f in hlista hlistb hstop ; do cp $$f $(PREFIX)/usr/dict/$$f ; chmod 644 $(PREFIX)/usr/dict/$$f ; done
	cp words $(PREFIX)/usr/dict/words ; chmod 664 $(PREFIX)/usr/dict/words
	cp spellhist $(PREFIX)/usr/dict/spellhist ; chmod 666 $(PREFIX)/usr/dict/spellhist
	sh ../../mkdirs.sh $(PREFIX)/usr/lib
	rm -f $(PREFIX)/usr/lib/spell ; cp spellprog $(PREFIX)/usr/lib/spell ; $(STRIP) $(PREFIX)/usr/lib/spell ; chmod 751 $(PREFIX)/usr/lib/spell
	sh ../../mkdirs.sh $(PREFIX)/usr/bin
	for f in spellin spellout ; do cp $$f $(PREFIX)/usr/bin/$$f ; $(STRIP) $(PREFIX)/usr/bin/$$f ; chmod 751 $(PREFIX)/usr/bin/$$f ; done

# make shipped: LIBC=/lib/libc.a, the library of the guest
/lib/libc.a:

clean:
	rm -f spellin spellout spellin.o spellout.o crt0-spellin.s crt0-spellin.o crt0-spout.s crt0-spout.o hlist hlista hlistb hstop spellprog spell.o crt0.s crt0.o

.PHONY: all install clean

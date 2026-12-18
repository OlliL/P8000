# fonts.d: the troff width tables of /usr/lib/font, V7's sources (unix-history-archive V7/usr/src/cmd/troff/font): each
# table is compiled alone and linked with ld -i -s (V7's makefile: cc -c, strip; the file is an object without symbols, the
# header of the WEGA files is the one of ld -i: magic E711, the segment attribute CODE|DATA|BSS). ftFD, ftH, ftHI are copies
# of ftUD, ftG, ftGI (separate files in the WEGA root, not links). System III's tables give the same files except ftCW (System III:
# width 24 with other flags; WEGA has V7's constant width 25).
#
#   make install PREFIX=dir    install below dir/usr/lib/font (mode 644)

SHELL = /bin/sh

CC = cc
LD = ld
PREFIX = /
FONTS = ftB ftBC ftC ftCE ftCI ftCK ftCS ftCW ftG ftGI ftGM ftGR ftI ftL ftLI ftPA ftPB ftPI ftR ftS ftSB ftSI ftSM ftUD ftXM

all: $(FONTS)

ftB: ftB.c
	$(CC) -c ftB.c ; $(LD) -i -s -o ftB ftB.o ; rm -f ftB.o
ftBC: ftBC.c
	$(CC) -c ftBC.c ; $(LD) -i -s -o ftBC ftBC.o ; rm -f ftBC.o
ftC: ftC.c
	$(CC) -c ftC.c ; $(LD) -i -s -o ftC ftC.o ; rm -f ftC.o
ftCE: ftCE.c
	$(CC) -c ftCE.c ; $(LD) -i -s -o ftCE ftCE.o ; rm -f ftCE.o
ftCI: ftCI.c
	$(CC) -c ftCI.c ; $(LD) -i -s -o ftCI ftCI.o ; rm -f ftCI.o
ftCK: ftCK.c
	$(CC) -c ftCK.c ; $(LD) -i -s -o ftCK ftCK.o ; rm -f ftCK.o
ftCS: ftCS.c
	$(CC) -c ftCS.c ; $(LD) -i -s -o ftCS ftCS.o ; rm -f ftCS.o
ftCW: ftCW.c
	$(CC) -c ftCW.c ; $(LD) -i -s -o ftCW ftCW.o ; rm -f ftCW.o
ftG: ftG.c
	$(CC) -c ftG.c ; $(LD) -i -s -o ftG ftG.o ; rm -f ftG.o
ftGI: ftGI.c
	$(CC) -c ftGI.c ; $(LD) -i -s -o ftGI ftGI.o ; rm -f ftGI.o
ftGM: ftGM.c
	$(CC) -c ftGM.c ; $(LD) -i -s -o ftGM ftGM.o ; rm -f ftGM.o
ftGR: ftGR.c
	$(CC) -c ftGR.c ; $(LD) -i -s -o ftGR ftGR.o ; rm -f ftGR.o
ftI: ftI.c
	$(CC) -c ftI.c ; $(LD) -i -s -o ftI ftI.o ; rm -f ftI.o
ftL: ftL.c
	$(CC) -c ftL.c ; $(LD) -i -s -o ftL ftL.o ; rm -f ftL.o
ftLI: ftLI.c
	$(CC) -c ftLI.c ; $(LD) -i -s -o ftLI ftLI.o ; rm -f ftLI.o
ftPA: ftPA.c
	$(CC) -c ftPA.c ; $(LD) -i -s -o ftPA ftPA.o ; rm -f ftPA.o
ftPB: ftPB.c
	$(CC) -c ftPB.c ; $(LD) -i -s -o ftPB ftPB.o ; rm -f ftPB.o
ftPI: ftPI.c
	$(CC) -c ftPI.c ; $(LD) -i -s -o ftPI ftPI.o ; rm -f ftPI.o
ftR: ftR.c
	$(CC) -c ftR.c ; $(LD) -i -s -o ftR ftR.o ; rm -f ftR.o
ftS: ftS.c
	$(CC) -c ftS.c ; $(LD) -i -s -o ftS ftS.o ; rm -f ftS.o
ftSB: ftSB.c
	$(CC) -c ftSB.c ; $(LD) -i -s -o ftSB ftSB.o ; rm -f ftSB.o
ftSI: ftSI.c
	$(CC) -c ftSI.c ; $(LD) -i -s -o ftSI ftSI.o ; rm -f ftSI.o
ftSM: ftSM.c
	$(CC) -c ftSM.c ; $(LD) -i -s -o ftSM ftSM.o ; rm -f ftSM.o
ftUD: ftUD.c
	$(CC) -c ftUD.c ; $(LD) -i -s -o ftUD ftUD.o ; rm -f ftUD.o
ftXM: ftXM.c
	$(CC) -c ftXM.c ; $(LD) -i -s -o ftXM ftXM.o ; rm -f ftXM.o

install: all
	sh ../../../../mkdirs.sh $(PREFIX)/usr/lib/font
	for f in $(FONTS) ; do cp $$f $(PREFIX)/usr/lib/font/$$f ; chmod 644 $(PREFIX)/usr/lib/font/$$f ; done
	cp ftUD $(PREFIX)/usr/lib/font/ftFD ; chmod 644 $(PREFIX)/usr/lib/font/ftFD
	cp ftG $(PREFIX)/usr/lib/font/ftH ; chmod 644 $(PREFIX)/usr/lib/font/ftH
	cp ftGI $(PREFIX)/usr/lib/font/ftHI ; chmod 644 $(PREFIX)/usr/lib/font/ftHI

clean:
	rm -f $(FONTS) ftB.o ftBC.o ftC.o ftCE.o ftCI.o ftCK.o ftCS.o ftCW.o ftG.o ftGI.o ftGM.o ftGR.o ftI.o ftL.o ftLI.o ftPA.o ftPB.o ftPI.o ftR.o ftS.o ftSB.o ftSI.o ftSM.o ftUD.o ftXM.o

.PHONY: all install clean

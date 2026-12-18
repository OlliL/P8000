# cmd: WEGA system commands, in the V7 layout: a command with a single source
# file is a file here (ar.c, mv.c, size.c, ...); a command with several files, several versions or its own
# libc has its own subdirectory with its own Makefile (BOOT0, doscopy, pburn, standalone, dc, cc, cas,
# cc/cpp, cc/cparse, cc/codgen, cc/popt, ld, sld, verify, copydisk, format). Start-up variants of the commands live in
# ../lib/libc/nonseg/crt (crt0.s.in + crt0.list, made into crt0-<command>.s by mkcrt0.sh).
# cc/cc.c is the source of both drivers, cc and scc (scc is cc.c compiled with -DSCC).
#
#   make                       build everything (with the WEGA cc/scc/cas/as/ld/sld/gld/yacc)
#   make install PREFIX=dir    install below dir (default /)
#   make clean                 remove the objects and the programs

# The parts: the rules of the single-file commands stand in Make.1 ... Make.5. The make of WEGA has 64K for everything it reads, lines of at
# most 2500 characters (also with the macros filled in) and 100 targets on the left side: one file with all of them ends with "Memory fault".
# A new command goes into one of the parts (its name into PROGS there and into SIMPLE here), its crt0-NAME to the two lists at the end.
# make NAME or make NAME.o finds its part (.DEFAULT).

SHELL = /bin/sh

include Make.vars

PARTS = 1 2 3 4 5

PROGS = ar

# single-file commands, each with its own compiler and its own libc (byte-identical with the original)
SIMPLE=		mv rm rmdir write size strip ranlib sum pr cpio clist cat echo cmp chmod chgrp chown pwd kill sleep tail uname tee du env nohup gets sort touch grep nl su mkdir find mkstr test tr nice od df time date dd regcmp who diff newgrp passwd mail echo2 printenv whereis dog gpasswd egrep nm file stty ls login unlink link chroot clri devnm dcheck setmnt update cron umount wall mknod labelit ncheck mount getty mkfs init fsdb fsck icheck setlp kdb ttyconfig chmog datem UGETTY shut upkeep calprog makekey atrun diff3prog diffh reset line tabs cut xstr paste tty xargs getopt cal pcat code wc logname banner unpack mesg split hyphen pwck crypt checkeq expand col join comm cb checkcw fgrep id tsort uniq ptx pack man sdiff prof expr csplit timex cw ct cu deroff users daytime getNAME talk apropos whoami head look script strings quot at whatis grpck whois dfilter objhdr objdu objsu sprof flow bcheck

FILES=		getud putud bcmp bd dump dumpdir restor sync tar gld
CLEANFILES=	sync.o ar.o  getud.o  putud.o  bcmp.o  bd.o
SUBDIRS=	remote ps pstat csh sh adb doscopy BOOT0 pburn standalone verify copydisk format cc cas cc/cpp cc/cparse cc/codgen cc/popt cc/gopt dc ed make ld sld text sccs zsc cref spell lint ex me yacc more bc m4 error acct uucp tabset pub fse plz plz/cg plz/uimage plz/asm plz/sys units news queuer backend problems screen lex sed ctags awk comm.d zmenu

all: single subdirs

single:
	for p in $(PARTS) ; do $(MAKE) $(MAKEARGS) -f Make.$$p all || exit 1 ; done

.DEFAULT:
	@for p in $(PARTS) ; do if grep "^$@:" Make.$$p >/dev/null ; then $(MAKE) -f Make.$$p $@ ; exit ; fi ; done ; echo "no part makes $@" ; exit 1

# shipped: everything built with the shipped cc and scc and -DSHIPPED, which switches the sources to what the shipped libc and
# cc need (the old libc's readsym, sprintf value, swap_quad; the exit status of size); the headers of /usr/include (OLDV7
# empty), the start-up files of /lib (CRT0MODE: copied from /lib), the libraries of /lib and /usr/lib. /lib/libc.a,
# crt0.o, slibc.a, scrt0.o are meant to be those of `make shipped` in ../lib/libc (the shipped sources with the bugs of the
# original fixed, -DSHIPPED; checkall puts them over /lib with Z8K_OVERLAY). Without -DSHIPPED the bytes of the originals
# are rebuilt. The files of /lib are not made here: empty rules at the end of the parts.
SHIPFLAGS = -O -DSHIPPED
# LINTINC: the lint libraries from the headers of /usr/include.
# SHIP: -DSHIPPED for the rules that do not take CFLAGS (empty in the byte-identical build; a variable of the command
# line, so every sub-make has it)
SHIPCC = PLZ= OLDV7= NOOPT=-DSHIPPED SHIP=-DSHIPPED LINTINC= CCS=cc CRT0MODE=1 CC=cc CCV0=cc CCV0P=cc CCV1=cc CCV1R=cc CCV1P=cc CCV1L=cc CCV1J=cc CCVM=cc CCVQ=cc CCVZ=cc CFLAGS="$(SHIPFLAGS)" LIBC_V1=/lib/libc.a LIBC_V2=/lib/libc.a LIBC_V3=/lib/libc.a LIBC_V4=/lib/libc.a LIBC_V6=/lib/libc.a LIBC_V10=/lib/libc.a LIBC_V11=/lib/libc.a LIBC_V7=/lib/libc.a LIBC_V8=/lib/libc.a LIBC_V9=/lib/libc.a LIBC_V12=/lib/libc.a LIBC_V13=/lib/libc.a LIBC_V15=/lib/libc.a LIBC_V16=/lib/libc.a LIBPW=/usr/lib/libPW.a LIBPW_V1=/usr/lib/libPW.a TERMLIB=/usr/lib/libtermlib.a LIBCISAM=/usr/lib/libcisam.a SLIBC=/lib/slibc.a SCRT0=/lib/scrt0.o

shipped:
	for p in $(PARTS) ; do $(MAKE) $(MAKEARGS) -f Make.$$p all $(SHIPCC) LIBC=/lib/libc.a || exit 1 ; done
	for d in $(SUBDIRS) ; do \
		case $$d in \
		sld) X="SCC=scc LIBC=/lib/slibc.a" ;; \
		fse) X="CC=scc" ;; \
		more) X='CC=cc CFLAGS="$(SHIPFLAGS) -I." LIBC=/lib/libc.a TERMLIB=/usr/lib/libtermlib.a' ;; \
		ps) X="SCCVK=scc LIBC=/lib/slibc.a" ;; \
		pstat) X="SCC=scc SCCVK=scc LIBC=/lib/slibc.a" ;; \
		cc/gopt) X="SCC=scc SLD=sld LIBC=/lib/slibc.a" ;; \
		cas) X="SCC=scc SLIBC=/lib/slibc.a SCCFLAGS=\"$(SHIPFLAGS)\"" ;; \
		yacc) X="SCCV1=scc SLD=sld SLIBC=/lib/slibc.a SCCFLAGS=\"$(SHIPFLAGS)\"" ;; \
		cc/cpp|cc/cparse|cc/codgen|cc/popt|cc|dc|ed|bc|m4|comm.d|error|ld|sh|csh|units|sed|ctags) X="LIBC=/lib/libc.a" ;; \
		text) X="LIBC=/lib/libc.a LIBL=/lib/libl.a" ;; \
		spell) X="LIBC=/lib/libc.a SPLIT=-i" ;; \
		acct|problems) X="LIBC=/lib/libc.a" ;; \
		backend) X="LIBC_V17=/lib/libc.a" ;; \
		lex) X="LIBC=/lib/libc.a LIBY=/lib/liby.a" ;; \
		awk) X="LIBC=/lib/libc.a LIBM=/lib/libm.a" ;; \
		remote) X="LIBC_V14=" ;; \
		plz|plz/uimage|plz/sys) X="LIBC=/lib/libc.a" ;; \
		plz/asm) X="LIBC=/lib/libc.a BSS=0x7000" ;; \
		plz/cg) X="LIBC=/lib/libc.a BSS=0xaa00" ;; \
		zmenu) X="LIBC=/lib/libc.a LIBCURSES=/usr/lib/libcurses.a TERMLIB=/usr/lib/libtermlib.a" ;; \
		screen) X="LIBC=/lib/libc.a LIBSCREEN=/usr/lib/libscreen.a LIBCURSES=/usr/lib/libcurses.a TERMLIB=/usr/lib/libtermlib.a" ;; \
		ex) X="CCV0A=cc TERMLIB=/usr/lib/libtermlib.a LIBC_V18=/lib/libc.a" ;; \
		adb) X="LIBU=/usr/lib/libu8000.a" ;; \
		*) X="" ;; \
		esac ; \
		(cd $$d ; eval $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) all '$(SHIPCC)' $$X) || exit 1 ; \
	done

subdirs:
	for d in $(SUBDIRS); do (cd $$d ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) all) || exit 1 ; done

install: single
	for file in ar getud putud bcmp bd tar sync gld ; do cp $$file $(PREFIX)/bin/$$file ; done
	for file in chkdiff uuclear whodo ; do cp $$file.sh $(PREFIX)/bin/$$file ; chmod 755 $(PREFIX)/bin/$$file ; done
	for file in ar tar sync gld ; do $(STRIP) $(PREFIX)/bin/$$file ; done
	for file in dump dumpdir restor ; do cp $$file $(PREFIX)/etc/$$file ; $(STRIP) $(PREFIX)/etc/$$file ; done
	cp rm $(PREFIX)/bin/rm ; $(STRIP) $(PREFIX)/bin/rm
	cp rmdir $(PREFIX)/bin/rmdir ; $(STRIP) $(PREFIX)/bin/rmdir
	cp write $(PREFIX)/bin/write ; $(STRIP) $(PREFIX)/bin/write
	cp size $(PREFIX)/bin/size ; $(STRIP) $(PREFIX)/bin/size
	cp strip $(PREFIX)/usr/bin/strip ; $(STRIP) $(PREFIX)/usr/bin/strip
	cp ranlib $(PREFIX)/usr/bin/ranlib ; $(STRIP) $(PREFIX)/usr/bin/ranlib
	cp sum $(PREFIX)/bin/sum ; $(STRIP) $(PREFIX)/bin/sum
	cp test $(PREFIX)/bin/test ; $(STRIP) $(PREFIX)/bin/test
	cp gpasswd $(PREFIX)/bin/gpasswd ; $(STRIP) $(PREFIX)/bin/gpasswd
	cp dog $(PREFIX)/bin/dog ; $(STRIP) $(PREFIX)/bin/dog
	cp whereis $(PREFIX)/bin/whereis ; $(STRIP) $(PREFIX)/bin/whereis
	cp printenv $(PREFIX)/bin/printenv ; $(STRIP) $(PREFIX)/bin/printenv
	cp echo2 $(PREFIX)/bin/echo2 ; $(STRIP) $(PREFIX)/bin/echo2
	cp mail $(PREFIX)/bin/mail ; $(STRIP) $(PREFIX)/bin/mail ; rm -f $(PREFIX)/bin/rmail ; ln $(PREFIX)/bin/mail $(PREFIX)/bin/rmail
	cp passwd $(PREFIX)/bin/passwd ; $(STRIP) $(PREFIX)/bin/passwd
	cp newgrp $(PREFIX)/bin/newgrp ; $(STRIP) $(PREFIX)/bin/newgrp
	cp diff $(PREFIX)/bin/diff ; $(STRIP) $(PREFIX)/bin/diff
	cp who $(PREFIX)/bin/who ; $(STRIP) $(PREFIX)/bin/who
	cp regcmp $(PREFIX)/bin/regcmp ; $(STRIP) $(PREFIX)/bin/regcmp
	cp dd $(PREFIX)/bin/dd ; $(STRIP) $(PREFIX)/bin/dd
	cp date $(PREFIX)/bin/date ; $(STRIP) $(PREFIX)/bin/date
	cp time $(PREFIX)/bin/time ; $(STRIP) $(PREFIX)/bin/time
	cp df $(PREFIX)/bin/df ; $(STRIP) $(PREFIX)/bin/df
	cp od $(PREFIX)/bin/od ; $(STRIP) $(PREFIX)/bin/od ; rm -f $(PREFIX)/bin/hd ; ln $(PREFIX)/bin/od $(PREFIX)/bin/hd
	cp nice $(PREFIX)/bin/nice ; $(STRIP) $(PREFIX)/bin/nice
	cp tr $(PREFIX)/bin/tr ; $(STRIP) $(PREFIX)/bin/tr
	cp pr $(PREFIX)/bin/pr ; $(STRIP) $(PREFIX)/bin/pr
	cp cpio $(PREFIX)/usr/bin/cpio ; $(STRIP) $(PREFIX)/usr/bin/cpio
	sh ../mkdirs.sh $(PREFIX)/lib
	cp clist $(PREFIX)/lib/clist ; $(STRIP) $(PREFIX)/lib/clist
	cp mv $(PREFIX)/bin/mv ; $(STRIP) $(PREFIX)/bin/mv
	cp cat $(PREFIX)/bin/cat ; $(STRIP) $(PREFIX)/bin/cat
	cp echo $(PREFIX)/bin/echo ; $(STRIP) $(PREFIX)/bin/echo
	cp cmp $(PREFIX)/bin/cmp ; $(STRIP) $(PREFIX)/bin/cmp
	cp chmod $(PREFIX)/bin/chmod ; $(STRIP) $(PREFIX)/bin/chmod
	cp chgrp $(PREFIX)/bin/chgrp ; $(STRIP) $(PREFIX)/bin/chgrp
	cp chown $(PREFIX)/bin/chown ; $(STRIP) $(PREFIX)/bin/chown
	cp pwd $(PREFIX)/bin/pwd ; $(STRIP) $(PREFIX)/bin/pwd
	cp kill $(PREFIX)/bin/kill ; $(STRIP) $(PREFIX)/bin/kill
	cp sleep $(PREFIX)/bin/sleep ; $(STRIP) $(PREFIX)/bin/sleep
	cp tail $(PREFIX)/bin/tail ; $(STRIP) $(PREFIX)/bin/tail
	cp uname $(PREFIX)/bin/uname ; $(STRIP) $(PREFIX)/bin/uname
	cp tee $(PREFIX)/bin/tee ; $(STRIP) $(PREFIX)/bin/tee
	cp du $(PREFIX)/bin/du ; $(STRIP) $(PREFIX)/bin/du
	cp env $(PREFIX)/bin/env ; $(STRIP) $(PREFIX)/bin/env
	cp nohup $(PREFIX)/bin/nohup ; $(STRIP) $(PREFIX)/bin/nohup
	cp gets $(PREFIX)/bin/gets ; $(STRIP) $(PREFIX)/bin/gets
	cp sort $(PREFIX)/bin/sort ; $(STRIP) $(PREFIX)/bin/sort
	cp touch $(PREFIX)/bin/touch ; $(STRIP) $(PREFIX)/bin/touch
	cp grep $(PREFIX)/bin/grep ; $(STRIP) $(PREFIX)/bin/grep
	cp egrep $(PREFIX)/bin/egrep ; $(STRIP) $(PREFIX)/bin/egrep
	cp nm $(PREFIX)/bin/nm ; $(STRIP) $(PREFIX)/bin/nm
	cp file $(PREFIX)/bin/file ; $(STRIP) $(PREFIX)/bin/file
	cp stty $(PREFIX)/bin/stty ; $(STRIP) $(PREFIX)/bin/stty
	cp ls $(PREFIX)/bin/ls ; $(STRIP) $(PREFIX)/bin/ls
	cp login $(PREFIX)/bin/login ; $(STRIP) $(PREFIX)/bin/login ; rm -f $(PREFIX)/etc/login ; ln $(PREFIX)/bin/login $(PREFIX)/etc/login
	cp nl $(PREFIX)/bin/nl ; $(STRIP) $(PREFIX)/bin/nl
	cp su $(PREFIX)/bin/su ; $(STRIP) $(PREFIX)/bin/su ; chmod 4751 $(PREFIX)/bin/su
	cp mkdir $(PREFIX)/bin/mkdir ; $(STRIP) $(PREFIX)/bin/mkdir ; chmod 4751 $(PREFIX)/bin/mkdir
	cp find $(PREFIX)/bin/find ; $(STRIP) $(PREFIX)/bin/find
	cp mkstr $(PREFIX)/usr/bin/mkstr ; $(STRIP) $(PREFIX)/usr/bin/mkstr
	rm -f $(PREFIX)/bin/cp $(PREFIX)/bin/ln
	ln $(PREFIX)/bin/mv $(PREFIX)/bin/cp
	ln $(PREFIX)/bin/mv $(PREFIX)/bin/ln
	# the programs of /etc
	cp unlink $(PREFIX)/etc/unlink ; $(STRIP) $(PREFIX)/etc/unlink ; chmod  700 $(PREFIX)/etc/unlink
	cp link $(PREFIX)/etc/link     ; $(STRIP) $(PREFIX)/etc/link   ; chmod  700 $(PREFIX)/etc/link
	cp chroot $(PREFIX)/etc/chroot ; $(STRIP) $(PREFIX)/etc/chroot ; chmod  700 $(PREFIX)/etc/chroot
	cp clri $(PREFIX)/etc/clri     ; $(STRIP) $(PREFIX)/etc/clri   ; chmod 4750 $(PREFIX)/etc/clri
	cp devnm $(PREFIX)/etc/devnm   ; $(STRIP) $(PREFIX)/etc/devnm  ; chmod  750 $(PREFIX)/etc/devnm
	cp dcheck $(PREFIX)/etc/dcheck ; $(STRIP) $(PREFIX)/etc/dcheck ; chmod 4750 $(PREFIX)/etc/dcheck
	cp setmnt $(PREFIX)/etc/setmnt ; $(STRIP) $(PREFIX)/etc/setmnt ; chmod  700 $(PREFIX)/etc/setmnt
	cp update $(PREFIX)/etc/update ; $(STRIP) $(PREFIX)/etc/update ; chmod  700 $(PREFIX)/etc/update
	cp cron $(PREFIX)/etc/cron ; $(STRIP) $(PREFIX)/etc/cron ; chmod  700 $(PREFIX)/etc/cron
	cp umount $(PREFIX)/etc/umount ; $(STRIP) $(PREFIX)/etc/umount ; chmod 4750 $(PREFIX)/etc/umount
	cp wall $(PREFIX)/etc/wall ; $(STRIP) $(PREFIX)/etc/wall ; chmod 4750 $(PREFIX)/etc/wall
	cp mknod $(PREFIX)/etc/mknod ; $(STRIP) $(PREFIX)/etc/mknod ; chmod 4751 $(PREFIX)/etc/mknod
	cp labelit $(PREFIX)/etc/labelit ; $(STRIP) $(PREFIX)/etc/labelit ; chmod 4750 $(PREFIX)/etc/labelit
	cp ncheck $(PREFIX)/etc/ncheck ; $(STRIP) $(PREFIX)/etc/ncheck ; chmod 4750 $(PREFIX)/etc/ncheck
	cp mount $(PREFIX)/etc/mount ; $(STRIP) $(PREFIX)/etc/mount ; chmod 4750 $(PREFIX)/etc/mount
	cp getty $(PREFIX)/etc/getty ; $(STRIP) $(PREFIX)/etc/getty ; chmod 700 $(PREFIX)/etc/getty
	cp mkfs $(PREFIX)/etc/mkfs ; $(STRIP) $(PREFIX)/etc/mkfs ; chmod 700 $(PREFIX)/etc/mkfs
	cp init $(PREFIX)/etc/init ; $(STRIP) $(PREFIX)/etc/init ; chmod 700 $(PREFIX)/etc/init
	cp fsdb $(PREFIX)/etc/fsdb ; $(STRIP) $(PREFIX)/etc/fsdb ; chmod 700 $(PREFIX)/etc/fsdb
	cp fsck $(PREFIX)/etc/fsck ; $(STRIP) $(PREFIX)/etc/fsck ; chmod 4750 $(PREFIX)/etc/fsck
	cp icheck $(PREFIX)/etc/icheck ; $(STRIP) $(PREFIX)/etc/icheck ; chmod 4750 $(PREFIX)/etc/icheck
	cp setlp $(PREFIX)/etc/setlp ; $(STRIP) $(PREFIX)/etc/setlp ; chmod 700 $(PREFIX)/etc/setlp
	cp kdb $(PREFIX)/etc/kdb ; $(STRIP) $(PREFIX)/etc/kdb ; chmod 700 $(PREFIX)/etc/kdb
	cp ttyconfig $(PREFIX)/etc/ttyconfig ; $(STRIP) $(PREFIX)/etc/ttyconfig ; chmod 700 $(PREFIX)/etc/ttyconfig
	cp chmog $(PREFIX)/etc/chmog ; $(STRIP) $(PREFIX)/etc/chmog ; chmod 4750 $(PREFIX)/etc/chmog
	rm -f $(PREFIX)/etc/chog ; ln $(PREFIX)/etc/chmog $(PREFIX)/etc/chog
	cp datem $(PREFIX)/etc/datem ; $(STRIP) $(PREFIX)/etc/datem ; chmod 700 $(PREFIX)/etc/datem
	cp shut $(PREFIX)/etc/shut ; $(STRIP) $(PREFIX)/etc/shut ; chmod 700 $(PREFIX)/etc/shut
	cp upkeep $(PREFIX)/etc/upkeep ; $(STRIP) $(PREFIX)/etc/upkeep ; chmod 4750 $(PREFIX)/etc/upkeep
	rm -f $(PREFIX)/etc/INIT ; ln $(PREFIX)/etc/init $(PREFIX)/etc/INIT
	rm -f $(PREFIX)/etc/GETTY ; ln $(PREFIX)/etc/getty $(PREFIX)/etc/GETTY
	cp UGETTY $(PREFIX)/etc/UGETTY ; $(STRIP) $(PREFIX)/etc/UGETTY ; chmod 700 $(PREFIX)/etc/UGETTY
	# the scripts of /etc (NAME.sh, as in System III), with the modes of the originals; mfs=umfs and makelost+found=mlf are links
	cp adduser.sh $(PREFIX)/etc/adduser ; chmod 700 $(PREFIX)/etc/adduser
	cp down.sh $(PREFIX)/etc/down ; chmod 700 $(PREFIX)/etc/down
	cp halt.sh $(PREFIX)/etc/halt ; chmod 700 $(PREFIX)/etc/halt
	cp install.sh $(PREFIX)/etc/install ; chmod 750 $(PREFIX)/etc/install
	cp killall.sh $(PREFIX)/etc/killall ; chmod 744 $(PREFIX)/etc/killall
	cp mlf.sh $(PREFIX)/etc/makelost+found ; chmod 700 $(PREFIX)/etc/makelost+found
	cp makewhatis.sh $(PREFIX)/etc/makewhatis ; chmod 700 $(PREFIX)/etc/makewhatis
	cp man.dbmgr.sh $(PREFIX)/etc/man.dbmgr ; chmod 700 $(PREFIX)/etc/man.dbmgr
	cp mfs.sh $(PREFIX)/etc/mfs ; chmod 750 $(PREFIX)/etc/mfs
	cp mvdir.sh $(PREFIX)/etc/mvdir ; chmod 700 $(PREFIX)/etc/mvdir
	cp new.install.sh $(PREFIX)/etc/new.install ; chmod 700 $(PREFIX)/etc/new.install
	cp rmuser.sh $(PREFIX)/etc/rmuser ; chmod 700 $(PREFIX)/etc/rmuser
	cp sysgen.sh $(PREFIX)/etc/sysgen ; chmod 751 $(PREFIX)/etc/sysgen
	cp UGETT1.sh $(PREFIX)/etc/UGETT1 ; chmod 700 $(PREFIX)/etc/UGETT1
	sh ../mkdirs.sh $(PREFIX)/usr/bin
	cp basename.sh $(PREFIX)/usr/bin/basename ; chmod 755 $(PREFIX)/usr/bin/basename
	cp calendar.sh $(PREFIX)/usr/bin/calendar ; chmod 755 $(PREFIX)/usr/bin/calendar
	cp cxref.sh $(PREFIX)/usr/bin/cxref ; chmod 755 $(PREFIX)/usr/bin/cxref
	cp diff3.sh $(PREFIX)/usr/bin/diff3 ; chmod 755 $(PREFIX)/usr/bin/diff3
	cp diffmk.sh $(PREFIX)/usr/bin/diffmk ; chmod 755 $(PREFIX)/usr/bin/diffmk
	cp dircmp.sh $(PREFIX)/usr/bin/dircmp ; chmod 755 $(PREFIX)/usr/bin/dircmp
	cp dirname.sh $(PREFIX)/usr/bin/dirname ; chmod 755 $(PREFIX)/usr/bin/dirname
	cp false.sh $(PREFIX)/usr/bin/false ; chmod 755 $(PREFIX)/usr/bin/false
	cp lint.sh $(PREFIX)/usr/bin/lint ; chmod 755 $(PREFIX)/usr/bin/lint
	cp lorder.sh $(PREFIX)/usr/bin/lorder ; chmod 755 $(PREFIX)/usr/bin/lorder
	cp mm.sh $(PREFIX)/usr/bin/mm ; chmod 755 $(PREFIX)/usr/bin/mm
	cp mmt.sh $(PREFIX)/usr/bin/mmt ; chmod 755 $(PREFIX)/usr/bin/mmt
	cp spell.sh $(PREFIX)/usr/bin/spell ; chmod 755 $(PREFIX)/usr/bin/spell
	cp strprint.sh $(PREFIX)/usr/bin/strprint ; chmod 755 $(PREFIX)/usr/bin/strprint
	cp true.sh $(PREFIX)/usr/bin/true ; chmod 755 $(PREFIX)/usr/bin/true
	rm -f $(PREFIX)/usr/bin/mvt
	ln $(PREFIX)/usr/bin/mmt $(PREFIX)/usr/bin/mvt
	sh ../mkdirs.sh $(PREFIX)/usr/lib
	cp crontab.sh $(PREFIX)/usr/lib/crontab ; chmod 644 $(PREFIX)/usr/lib/crontab
	cp calprog $(PREFIX)/usr/lib/calprog ; $(STRIP) $(PREFIX)/usr/lib/calprog ; chmod 751 $(PREFIX)/usr/lib/calprog
	cp makekey $(PREFIX)/usr/lib/makekey ; $(STRIP) $(PREFIX)/usr/lib/makekey ; chmod 751 $(PREFIX)/usr/lib/makekey
	cp atrun $(PREFIX)/usr/lib/atrun ; $(STRIP) $(PREFIX)/usr/lib/atrun ; chmod 4751 $(PREFIX)/usr/lib/atrun
	cp diff3prog $(PREFIX)/usr/lib/diff3prog ; $(STRIP) $(PREFIX)/usr/lib/diff3prog ; chmod 751 $(PREFIX)/usr/lib/diff3prog
	cp diffh $(PREFIX)/usr/lib/diffh ; $(STRIP) $(PREFIX)/usr/lib/diffh ; chmod 751 $(PREFIX)/usr/lib/diffh
	rm -f $(PREFIX)/etc/umfs $(PREFIX)/etc/mlf
	ln $(PREFIX)/etc/mfs $(PREFIX)/etc/umfs
	ln $(PREFIX)/etc/makelost+found $(PREFIX)/etc/mlf
	for d in $(SUBDIRS) ; do (cd $$d ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) install PREFIX=$(PREFIX)) || exit 1 ; done

	# Stuff which goes into /usr/bin
	cp reset $(PREFIX)/usr/bin/reset ; $(STRIP) $(PREFIX)/usr/bin/reset ; chmod 751 $(PREFIX)/usr/bin/reset
	cp line $(PREFIX)/usr/bin/line ; $(STRIP) $(PREFIX)/usr/bin/line ; chmod 751 $(PREFIX)/usr/bin/line
	cp tabs $(PREFIX)/usr/bin/tabs ; $(STRIP) $(PREFIX)/usr/bin/tabs ; chmod 751 $(PREFIX)/usr/bin/tabs
	cp cut $(PREFIX)/usr/bin/cut ; $(STRIP) $(PREFIX)/usr/bin/cut ; chmod 751 $(PREFIX)/usr/bin/cut
	cp xstr $(PREFIX)/usr/bin/xstr ; $(STRIP) $(PREFIX)/usr/bin/xstr ; chmod 751 $(PREFIX)/usr/bin/xstr
	cp paste $(PREFIX)/usr/bin/paste ; $(STRIP) $(PREFIX)/usr/bin/paste ; chmod 751 $(PREFIX)/usr/bin/paste
	cp tty $(PREFIX)/usr/bin/tty ; $(STRIP) $(PREFIX)/usr/bin/tty ; chmod 751 $(PREFIX)/usr/bin/tty
	cp xargs $(PREFIX)/usr/bin/xargs ; $(STRIP) $(PREFIX)/usr/bin/xargs ; chmod 751 $(PREFIX)/usr/bin/xargs
	cp getopt $(PREFIX)/usr/bin/getopt ; $(STRIP) $(PREFIX)/usr/bin/getopt ; chmod 755 $(PREFIX)/usr/bin/getopt
	cp cal $(PREFIX)/usr/bin/cal ; $(STRIP) $(PREFIX)/usr/bin/cal ; chmod 751 $(PREFIX)/usr/bin/cal
	cp pcat $(PREFIX)/usr/bin/pcat ; $(STRIP) $(PREFIX)/usr/bin/pcat ; chmod 751 $(PREFIX)/usr/bin/pcat
	cp code $(PREFIX)/usr/bin/code ; $(STRIP) $(PREFIX)/usr/bin/code ; chmod 751 $(PREFIX)/usr/bin/code
	cp wc $(PREFIX)/usr/bin/wc ; $(STRIP) $(PREFIX)/usr/bin/wc ; chmod 751 $(PREFIX)/usr/bin/wc
	cp logname $(PREFIX)/usr/bin/logname ; $(STRIP) $(PREFIX)/usr/bin/logname ; chmod 751 $(PREFIX)/usr/bin/logname
	cp banner $(PREFIX)/usr/bin/banner ; $(STRIP) $(PREFIX)/usr/bin/banner ; chmod 751 $(PREFIX)/usr/bin/banner
	cp unpack $(PREFIX)/usr/bin/unpack ; $(STRIP) $(PREFIX)/usr/bin/unpack ; chmod 751 $(PREFIX)/usr/bin/unpack
	cp mesg $(PREFIX)/usr/bin/mesg ; $(STRIP) $(PREFIX)/usr/bin/mesg ; chmod 751 $(PREFIX)/usr/bin/mesg
	cp split $(PREFIX)/usr/bin/split ; $(STRIP) $(PREFIX)/usr/bin/split ; chmod 751 $(PREFIX)/usr/bin/split
	cp hyphen $(PREFIX)/usr/bin/hyphen ; $(STRIP) $(PREFIX)/usr/bin/hyphen ; chmod 751 $(PREFIX)/usr/bin/hyphen
	cp pwck $(PREFIX)/usr/bin/pwck ; $(STRIP) $(PREFIX)/usr/bin/pwck ; chmod 751 $(PREFIX)/usr/bin/pwck
	cp crypt $(PREFIX)/usr/bin/crypt ; $(STRIP) $(PREFIX)/usr/bin/crypt ; chmod 751 $(PREFIX)/usr/bin/crypt
	cp checkeq $(PREFIX)/usr/bin/checkeq ; $(STRIP) $(PREFIX)/usr/bin/checkeq ; chmod 751 $(PREFIX)/usr/bin/checkeq
	cp expand $(PREFIX)/usr/bin/expand ; $(STRIP) $(PREFIX)/usr/bin/expand ; chmod 751 $(PREFIX)/usr/bin/expand
	cp col $(PREFIX)/usr/bin/col ; $(STRIP) $(PREFIX)/usr/bin/col ; chmod 751 $(PREFIX)/usr/bin/col
	cp join $(PREFIX)/usr/bin/join ; $(STRIP) $(PREFIX)/usr/bin/join ; chmod 751 $(PREFIX)/usr/bin/join
	cp comm $(PREFIX)/usr/bin/comm ; $(STRIP) $(PREFIX)/usr/bin/comm ; chmod 751 $(PREFIX)/usr/bin/comm
	cp cb $(PREFIX)/usr/bin/cb ; $(STRIP) $(PREFIX)/usr/bin/cb ; chmod 751 $(PREFIX)/usr/bin/cb
	cp checkcw $(PREFIX)/usr/bin/checkcw ; $(STRIP) $(PREFIX)/usr/bin/checkcw ; chmod 751 $(PREFIX)/usr/bin/checkcw
	cp fgrep $(PREFIX)/usr/bin/fgrep ; $(STRIP) $(PREFIX)/usr/bin/fgrep ; chmod 751 $(PREFIX)/usr/bin/fgrep
	cp id $(PREFIX)/usr/bin/id ; $(STRIP) $(PREFIX)/usr/bin/id ; chmod 751 $(PREFIX)/usr/bin/id
	cp tsort $(PREFIX)/usr/bin/tsort ; $(STRIP) $(PREFIX)/usr/bin/tsort ; chmod 751 $(PREFIX)/usr/bin/tsort
	cp uniq $(PREFIX)/usr/bin/uniq ; $(STRIP) $(PREFIX)/usr/bin/uniq ; chmod 751 $(PREFIX)/usr/bin/uniq
	cp ptx $(PREFIX)/usr/bin/ptx ; $(STRIP) $(PREFIX)/usr/bin/ptx ; chmod 751 $(PREFIX)/usr/bin/ptx
	cp pack $(PREFIX)/usr/bin/pack ; $(STRIP) $(PREFIX)/usr/bin/pack ; chmod 751 $(PREFIX)/usr/bin/pack
	cp man $(PREFIX)/usr/bin/man ; $(STRIP) $(PREFIX)/usr/bin/man ; chmod 751 $(PREFIX)/usr/bin/man
	cp sdiff $(PREFIX)/usr/bin/sdiff ; $(STRIP) $(PREFIX)/usr/bin/sdiff ; chmod 751 $(PREFIX)/usr/bin/sdiff
	cp prof $(PREFIX)/usr/bin/prof ; $(STRIP) $(PREFIX)/usr/bin/prof ; chmod 751 $(PREFIX)/usr/bin/prof
	cp expr $(PREFIX)/usr/bin/expr ; $(STRIP) $(PREFIX)/usr/bin/expr ; chmod 751 $(PREFIX)/usr/bin/expr
	cp csplit $(PREFIX)/usr/bin/csplit ; $(STRIP) $(PREFIX)/usr/bin/csplit ; chmod 751 $(PREFIX)/usr/bin/csplit
	cp timex $(PREFIX)/usr/bin/timex ; $(STRIP) $(PREFIX)/usr/bin/timex ; chmod 751 $(PREFIX)/usr/bin/timex
	cp cw $(PREFIX)/usr/bin/cw ; $(STRIP) $(PREFIX)/usr/bin/cw ; chmod 751 $(PREFIX)/usr/bin/cw
	cp ct $(PREFIX)/usr/bin/ct ; $(STRIP) $(PREFIX)/usr/bin/ct ; chmod 4751 $(PREFIX)/usr/bin/ct
	cp cu $(PREFIX)/usr/bin/cu ; $(STRIP) $(PREFIX)/usr/bin/cu ; chmod 751 $(PREFIX)/usr/bin/cu
	cp deroff $(PREFIX)/usr/bin/deroff ; $(STRIP) $(PREFIX)/usr/bin/deroff ; chmod 751 $(PREFIX)/usr/bin/deroff
	cp users $(PREFIX)/usr/bin/users ; $(STRIP) $(PREFIX)/usr/bin/users ; chmod 751 $(PREFIX)/usr/bin/users
	cp daytime $(PREFIX)/usr/bin/daytime ; $(STRIP) $(PREFIX)/usr/bin/daytime ; chmod 751 $(PREFIX)/usr/bin/daytime
	cp getNAME $(PREFIX)/usr/bin/getNAME ; $(STRIP) $(PREFIX)/usr/bin/getNAME ; chmod 751 $(PREFIX)/usr/bin/getNAME
	cp talk $(PREFIX)/usr/bin/talk ; $(STRIP) $(PREFIX)/usr/bin/talk ; chmod 751 $(PREFIX)/usr/bin/talk
	cp apropos $(PREFIX)/usr/bin/apropos ; $(STRIP) $(PREFIX)/usr/bin/apropos ; chmod 751 $(PREFIX)/usr/bin/apropos
	cp whoami $(PREFIX)/usr/bin/whoami ; $(STRIP) $(PREFIX)/usr/bin/whoami ; chmod 751 $(PREFIX)/usr/bin/whoami
	cp head $(PREFIX)/usr/bin/head ; $(STRIP) $(PREFIX)/usr/bin/head ; chmod 751 $(PREFIX)/usr/bin/head
	cp look $(PREFIX)/usr/bin/look ; $(STRIP) $(PREFIX)/usr/bin/look ; chmod 751 $(PREFIX)/usr/bin/look
	cp script $(PREFIX)/usr/bin/script ; $(STRIP) $(PREFIX)/usr/bin/script ; chmod 751 $(PREFIX)/usr/bin/script
	cp strings $(PREFIX)/usr/bin/strings ; $(STRIP) $(PREFIX)/usr/bin/strings ; chmod 751 $(PREFIX)/usr/bin/strings
	cp quot $(PREFIX)/usr/bin/quot ; $(STRIP) $(PREFIX)/usr/bin/quot ; chmod 4751 $(PREFIX)/usr/bin/quot
	cp at $(PREFIX)/usr/bin/at ; $(STRIP) $(PREFIX)/usr/bin/at ; chmod 751 $(PREFIX)/usr/bin/at
	cp whatis $(PREFIX)/usr/bin/whatis ; $(STRIP) $(PREFIX)/usr/bin/whatis ; chmod 751 $(PREFIX)/usr/bin/whatis
	cp grpck $(PREFIX)/usr/bin/grpck ; $(STRIP) $(PREFIX)/usr/bin/grpck ; chmod 751 $(PREFIX)/usr/bin/grpck
	cp whois $(PREFIX)/usr/bin/whois ; $(STRIP) $(PREFIX)/usr/bin/whois ; chmod 4751 $(PREFIX)/usr/bin/whois
	cp dfilter $(PREFIX)/usr/bin/dfilter ; chmod 751 $(PREFIX)/usr/bin/dfilter
	cp objhdr $(PREFIX)/usr/bin/objhdr ; $(STRIP) $(PREFIX)/usr/bin/objhdr ; chmod 751 $(PREFIX)/usr/bin/objhdr
	cp objdu $(PREFIX)/usr/bin/objdu ; $(STRIP) $(PREFIX)/usr/bin/objdu ; chmod 751 $(PREFIX)/usr/bin/objdu
	cp objsu $(PREFIX)/usr/bin/objsu ; $(STRIP) $(PREFIX)/usr/bin/objsu ; chmod 751 $(PREFIX)/usr/bin/objsu
	cp sprof $(PREFIX)/usr/bin/sprof ; $(STRIP) $(PREFIX)/usr/bin/sprof ; chmod 751 $(PREFIX)/usr/bin/sprof
	cp flow $(PREFIX)/usr/bin/flow ; $(STRIP) $(PREFIX)/usr/bin/flow ; chmod 751 $(PREFIX)/usr/bin/flow
	cp bcheck $(PREFIX)/usr/bin/bcheck ; $(STRIP) $(PREFIX)/usr/bin/bcheck ; chmod 751 $(PREFIX)/usr/bin/bcheck

clean:
	rm -f $(PROGS) $(FILES) $(CLEANFILES)
	for f in $(SIMPLE) ; do rm -f $$f ; done
	rm -f gld.o egrep.o egrep.c expr.c nm.o file.o stty.o ls.o login.o ttytype.o
	rm -f mv.o rm.o rmdir.o write.o size.o strip.o ranlib.o sum.o pr.o cpio.o clist.o cat.o echo.o cmp.o chmod.o chgrp.o chown.o pwd.o kill.o sleep.o tail.o uname.o tee.o du.o env.o nohup.o gets.o sort.o touch.o grep.o nl.o su.o mkdir.o find.o mkstr.o unlink.o link.o chroot.o clri.o devnm.o dcheck.o setmnt.o update.o cron.o umount.o wall.o mknod.o labelit.o ncheck.o mount.o getty.o gttytype.o mkfs.o init.o fsdb.o fsck.o icheck.o setlp.o kdb.o ttyconfig.o chmog.o datem.o ugetty.o shut.o upkeep.o calprog.o makekey.o atrun.o diff3prog.o diffh.o reset.o line.o tabs.o cut.o xstr.o paste.o tty.o xargs.o getopt.o cal.o pcat.o code.o wc.o logname.o banner.o unpack.o mesg.o split.o hyphen.o pwck.o crypt.o checkeq.o expand.o col.o join.o comm.o cb.o checkcw.o fgrep.o id.o tsort.o uniq.o ptx.o pack.o man.o sdiff.o prof.o expr.o csplit.o timex.o cw.o ct.o cu.o deroff.o users.o daytime.o getNAME.o talk.o apropos.o whoami.o head.o look.o script.o strings.o quot.o at.o whatis.o grpck.o whois.o objhdr.o objdu.o objsu.o sprof.o flow.o
	rm -f crt0-*.o
	rm -f crt0-*.s
	for d in $(SUBDIRS) ; do (cd $$d ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) clean) ; done

.PHONY: all single shipped subdirs clean install

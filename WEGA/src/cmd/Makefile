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

# single-file commands, each with its own compiler and its own libc (byte-identical with the original)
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
	sh ../mkdirs.sh $(PREFIX)/bin

	cp chkdiff.sh $(PREFIX)/bin/chkdiff ; chmod 755 $(PREFIX)/bin/chkdiff
	cp uuclear.sh $(PREFIX)/bin/uuclear ; chmod 755 $(PREFIX)/bin/uuclear
	cp whodo.sh   $(PREFIX)/bin/whodo   ; chmod 755 $(PREFIX)/bin/whodo

	cp bcmp  $(PREFIX)/bin/bcmp
	cp bd    $(PREFIX)/bin/bd
	cp getud $(PREFIX)/bin/getud
	cp putud $(PREFIX)/bin/putud

	cp ar       $(PREFIX)/bin/ar       ; $(STRIP) $(PREFIX)/bin/ar
	cp cat      $(PREFIX)/bin/cat      ; $(STRIP) $(PREFIX)/bin/cat
	cp chgrp    $(PREFIX)/bin/chgrp    ; $(STRIP) $(PREFIX)/bin/chgrp
	cp chmod    $(PREFIX)/bin/chmod    ; $(STRIP) $(PREFIX)/bin/chmod
	cp chown    $(PREFIX)/bin/chown    ; $(STRIP) $(PREFIX)/bin/chown
	cp cmp      $(PREFIX)/bin/cmp      ; $(STRIP) $(PREFIX)/bin/cmp
	cp date     $(PREFIX)/bin/date     ; $(STRIP) $(PREFIX)/bin/date
	cp dd       $(PREFIX)/bin/dd       ; $(STRIP) $(PREFIX)/bin/dd
	cp df       $(PREFIX)/bin/df       ; $(STRIP) $(PREFIX)/bin/df
	cp diff     $(PREFIX)/bin/diff     ; $(STRIP) $(PREFIX)/bin/diff
	cp dog      $(PREFIX)/bin/dog      ; $(STRIP) $(PREFIX)/bin/dog
	cp du       $(PREFIX)/bin/du       ; $(STRIP) $(PREFIX)/bin/du
	cp echo     $(PREFIX)/bin/echo     ; $(STRIP) $(PREFIX)/bin/echo
	cp echo2    $(PREFIX)/bin/echo2    ; $(STRIP) $(PREFIX)/bin/echo2
	cp egrep    $(PREFIX)/bin/egrep    ; $(STRIP) $(PREFIX)/bin/egrep
	cp env      $(PREFIX)/bin/env      ; $(STRIP) $(PREFIX)/bin/env
	cp file     $(PREFIX)/bin/file     ; $(STRIP) $(PREFIX)/bin/file
	cp find     $(PREFIX)/bin/find     ; $(STRIP) $(PREFIX)/bin/find
	cp gets     $(PREFIX)/bin/gets     ; $(STRIP) $(PREFIX)/bin/gets
	cp gld      $(PREFIX)/bin/gld      ; $(STRIP) $(PREFIX)/bin/gld
	cp gpasswd  $(PREFIX)/bin/gpasswd  ; $(STRIP) $(PREFIX)/bin/gpasswd
	cp grep     $(PREFIX)/bin/grep     ; $(STRIP) $(PREFIX)/bin/grep
	cp kill     $(PREFIX)/bin/kill     ; $(STRIP) $(PREFIX)/bin/kill
	cp login    $(PREFIX)/bin/login    ; $(STRIP) $(PREFIX)/bin/login ; rm -f $(PREFIX)/etc/login ; ln $(PREFIX)/bin/login $(PREFIX)/etc/login
	cp ls       $(PREFIX)/bin/ls       ; $(STRIP) $(PREFIX)/bin/ls
	cp mail     $(PREFIX)/bin/mail     ; $(STRIP) $(PREFIX)/bin/mail ; rm -f $(PREFIX)/bin/rmail ; ln $(PREFIX)/bin/mail $(PREFIX)/bin/rmail
	cp mkdir    $(PREFIX)/bin/mkdir    ; $(STRIP) $(PREFIX)/bin/mkdir ; chmod 4751 $(PREFIX)/bin/mkdir
	cp mv       $(PREFIX)/bin/mv       ; $(STRIP) $(PREFIX)/bin/mv ; rm -f $(PREFIX)/bin/cp $(PREFIX)/bin/ln ; ln $(PREFIX)/bin/mv $(PREFIX)/bin/cp ; ln $(PREFIX)/bin/mv $(PREFIX)/bin/ln
	cp newgrp   $(PREFIX)/bin/newgrp   ; $(STRIP) $(PREFIX)/bin/newgrp
	cp nice     $(PREFIX)/bin/nice     ; $(STRIP) $(PREFIX)/bin/nice
	cp nl       $(PREFIX)/bin/nl       ; $(STRIP) $(PREFIX)/bin/nl
	cp nm       $(PREFIX)/bin/nm       ; $(STRIP) $(PREFIX)/bin/nm
	cp nohup    $(PREFIX)/bin/nohup    ; $(STRIP) $(PREFIX)/bin/nohup
	cp od       $(PREFIX)/bin/od       ; $(STRIP) $(PREFIX)/bin/od ; rm -f $(PREFIX)/bin/hd ; ln $(PREFIX)/bin/od $(PREFIX)/bin/hd
	cp passwd   $(PREFIX)/bin/passwd   ; $(STRIP) $(PREFIX)/bin/passwd
	cp pr       $(PREFIX)/bin/pr       ; $(STRIP) $(PREFIX)/bin/pr
	cp printenv $(PREFIX)/bin/printenv ; $(STRIP) $(PREFIX)/bin/printenv
	cp pwd      $(PREFIX)/bin/pwd      ; $(STRIP) $(PREFIX)/bin/pwd
	cp regcmp   $(PREFIX)/bin/regcmp   ; $(STRIP) $(PREFIX)/bin/regcmp
	cp rm       $(PREFIX)/bin/rm       ; $(STRIP) $(PREFIX)/bin/rm
	cp rmdir    $(PREFIX)/bin/rmdir    ; $(STRIP) $(PREFIX)/bin/rmdir
	cp size     $(PREFIX)/bin/size     ; $(STRIP) $(PREFIX)/bin/size
	cp sleep    $(PREFIX)/bin/sleep    ; $(STRIP) $(PREFIX)/bin/sleep
	cp sort     $(PREFIX)/bin/sort     ; $(STRIP) $(PREFIX)/bin/sort
	cp stty     $(PREFIX)/bin/stty     ; $(STRIP) $(PREFIX)/bin/stty
	cp su       $(PREFIX)/bin/su       ; $(STRIP) $(PREFIX)/bin/su    ; chmod 4751 $(PREFIX)/bin/su
	cp sum      $(PREFIX)/bin/sum      ; $(STRIP) $(PREFIX)/bin/sum
	cp sync     $(PREFIX)/bin/sync     ; $(STRIP) $(PREFIX)/bin/sync
	cp tail     $(PREFIX)/bin/tail     ; $(STRIP) $(PREFIX)/bin/tail
	cp tar      $(PREFIX)/bin/tar      ; $(STRIP) $(PREFIX)/bin/tar
	cp tee      $(PREFIX)/bin/tee      ; $(STRIP) $(PREFIX)/bin/tee
	cp test     $(PREFIX)/bin/test     ; $(STRIP) $(PREFIX)/bin/test
	cp time     $(PREFIX)/bin/time     ; $(STRIP) $(PREFIX)/bin/time
	cp touch    $(PREFIX)/bin/touch    ; $(STRIP) $(PREFIX)/bin/touch
	cp tr       $(PREFIX)/bin/tr       ; $(STRIP) $(PREFIX)/bin/tr
	cp uname    $(PREFIX)/bin/uname    ; $(STRIP) $(PREFIX)/bin/uname
	cp whereis  $(PREFIX)/bin/whereis  ; $(STRIP) $(PREFIX)/bin/whereis
	cp who      $(PREFIX)/bin/who      ; $(STRIP) $(PREFIX)/bin/who
	cp write    $(PREFIX)/bin/write    ; $(STRIP) $(PREFIX)/bin/write

	sh ../mkdirs.sh $(PREFIX)/lib
	cp clist $(PREFIX)/lib/clist ; $(STRIP) $(PREFIX)/lib/clist

	sh ../mkdirs.sh $(PREFIX)/etc
	cp UGETTY    $(PREFIX)/etc/UGETTY    ; $(STRIP) $(PREFIX)/etc/UGETTY    ; chmod  700 $(PREFIX)/etc/UGETTY
	cp chmog     $(PREFIX)/etc/chmog     ; $(STRIP) $(PREFIX)/etc/chmog     ; chmod 4750 $(PREFIX)/etc/chmog ; rm -f $(PREFIX)/etc/chog  ; ln $(PREFIX)/etc/chmog $(PREFIX)/etc/chog
	cp chroot    $(PREFIX)/etc/chroot    ; $(STRIP) $(PREFIX)/etc/chroot    ; chmod  700 $(PREFIX)/etc/chroot
	cp clri      $(PREFIX)/etc/clri      ; $(STRIP) $(PREFIX)/etc/clri      ; chmod 4750 $(PREFIX)/etc/clri
	cp cron      $(PREFIX)/etc/cron      ; $(STRIP) $(PREFIX)/etc/cron      ; chmod  700 $(PREFIX)/etc/cron
	cp datem     $(PREFIX)/etc/datem     ; $(STRIP) $(PREFIX)/etc/datem     ; chmod  700 $(PREFIX)/etc/datem
	cp dcheck    $(PREFIX)/etc/dcheck    ; $(STRIP) $(PREFIX)/etc/dcheck    ; chmod 4750 $(PREFIX)/etc/dcheck
	cp devnm     $(PREFIX)/etc/devnm     ; $(STRIP) $(PREFIX)/etc/devnm     ; chmod  750 $(PREFIX)/etc/devnm
	cp dump      $(PREFIX)/etc/dump      ; $(STRIP) $(PREFIX)/etc/dump
	cp dumpdir   $(PREFIX)/etc/dumpdir   ; $(STRIP) $(PREFIX)/etc/dumpdir
	cp fsck      $(PREFIX)/etc/fsck      ; $(STRIP) $(PREFIX)/etc/fsck      ; chmod 4750 $(PREFIX)/etc/fsck
	cp fsdb      $(PREFIX)/etc/fsdb      ; $(STRIP) $(PREFIX)/etc/fsdb      ; chmod  700 $(PREFIX)/etc/fsdb
	cp getty     $(PREFIX)/etc/getty     ; $(STRIP) $(PREFIX)/etc/getty     ; chmod  700 $(PREFIX)/etc/getty ; rm -f $(PREFIX)/etc/GETTY ; ln $(PREFIX)/etc/getty $(PREFIX)/etc/GETTY
	cp icheck    $(PREFIX)/etc/icheck    ; $(STRIP) $(PREFIX)/etc/icheck    ; chmod 4750 $(PREFIX)/etc/icheck
	cp init      $(PREFIX)/etc/init      ; $(STRIP) $(PREFIX)/etc/init      ; chmod  700 $(PREFIX)/etc/init  ; rm -f $(PREFIX)/etc/INIT  ; ln $(PREFIX)/etc/init $(PREFIX)/etc/INIT
	cp kdb       $(PREFIX)/etc/kdb       ; $(STRIP) $(PREFIX)/etc/kdb       ; chmod  700 $(PREFIX)/etc/kdb
	cp labelit   $(PREFIX)/etc/labelit   ; $(STRIP) $(PREFIX)/etc/labelit   ; chmod 4750 $(PREFIX)/etc/labelit
	cp link      $(PREFIX)/etc/link      ; $(STRIP) $(PREFIX)/etc/link      ; chmod  700 $(PREFIX)/etc/link
	cp mkfs      $(PREFIX)/etc/mkfs      ; $(STRIP) $(PREFIX)/etc/mkfs      ; chmod  700 $(PREFIX)/etc/mkfs
	cp mknod     $(PREFIX)/etc/mknod     ; $(STRIP) $(PREFIX)/etc/mknod     ; chmod 4751 $(PREFIX)/etc/mknod
	cp mount     $(PREFIX)/etc/mount     ; $(STRIP) $(PREFIX)/etc/mount     ; chmod 4750 $(PREFIX)/etc/mount
	cp ncheck    $(PREFIX)/etc/ncheck    ; $(STRIP) $(PREFIX)/etc/ncheck    ; chmod 4750 $(PREFIX)/etc/ncheck
	cp restor    $(PREFIX)/etc/restor    ; $(STRIP) $(PREFIX)/etc/restor
	cp setlp     $(PREFIX)/etc/setlp     ; $(STRIP) $(PREFIX)/etc/setlp     ; chmod  700 $(PREFIX)/etc/setlp
	cp setmnt    $(PREFIX)/etc/setmnt    ; $(STRIP) $(PREFIX)/etc/setmnt    ; chmod  700 $(PREFIX)/etc/setmnt
	cp shut      $(PREFIX)/etc/shut      ; $(STRIP) $(PREFIX)/etc/shut      ; chmod  700 $(PREFIX)/etc/shut
	cp ttyconfig $(PREFIX)/etc/ttyconfig ; $(STRIP) $(PREFIX)/etc/ttyconfig ; chmod  700 $(PREFIX)/etc/ttyconfig
	cp umount    $(PREFIX)/etc/umount    ; $(STRIP) $(PREFIX)/etc/umount    ; chmod 4750 $(PREFIX)/etc/umount
	cp unlink    $(PREFIX)/etc/unlink    ; $(STRIP) $(PREFIX)/etc/unlink    ; chmod  700 $(PREFIX)/etc/unlink
	cp update    $(PREFIX)/etc/update    ; $(STRIP) $(PREFIX)/etc/update    ; chmod  700 $(PREFIX)/etc/update
	cp upkeep    $(PREFIX)/etc/upkeep    ; $(STRIP) $(PREFIX)/etc/upkeep    ; chmod 4750 $(PREFIX)/etc/upkeep
	cp wall      $(PREFIX)/etc/wall      ; $(STRIP) $(PREFIX)/etc/wall      ; chmod 4750 $(PREFIX)/etc/wall

	# the scripts of /etc (NAME.sh, as in System III), with the modes of the originals; mfs=umfs and makelost+found=mlf are links
	cp UGETT1.sh      $(PREFIX)/etc/UGETT1         ; chmod 700 $(PREFIX)/etc/UGETT1
	cp adduser.sh     $(PREFIX)/etc/adduser        ; chmod 700 $(PREFIX)/etc/adduser
	cp down.sh        $(PREFIX)/etc/down           ; chmod 700 $(PREFIX)/etc/down
	cp halt.sh        $(PREFIX)/etc/halt           ; chmod 700 $(PREFIX)/etc/halt
	cp install.sh     $(PREFIX)/etc/install        ; chmod 750 $(PREFIX)/etc/install
	cp killall.sh     $(PREFIX)/etc/killall        ; chmod 744 $(PREFIX)/etc/killall
	cp makewhatis.sh  $(PREFIX)/etc/makewhatis     ; chmod 700 $(PREFIX)/etc/makewhatis
	cp man.dbmgr.sh   $(PREFIX)/etc/man.dbmgr      ; chmod 700 $(PREFIX)/etc/man.dbmgr
	cp mfs.sh         $(PREFIX)/etc/mfs            ; chmod 750 $(PREFIX)/etc/mfs
	cp mlf.sh         $(PREFIX)/etc/makelost+found ; chmod 700 $(PREFIX)/etc/makelost+found; rm -f $(PREFIX)/etc/umfs $(PREFIX)/etc/mlf ; ln $(PREFIX)/etc/makelost+found $(PREFIX)/etc/mlf ;  ln $(PREFIX)/etc/mfs $(PREFIX)/etc/umfs
	cp mvdir.sh       $(PREFIX)/etc/mvdir          ; chmod 700 $(PREFIX)/etc/mvdir
	cp new.install.sh $(PREFIX)/etc/new.install    ; chmod 700 $(PREFIX)/etc/new.install
	cp rmuser.sh      $(PREFIX)/etc/rmuser         ; chmod 700 $(PREFIX)/etc/rmuser
	cp sysgen.sh      $(PREFIX)/etc/sysgen         ; chmod 751 $(PREFIX)/etc/sysgen

	sh ../mkdirs.sh $(PREFIX)/usr/bin
	cp basename.sh $(PREFIX)/usr/bin/basename ; chmod 755 $(PREFIX)/usr/bin/basename
	cp calendar.sh $(PREFIX)/usr/bin/calendar ; chmod 755 $(PREFIX)/usr/bin/calendar
	cp cxref.sh    $(PREFIX)/usr/bin/cxref    ; chmod 755 $(PREFIX)/usr/bin/cxref
	cp diff3.sh    $(PREFIX)/usr/bin/diff3    ; chmod 755 $(PREFIX)/usr/bin/diff3
	cp diffmk.sh   $(PREFIX)/usr/bin/diffmk   ; chmod 755 $(PREFIX)/usr/bin/diffmk
	cp dircmp.sh   $(PREFIX)/usr/bin/dircmp   ; chmod 755 $(PREFIX)/usr/bin/dircmp
	cp dirname.sh  $(PREFIX)/usr/bin/dirname  ; chmod 755 $(PREFIX)/usr/bin/dirname
	cp false.sh    $(PREFIX)/usr/bin/false    ; chmod 755 $(PREFIX)/usr/bin/false
	cp lint.sh     $(PREFIX)/usr/bin/lint     ; chmod 755 $(PREFIX)/usr/bin/lint
	cp lorder.sh   $(PREFIX)/usr/bin/lorder   ; chmod 755 $(PREFIX)/usr/bin/lorder
	cp mm.sh       $(PREFIX)/usr/bin/mm       ; chmod 755 $(PREFIX)/usr/bin/mm
	cp mmt.sh      $(PREFIX)/usr/bin/mmt      ; chmod 755 $(PREFIX)/usr/bin/mmt ; rm -f $(PREFIX)/usr/bin/mvt ; ln $(PREFIX)/usr/bin/mmt $(PREFIX)/usr/bin/mvt
	cp spell.sh    $(PREFIX)/usr/bin/spell    ; chmod 755 $(PREFIX)/usr/bin/spell
	cp strprint.sh $(PREFIX)/usr/bin/strprint ; chmod 755 $(PREFIX)/usr/bin/strprint
	cp true.sh     $(PREFIX)/usr/bin/true     ; chmod 755 $(PREFIX)/usr/bin/true

	cp apropos  $(PREFIX)/usr/bin/apropos ; $(STRIP) $(PREFIX)/usr/bin/apropos ; chmod  751 $(PREFIX)/usr/bin/apropos
	cp at       $(PREFIX)/usr/bin/at      ; $(STRIP) $(PREFIX)/usr/bin/at      ; chmod  751 $(PREFIX)/usr/bin/at
	cp banner   $(PREFIX)/usr/bin/banner  ; $(STRIP) $(PREFIX)/usr/bin/banner  ; chmod  751 $(PREFIX)/usr/bin/banner
	cp bcheck   $(PREFIX)/usr/bin/bcheck  ; $(STRIP) $(PREFIX)/usr/bin/bcheck  ; chmod  751 $(PREFIX)/usr/bin/bcheck
	cp cal      $(PREFIX)/usr/bin/cal     ; $(STRIP) $(PREFIX)/usr/bin/cal     ; chmod  751 $(PREFIX)/usr/bin/cal
	cp cb       $(PREFIX)/usr/bin/cb      ; $(STRIP) $(PREFIX)/usr/bin/cb      ; chmod  751 $(PREFIX)/usr/bin/cb
	cp checkcw  $(PREFIX)/usr/bin/checkcw ; $(STRIP) $(PREFIX)/usr/bin/checkcw ; chmod  751 $(PREFIX)/usr/bin/checkcw
	cp checkeq  $(PREFIX)/usr/bin/checkeq ; $(STRIP) $(PREFIX)/usr/bin/checkeq ; chmod  751 $(PREFIX)/usr/bin/checkeq
	cp code     $(PREFIX)/usr/bin/code    ; $(STRIP) $(PREFIX)/usr/bin/code    ; chmod  751 $(PREFIX)/usr/bin/code
	cp col      $(PREFIX)/usr/bin/col     ; $(STRIP) $(PREFIX)/usr/bin/col     ; chmod  751 $(PREFIX)/usr/bin/col
	cp comm     $(PREFIX)/usr/bin/comm    ; $(STRIP) $(PREFIX)/usr/bin/comm    ; chmod  751 $(PREFIX)/usr/bin/comm
	cp cpio     $(PREFIX)/usr/bin/cpio    ; $(STRIP) $(PREFIX)/usr/bin/cpio
	cp crypt    $(PREFIX)/usr/bin/crypt   ; $(STRIP) $(PREFIX)/usr/bin/crypt   ; chmod  751 $(PREFIX)/usr/bin/crypt
	cp csplit   $(PREFIX)/usr/bin/csplit  ; $(STRIP) $(PREFIX)/usr/bin/csplit  ; chmod  751 $(PREFIX)/usr/bin/csplit
	cp ct       $(PREFIX)/usr/bin/ct      ; $(STRIP) $(PREFIX)/usr/bin/ct      ; chmod 4751 $(PREFIX)/usr/bin/ct
	cp cu       $(PREFIX)/usr/bin/cu      ; $(STRIP) $(PREFIX)/usr/bin/cu      ; chmod  751 $(PREFIX)/usr/bin/cu
	cp cut      $(PREFIX)/usr/bin/cut     ; $(STRIP) $(PREFIX)/usr/bin/cut     ; chmod  751 $(PREFIX)/usr/bin/cut
	cp cw       $(PREFIX)/usr/bin/cw      ; $(STRIP) $(PREFIX)/usr/bin/cw      ; chmod  751 $(PREFIX)/usr/bin/cw
	cp daytime  $(PREFIX)/usr/bin/daytime ; $(STRIP) $(PREFIX)/usr/bin/daytime ; chmod  751 $(PREFIX)/usr/bin/daytime
	cp deroff   $(PREFIX)/usr/bin/deroff  ; $(STRIP) $(PREFIX)/usr/bin/deroff  ; chmod  751 $(PREFIX)/usr/bin/deroff
	cp dfilter  $(PREFIX)/usr/bin/dfilter ; chmod  751 $(PREFIX)/usr/bin/dfilter
	cp expand   $(PREFIX)/usr/bin/expand  ; $(STRIP) $(PREFIX)/usr/bin/expand  ; chmod  751 $(PREFIX)/usr/bin/expand
	cp expr     $(PREFIX)/usr/bin/expr    ; $(STRIP) $(PREFIX)/usr/bin/expr    ; chmod  751 $(PREFIX)/usr/bin/expr
	cp fgrep    $(PREFIX)/usr/bin/fgrep   ; $(STRIP) $(PREFIX)/usr/bin/fgrep   ; chmod  751 $(PREFIX)/usr/bin/fgrep
	cp flow     $(PREFIX)/usr/bin/flow    ; $(STRIP) $(PREFIX)/usr/bin/flow    ; chmod  751 $(PREFIX)/usr/bin/flow
	cp getNAME  $(PREFIX)/usr/bin/getNAME ; $(STRIP) $(PREFIX)/usr/bin/getNAME ; chmod  751 $(PREFIX)/usr/bin/getNAME
	cp getopt   $(PREFIX)/usr/bin/getopt  ; $(STRIP) $(PREFIX)/usr/bin/getopt  ; chmod 755 $(PREFIX)/usr/bin/getopt
	cp grpck    $(PREFIX)/usr/bin/grpck   ; $(STRIP) $(PREFIX)/usr/bin/grpck   ; chmod  751 $(PREFIX)/usr/bin/grpck
	cp head     $(PREFIX)/usr/bin/head    ; $(STRIP) $(PREFIX)/usr/bin/head    ; chmod  751 $(PREFIX)/usr/bin/head
	cp hyphen   $(PREFIX)/usr/bin/hyphen  ; $(STRIP) $(PREFIX)/usr/bin/hyphen  ; chmod  751 $(PREFIX)/usr/bin/hyphen
	cp id       $(PREFIX)/usr/bin/id      ; $(STRIP) $(PREFIX)/usr/bin/id      ; chmod  751 $(PREFIX)/usr/bin/id
	cp join     $(PREFIX)/usr/bin/join    ; $(STRIP) $(PREFIX)/usr/bin/join    ; chmod  751 $(PREFIX)/usr/bin/join
	cp line     $(PREFIX)/usr/bin/line    ; $(STRIP) $(PREFIX)/usr/bin/line    ; chmod  751 $(PREFIX)/usr/bin/line
	cp logname  $(PREFIX)/usr/bin/logname ; $(STRIP) $(PREFIX)/usr/bin/logname ; chmod  751 $(PREFIX)/usr/bin/logname
	cp look     $(PREFIX)/usr/bin/look    ; $(STRIP) $(PREFIX)/usr/bin/look    ; chmod  751 $(PREFIX)/usr/bin/look
	cp man      $(PREFIX)/usr/bin/man     ; $(STRIP) $(PREFIX)/usr/bin/man     ; chmod  751 $(PREFIX)/usr/bin/man
	cp mesg     $(PREFIX)/usr/bin/mesg    ; $(STRIP) $(PREFIX)/usr/bin/mesg    ; chmod  751 $(PREFIX)/usr/bin/mesg
	cp mkstr    $(PREFIX)/usr/bin/mkstr   ; $(STRIP) $(PREFIX)/usr/bin/mkstr
	cp objdu    $(PREFIX)/usr/bin/objdu   ; $(STRIP) $(PREFIX)/usr/bin/objdu   ; chmod  751 $(PREFIX)/usr/bin/objdu
	cp objhdr   $(PREFIX)/usr/bin/objhdr  ; $(STRIP) $(PREFIX)/usr/bin/objhdr  ; chmod  751 $(PREFIX)/usr/bin/objhdr
	cp objsu    $(PREFIX)/usr/bin/objsu   ; $(STRIP) $(PREFIX)/usr/bin/objsu   ; chmod  751 $(PREFIX)/usr/bin/objsu
	cp pack     $(PREFIX)/usr/bin/pack    ; $(STRIP) $(PREFIX)/usr/bin/pack    ; chmod  751 $(PREFIX)/usr/bin/pack
	cp paste    $(PREFIX)/usr/bin/paste   ; $(STRIP) $(PREFIX)/usr/bin/paste   ; chmod  751 $(PREFIX)/usr/bin/paste
	cp pcat     $(PREFIX)/usr/bin/pcat    ; $(STRIP) $(PREFIX)/usr/bin/pcat    ; chmod  751 $(PREFIX)/usr/bin/pcat
	cp prof     $(PREFIX)/usr/bin/prof    ; $(STRIP) $(PREFIX)/usr/bin/prof    ; chmod  751 $(PREFIX)/usr/bin/prof
	cp ptx      $(PREFIX)/usr/bin/ptx     ; $(STRIP) $(PREFIX)/usr/bin/ptx     ; chmod  751 $(PREFIX)/usr/bin/ptx
	cp pwck     $(PREFIX)/usr/bin/pwck    ; $(STRIP) $(PREFIX)/usr/bin/pwck    ; chmod  751 $(PREFIX)/usr/bin/pwck
	cp quot     $(PREFIX)/usr/bin/quot    ; $(STRIP) $(PREFIX)/usr/bin/quot    ; chmod 4751 $(PREFIX)/usr/bin/quot
	cp ranlib   $(PREFIX)/usr/bin/ranlib  ; $(STRIP) $(PREFIX)/usr/bin/ranlib
	cp reset    $(PREFIX)/usr/bin/reset   ; $(STRIP) $(PREFIX)/usr/bin/reset   ; chmod  751 $(PREFIX)/usr/bin/reset
	cp script   $(PREFIX)/usr/bin/script  ; $(STRIP) $(PREFIX)/usr/bin/script  ; chmod  751 $(PREFIX)/usr/bin/script
	cp sdiff    $(PREFIX)/usr/bin/sdiff   ; $(STRIP) $(PREFIX)/usr/bin/sdiff   ; chmod  751 $(PREFIX)/usr/bin/sdiff
	cp split    $(PREFIX)/usr/bin/split   ; $(STRIP) $(PREFIX)/usr/bin/split   ; chmod  751 $(PREFIX)/usr/bin/split
	cp sprof    $(PREFIX)/usr/bin/sprof   ; $(STRIP) $(PREFIX)/usr/bin/sprof   ; chmod  751 $(PREFIX)/usr/bin/sprof
	cp strings  $(PREFIX)/usr/bin/strings ; $(STRIP) $(PREFIX)/usr/bin/strings ; chmod  751 $(PREFIX)/usr/bin/strings
	cp strip    $(PREFIX)/usr/bin/strip   ; $(STRIP) $(PREFIX)/usr/bin/strip
	cp tabs     $(PREFIX)/usr/bin/tabs    ; $(STRIP) $(PREFIX)/usr/bin/tabs    ; chmod  751 $(PREFIX)/usr/bin/tabs
	cp talk     $(PREFIX)/usr/bin/talk    ; $(STRIP) $(PREFIX)/usr/bin/talk    ; chmod  751 $(PREFIX)/usr/bin/talk
	cp timex    $(PREFIX)/usr/bin/timex   ; $(STRIP) $(PREFIX)/usr/bin/timex   ; chmod  751 $(PREFIX)/usr/bin/timex
	cp tsort    $(PREFIX)/usr/bin/tsort   ; $(STRIP) $(PREFIX)/usr/bin/tsort   ; chmod  751 $(PREFIX)/usr/bin/tsort
	cp tty      $(PREFIX)/usr/bin/tty     ; $(STRIP) $(PREFIX)/usr/bin/tty     ; chmod  751 $(PREFIX)/usr/bin/tty
	cp uniq     $(PREFIX)/usr/bin/uniq    ; $(STRIP) $(PREFIX)/usr/bin/uniq    ; chmod  751 $(PREFIX)/usr/bin/uniq
	cp unpack   $(PREFIX)/usr/bin/unpack  ; $(STRIP) $(PREFIX)/usr/bin/unpack  ; chmod  751 $(PREFIX)/usr/bin/unpack
	cp users    $(PREFIX)/usr/bin/users   ; $(STRIP) $(PREFIX)/usr/bin/users   ; chmod  751 $(PREFIX)/usr/bin/users
	cp wc       $(PREFIX)/usr/bin/wc      ; $(STRIP) $(PREFIX)/usr/bin/wc      ; chmod  751 $(PREFIX)/usr/bin/wc
	cp whatis   $(PREFIX)/usr/bin/whatis  ; $(STRIP) $(PREFIX)/usr/bin/whatis  ; chmod  751 $(PREFIX)/usr/bin/whatis
	cp whoami   $(PREFIX)/usr/bin/whoami  ; $(STRIP) $(PREFIX)/usr/bin/whoami  ; chmod  751 $(PREFIX)/usr/bin/whoami
	cp whois    $(PREFIX)/usr/bin/whois   ; $(STRIP) $(PREFIX)/usr/bin/whois   ; chmod 4751 $(PREFIX)/usr/bin/whois
	cp xargs    $(PREFIX)/usr/bin/xargs   ; $(STRIP) $(PREFIX)/usr/bin/xargs   ; chmod  751 $(PREFIX)/usr/bin/xargs
	cp xstr     $(PREFIX)/usr/bin/xstr    ; $(STRIP) $(PREFIX)/usr/bin/xstr    ; chmod  751 $(PREFIX)/usr/bin/xstr

	sh ../mkdirs.sh $(PREFIX)/usr/lib
	cp atrun      $(PREFIX)/usr/lib/atrun     ; $(STRIP) $(PREFIX)/usr/lib/atrun     ; chmod 4751 $(PREFIX)/usr/lib/atrun
	cp calprog    $(PREFIX)/usr/lib/calprog   ; $(STRIP) $(PREFIX)/usr/lib/calprog   ; chmod  751 $(PREFIX)/usr/lib/calprog
	cp crontab.sh $(PREFIX)/usr/lib/crontab   ; chmod 644 $(PREFIX)/usr/lib/crontab
	cp diff3prog  $(PREFIX)/usr/lib/diff3prog ; $(STRIP) $(PREFIX)/usr/lib/diff3prog ; chmod  751 $(PREFIX)/usr/lib/diff3prog
	cp diffh      $(PREFIX)/usr/lib/diffh     ; $(STRIP) $(PREFIX)/usr/lib/diffh     ; chmod  751 $(PREFIX)/usr/lib/diffh
	cp makekey    $(PREFIX)/usr/lib/makekey   ; $(STRIP) $(PREFIX)/usr/lib/makekey   ; chmod  751 $(PREFIX)/usr/lib/makekey

	for d in $(SUBDIRS) ; do (cd $$d ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) install PREFIX=$(PREFIX)) || exit 1 ; done

clean:
	rm -f apropos ar at atrun banner bcheck bcmp bd cal calprog
	rm -f cat cb checkcw checkeq chgrp chmod chmog chown chroot clist
	rm -f clri cmp code col comm cpio cron crypt csplit ct
	rm -f cu cut cw date datem daytime dcheck dd deroff devnm
	rm -f df dfilter diff diff3prog diffh dog du dump dumpdir echo
	rm -f echo2 egrep env expand expr fgrep file find flow fsck
	rm -f fsdb getNAME getopt gets getty getud gld gpasswd grep grpck
	rm -f head hyphen icheck id init join kdb kill labelit line
	rm -f link login logname look ls mail makekey man mesg mkdir
	rm -f mkfs mknod mkstr mount mv ncheck newgrp nice nl nm
	rm -f nohup objdu objhdr objsu od pack passwd paste pcat pr
	rm -f printenv prof ptx putud pwck pwd quot ranlib regcmp reset
	rm -f restor rm rmdir script sdiff setlp setmnt shut size sleep
	rm -f sort split sprof strings strip stty su sum sync tabs
	rm -f tail talk tar tee test time timex touch tr tsort
	rm -f tty ttyconfig UGETTY umount uname uniq unlink unpack update upkeep
	rm -f users wall wc whatis whereis who whoami whois write xargs
	rm -f xstr

	rm -f apropos.o ar.o at.o atrun.o banner.o bcheck.o cal.o calprog.o cat.o cb.o
	rm -f checkcw.o checkeq.o chgrp.o chmod.o chmog.o chown.o chroot.o clist.o clri.o cmp.o
	rm -f code.o col.o comm.o cpio.o cron.o crypt.o csplit.o ct.o cu.o cut.o
	rm -f cw.o datem.o date.o daytime.o dcheck.o dd.o deroff.o devnm.o df.o diff3prog.o
	rm -f diffh.o diff.o dog.o dumpdir.o dump.o du.o echo2.o echo.o egrep.o env.o
	rm -f expand.o expr.o fgrep.o file.o find.o flow.o fsck.o fsdb.o getNAME.o getopt.o
	rm -f gets.o getty.o gld.o gpasswd.o grep.o grpck.o gttytype.o head.o hyphen.o icheck.o
	rm -f id.o init.o join.o kdb.o kill.o labelit.o line.o link.o login.o logname.o
	rm -f look.o ls.o mail.o makekey.o man.o mesg.o mkdir.o mkfs.o mknod.o mkstr.o
	rm -f mount.o mv.o ncheck.o newgrp.o nice.o nl.o nm.o nohup.o objdu.o objhdr.o
	rm -f objsu.o od.o pack.o passwd.o paste.o pcat.o printenv.o pr.o prof.o ptx.o
	rm -f pwck.o pwd.o quot.o ranlib.o regcmp.o reset.o restor.o rmdir.o rm.o script.o
	rm -f sdiff.o setlp.o setmnt.o shut.o size.o sleep.o sort.o split.o sprof.o strings.o
	rm -f strip.o stty.o sum.o su.o sync.o tabs.o tail.o talk.o tar.o tee.o
	rm -f test.o time.o timex.o touch.o tr.o tsort.o ttyconfig.o tty.o ttytype.o umount.o
	rm -f uname.o uniq.o unlink.o unpack.o update.o upkeep.o users.o wall.o wc.o whatis.o
	rm -f whereis.o whoami.o whois.o who.o write.o xargs.o xstr.o

	rm -f crt0-apropos.o crt0-ar.o crt0-at.o crt0-atrun.o crt0-banner.o crt0-bcheck.o crt0-cal.o crt0-calprog.o crt0-cat.o crt0-cb.o
	rm -f crt0-checkcw.o crt0-checkeq.o crt0-chgrp.o crt0-chmod.o crt0-chmog.o crt0-chown.o crt0-chroot.o crt0-clist.o crt0-clri.o crt0-cmp.o
	rm -f crt0-code.o crt0-col.o crt0-comm.o crt0-cpio.o crt0-cron.o crt0-crypt.o crt0-csplit.o crt0-ct.o crt0-cu.o crt0-cut.o
	rm -f crt0-cw.o crt0-datem.o crt0-date.o crt0-daytime.o crt0-dcheck.o crt0-dd.o crt0-deroff.o crt0-devnm.o crt0-dfilter.o crt0-df.o
	rm -f crt0-diff3p.o crt0-diffh.o crt0-diff.o crt0-dog.o crt0-du.o crt0-echo2.o crt0-echo.o crt0-egrep.o crt0-env.o crt0-expand.o
	rm -f crt0-expr.o crt0-fgrep.o crt0-file.o crt0-find.o crt0-flow.o crt0-fsck.o crt0-fsdb.o crt0-getNAME.o crt0-getopt.o crt0-gets.o
	rm -f crt0-getty.o crt0-gpasswd.o crt0-grep.o crt0-grpck.o crt0-head.o crt0-hyphen.o crt0-icheck.o crt0-id.o crt0-init.o crt0-join.o
	rm -f crt0-kdb.o crt0-kill.o crt0-labelit.o crt0-line.o crt0-link.o crt0-login.o crt0-logname.o crt0-look.o crt0-ls.o crt0-mail.o
	rm -f crt0-makekey.o crt0-man.o crt0-mesg.o crt0-mkdir.o crt0-mkfs.o crt0-mknod.o crt0-mkstr.o crt0-mount.o crt0-mv.o crt0-ncheck.o
	rm -f crt0-newgrp.o crt0-nice.o crt0-nl.o crt0-nm.o crt0-nohup.o crt0-objdu.o crt0-objhdr.o crt0-objsu.o crt0-od.o crt0-pack.o
	rm -f crt0-passwd.o crt0-paste.o crt0-pcat.o crt0-prenv.o crt0-pr.o crt0-prof.o crt0-ptx.o crt0-pwck.o crt0-pwd.o crt0-quot.o
	rm -f crt0-ranlib.o crt0-regcmp.o crt0-reset.o crt0-rmdir.o crt0-rm.o crt0-script.o crt0-sdiff.o crt0-setlp.o crt0-setmnt.o crt0-shut.o
	rm -f crt0-size.o crt0-sleep.o crt0-sort.o crt0-split.o crt0-sprof.o crt0-strings.o crt0-strip.o crt0-stty.o crt0-sum.o crt0-su.o
	rm -f crt0-sync.o crt0-tabs.o crt0-tail.o crt0-talk.o crt0-tee.o crt0-test.o crt0-time.o crt0-timex.o crt0-touch.o crt0-tr.o
	rm -f crt0-tsort.o crt0-ttycfg.o crt0-tty.o crt0-umount.o crt0-uname.o crt0-uniq.o crt0-unlink.o crt0-unpack.o crt0-update.o crt0-upkeep.o
	rm -f crt0-users.o crt0-wall.o crt0-wc.o crt0-whatis.o crt0-whereis.o crt0-whoami.o crt0-whois.o crt0-who.o crt0-write.o crt0-xargs.o
	rm -f crt0-xstr.o

	rm -f crt0-apropos.s crt0-ar.s crt0-atrun.s crt0-at.s crt0-banner.s crt0-bcheck.s crt0-calprog.s crt0-cal.s crt0-cat.s crt0-cb.s
	rm -f crt0-checkcw.s crt0-checkeq.s crt0-chgrp.s crt0-chmod.s crt0-chmog.s crt0-chown.s crt0-chroot.s crt0-clist.s crt0-clri.s crt0-cmp.s
	rm -f crt0-code.s crt0-col.s crt0-comm.s crt0-cpio.s crt0-cron.s crt0-crypt.s crt0-csplit.s crt0-ct.s crt0-cu.s crt0-cut.s
	rm -f crt0-cw.s crt0-datem.s crt0-date.s crt0-daytime.s crt0-dcheck.s crt0-dd.s crt0-deroff.s crt0-devnm.s crt0-dfilter.s crt0-df.s
	rm -f crt0-diff3p.s crt0-diffh.s crt0-diff.s crt0-dog.s crt0-du.s crt0-echo2.s crt0-echo.s crt0-egrep.s crt0-env.s crt0-expand.s
	rm -f crt0-expr.s crt0-fgrep.s crt0-file.s crt0-find.s crt0-flow.s crt0-fsck.s crt0-fsdb.s crt0-getNAME.s crt0-getopt.s crt0-gets.s
	rm -f crt0-getty.s crt0-gpasswd.s crt0-grep.s crt0-grpck.s crt0-head.s crt0-hyphen.s crt0-icheck.s crt0-id.s crt0-init.s crt0-join.s
	rm -f crt0-kdb.s crt0-kill.s crt0-labelit.s crt0-line.s crt0-link.s crt0-login.s crt0-logname.s crt0-look.s crt0-ls.s crt0-mail.s
	rm -f crt0-makekey.s crt0-man.s crt0-mesg.s crt0-mkdir.s crt0-mkfs.s crt0-mknod.s crt0-mkstr.s crt0-mount.s crt0-mv.s crt0-ncheck.s
	rm -f crt0-newgrp.s crt0-nice.s crt0-nl.s crt0-nm.s crt0-nohup.s crt0-objdu.s crt0-objhdr.s crt0-objsu.s crt0-od.s crt0-pack.s
	rm -f crt0-passwd.s crt0-paste.s crt0-pcat.s crt0-prenv.s crt0-prof.s crt0-pr.s crt0-ptx.s crt0-pwck.s crt0-pwd.s crt0-quot.s
	rm -f crt0-ranlib.s crt0-regcmp.s crt0-reset.s crt0-rmdir.s crt0-rm.s crt0-script.s crt0-sdiff.s crt0-setlp.s crt0-setmnt.s crt0-shut.s
	rm -f crt0-size.s crt0-sleep.s crt0-sort.s crt0-split.s crt0-sprof.s crt0-strings.s crt0-strip.s crt0-stty.s crt0-sum.s crt0-su.s
	rm -f crt0-sync.s crt0-tabs.s crt0-tail.s crt0-talk.s crt0-tee.s crt0-test.s crt0-time.s crt0-timex.s crt0-touch.s crt0-tr.s
	rm -f crt0-tsort.s crt0-ttycfg.s crt0-tty.s crt0-umount.s crt0-uname.s crt0-uniq.s crt0-unlink.s crt0-unpack.s crt0-update.s crt0-upkeep.s
	rm -f crt0-users.s crt0-wall.s crt0-wc.s crt0-whatis.s crt0-whereis.s crt0-whoami.s crt0-whois.s crt0-who.s crt0-write.s crt0-xargs.s
	rm -f crt0-xstr.s

	rm -f egrep.c expr.c

	for d in $(SUBDIRS) ; do (cd $$d ; $(MAKE) $(MAKEARGS) MAKEARGS=$(MAKEARGS) clean) ; done

.PHONY: all single shipped subdirs clean install

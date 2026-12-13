#!/bin/sh
# wbin.sh DIR WEGA OLDROOT EMU: scripts under the names of the WEGA tools that run the originals under the emulator, for the PATH
# of make: the Makefiles of src use the plain names (cc, ld, cas, ccv0p, ...). ccvN run in OLDROOT, the others in WEGA.
d=$1; wega=$2; old=$3; emu=$4
# with WBIN_LOG set, each call of a tool goes through wlog.py: one line per call in that log (its files, their sha1)
wl=`cd \`dirname $0\` && pwd`/wlog.py
mkdir -p $d
# every tool goes through $d/emu: the emulator with the guest environment of this host (guestenv.sh: the guest /tmp on macOS)
th=`cd \`dirname $0\` && pwd`
printf '#!/bin/sh\nGUESTENV_HERE=%s\n. %s/guestenv.sh\nexec %s "$@"\n' $th $th $emu > $d/emu
chmod +x $d/emu
emu=`cd $d && pwd`/emu
for t in cc scc cas as ld sld gld ar yacc lex chkout plz plzsys plzcg uimage; do
	case $t in yacc|lex|plz|plzsys|plzcg|uimage) g=/usr/bin/$t ;; *) g=/bin/$t ;; esac
	case $t in
	# chkout writes the time of the checkout into ver.c ($D$): the kernel's date as in the shipped wega, 10.03.1989 09:57:01 (guest zone EST)
	# (the clock of a machine of its own: z8k-emu Z8K_MACHINE, a description with "time"; nothing is written there)
	chkout) mkdir -p $d/chkout.machine && echo 'time 605545021' > $d/chkout.machine/machine
		printf '#!/bin/sh\nZ8K_MACHINE=%s/chkout.machine exec %s -r %s %s "$@"\n' `cd $d && pwd` $emu $wega $g > $d/$t ;;
	*) printf '#!/bin/sh\nexec ${WBIN_LOG:+python3 %s %s 4} %s -r %s %s "$@"\n' $wl $t $emu $wega $g > $d/$t ;;
	esac
	chmod +x $d/$t
done
# wrun PROGRAM [ARG ...]: a program of the WEGA system that a Makefile runs itself (a generator: maketerms), under the emulator;
# the Makefiles call it as $(RUN) ./PROGRAM with RUN=wrun (exported by the callers: host/Makefile, checkall.sh), RUN empty on WEGA itself
# the guest's /tmp and /usr/tmp are a directory of their own for each call (Z8K_OVERLAY): lint1 leaves files in /usr/tmp, which must not land in WEGA;
# a caller that sets Z8K_OVERLAY itself (a layer over the root: the install tree) gets that one
{
	echo '#!/bin/sh'
	echo 'if [ -n "$Z8K_OVERLAY" ]; then exec' $emu -r $wega '"$@"; fi'
	echo 'o=`mktemp -d` || exit 1'
	echo 'mkdir -p "$o/tmp" "$o/usr/tmp"'
	echo "Z8K_OVERLAY=\"\$o\" $emu -r $wega \"\$@\""
	echo 'rc=$?'
	echo 'rm -rf "$o"'
	echo 'exit $rc'
} > $d/wrun
chmod +x $d/wrun
# strip [-h] FILE ...: each file by its name in its own directory (the guest sees only WEGA and the working directory;
# make install strips below PREFIX)
{
	echo '#!/bin/sh'
	echo 'o='
	echo 'for a; do'
	echo '	case $a in'
	echo '	-*) o="$o $a" ;;'
	echo "	*) (cd \`dirname \$a\` && \${WBIN_LOG:+python3 $wl strip 4} $emu -r $wega /usr/bin/strip \$o \`basename \$a\`) || exit 1 ;;"
	echo '	esac'
	echo 'done'
} > $d/strip
chmod +x $d/strip
# sh SCRIPT ARG ...: a script a Makefile runs itself (shrink.sh of ex, mklib.sh of oldlibc); with WBIN_LOG through wlog.py,
# so that a later step can run it again on other input (host/recon/matrixstage.py); make's own shell is /bin/sh
printf '#!/bin/sh\nexec ${WBIN_LOG:+python3 %s sh 1} /bin/sh "$@"\n' $wl > $d/sh
chmod +x $d/sh
for t in sccv1 sccv1c sccvk sccvc sccvl ccv1 ccv1c ccv1r ccv1p ccv1m ccv1l ccv1j ccv0 ccv0a ccv0z ccv0p ccvl ccvm ccvz ccvq sldo; do
	printf '#!/bin/sh\nexec ${WBIN_LOG:+python3 %s %s 4} %s -r %s /bin/%s "$@"\n' $wl $t $emu $old $t > $d/$t
	chmod +x $d/$t
done

#!/bin/sh
# oldcc.sh: the measuring loop of the old compiler work on /lib/cparse (host/OLDCC.md, "v0p").
#
#   oldcc.sh build PASS VER [SWITCHES]   rebuild pass PASS (cparse, codgen, popt) of version VER (v0, v0p, v1, ...) in
#                                        build/nonsegVER with SWITCHES (default: those of its Makefile; codgen: -DOLD_V0 or
#                                        -DOLD_V0P select oldcc.h) and install it into OLDROOT/lib/VER
#   oldcc.sh model [PROG]                PROG (cparse, default, or popt) built with ccv0p (d12model) and compared
#                                        strictly with the original (strictcmp); prints the totals, keeps the
#                                        per-function list in RECON_TMP/oldcc_model_PROG.txt
#   oldcc.sh bench                       the bench of v0 (System III programs of 1982, ccv0)
#   oldcc.sh lines [PROG]                the differing functions of the last model run and the sum of their lines
#   oldcc.sh findings [PROG]             findings.json (status from the last model) and FINDINGS.md of PROG
#   oldcc.sh matrix log                  the build the matrix measures: checkall.sh -b with the build log of wlog.py, in MATRIX_LOG
#                                        (default /tmp/wega_matrix_log; checkall's directory /tmp/wega_check.mx stays)
#   oldcc.sh matrix [-j N] [VERSION ...] each switch of each version (ccv1r, sccvc ...; default all) taken out alone, every module
#                                        of the version measured: host/OLDCC_SWITCHES_VERSION.md (host/recon/matrixrun.py)
#   oldcc.sh matrix check                no measurement: versions, switches and modules of the sources against those tables
#
# Environment (defaults as in host/recon/progcfg.py): WEGA_ROOT (the WEGA 3.1 tree), OLDROOT (the tree with
# bin/ccv0, ccv0p and lib/v0, lib/v0p; made by `make -C host oldroot`), RECON_TMP (scratch), SYS3SRC (usr/src/cmd of
# a System III tree, for bench).
# A change of a pass is accepted when model gets better, the corpus (host/tools/corpus.sh cparse) stays equal and bench (for a switch in v0) does not
# get worse; a switch that is neutral on the bench goes to v0p (OLDCC.md, evidence rules).

HERE=`cd \`dirname $0\` && pwd`
REPO=`cd $HERE/../.. && pwd`
. $REPO/host/tools/hostenv.sh
WEGA_ROOT=`sh $REPO/host/tools/wegaroot.sh` || exit 1
OLDROOT=${OLDROOT:-$HOME/git/P8000/tmp/oldroot}
RECON_TMP=${RECON_TMP:-$HOME/git/P8000/tmp/tmp}
SYS3SRC=${SYS3SRC:-$HOME/git/P8000/tmp/sys3/usr/src/cmd}
mkdir -p $RECON_TMP
# the tools of WEGA and the emulator with the guest environment of this host (wbin.sh, guestenv.sh), as in checkall.sh and host/Makefile
sh $REPO/host/tools/wbin.sh $RECON_TMP/wbin $WEGA_ROOT $OLDROOT $REPO/host/z8k-emu/z8k-emu || exit 1
EMU=$RECON_TMP/wbin/emu
export RECON_TMP WEGA_ROOT EMU

case "$1" in
build)
	pass=$2 ver=$3 sw=$4
	cd $REPO/src/cmd/cc/$pass || exit 1
	d=build/nonseg$ver
	rm -f $d/*.o $d/$pass
	if [ -n "$sw" ]; then
		{ [ "$pass" = popt ] || PATH=$RECON_TMP/wbin:$PATH make crt0.o; } &&
		(cd $d && PATH=$RECON_TMP/wbin:$PATH make -f ../../Makefile $pass CC=cc CFLAGS="-O $sw")
	else
		PATH=$RECON_TMP/wbin:$PATH make $d/$pass
	fi > $RECON_TMP/oldcc_build.log 2>&1 || { tail -5 $RECON_TMP/oldcc_build.log; exit 1; }
	[ -f $d/$pass ] || { tail -5 $RECON_TMP/oldcc_build.log; exit 1; }
	mkdir -p $OLDROOT/lib/$ver && cp $d/$pass $OLDROOT/lib/$ver/$pass
	;;
model)
	prog=${2:-cparse}
	printf '#!/bin/sh\nexec %s -r %s /bin/ccv0p "$@"\n' $EMU $OLDROOT > $RECON_TMP/ccv0pw
	chmod +x $RECON_TMP/ccv0pw
	case $prog in spopt) dir=popt ;; scparse) dir=cparse ;; scodgen) dir=codgen ;; *) dir=$prog ;; esac
	cd $REPO/src/cmd/cc/$dir || exit 1
	make -s -C $REPO/host/cas casold
	RECON_PROG=$prog CAS=${CAS:-$REPO/host/cas/casold} CCHOST=$RECON_TMP/ccv0pw python3 $HERE/d12model.py -q 2>&1 | tail -2
	RECON_PROG=$prog python3 $HERE/strictcmp.py > $RECON_TMP/oldcc_model_$prog.txt 2>&1
	[ "$prog" = cparse ] && cp $RECON_TMP/oldcc_model_$prog.txt $RECON_TMP/oldcc_model.txt
	tail -1 $RECON_TMP/oldcc_model_$prog.txt
	;;
lines)
	prog=${2:-cparse}
	awk '$(NF-1)=="DIFF" {s += $NF; printf "%s %s; ", $1, $NF} END {print ""; print "lines", s}' $RECON_TMP/oldcc_model_$prog.txt
	;;
findings)
	exec python3 $REPO/host/recon/findings.py ${2:-cparse}
	;;
matrix)
	shift
	MATRIX_LOG=${MATRIX_LOG:-/tmp/wega_matrix_log}
	# macOS: the store on the case-sensitive volume, with a short path
	# and the temporary directories (the guest /tmp is one of them: case-sensitive, or cc.N.s and cc.N.S clash)
	if [ "`uname -s`" = Darwin ]; then
		MV=`sh $REPO/host/tools/macvol.sh` || exit 1
		[ -z "$MATRIX_STORE" ] && export MATRIX_STORE=$MV/matrix
		mkdir -p $MV/mxtmp && export TMPDIR=$MV/mxtmp
	fi
	case "$1" in
	log)
		rm -rf $MATRIX_LOG && mkdir -p $MATRIX_LOG || exit 1
		WEGA=$WEGA_ROOT CHECK_NAME=mx WBIN_LOG=$MATRIX_LOG/build.log WBIN_STORE=$MATRIX_LOG/store \
			sh $REPO/host/tools/checkall.sh -b > $MATRIX_LOG/checkall.out 2>&1 || { tail -3 $MATRIX_LOG/checkall.out; exit 1; }
		if [ "`uname -s`" = Darwin ]; then CT=`sh $REPO/host/tools/macvol.sh scratch mx`/c; else CT=/tmp/wega_check.mx; fi
		ln -sfn $CT/install $MATRIX_LOG/install
		tail -1 $MATRIX_LOG/checkall.out
		;;
	check)
		if [ -f $MATRIX_LOG/build.log ]; then
			exec python3 $REPO/host/recon/matrixrun.py check --log $MATRIX_LOG
		fi
		exec python3 $REPO/host/recon/matrixrun.py check
		;;
	*)
		exec python3 $REPO/host/recon/matrixrun.py run --log $MATRIX_LOG "$@"
		;;
	esac
	;;
bench)
	cd $REPO && SYS3SRC=$SYS3SRC WEGA=$WEGA_ROOT OLDROOT=$OLDROOT timeout 1500 \
		python3 host/recon/witness.py -t v0 -c "-r $OLDROOT /bin/ccv0" 2>&1 | tail -1
	;;
*)
	sed -n '2,24p' $0
	exit 1
	;;
esac

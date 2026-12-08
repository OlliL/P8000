#!/bin/sh
# poptrace.sh PROG FUNC: what popt does with one function of src/cmd/PROG.
#
# Builds popt v0p with -DTRACE once (RECON_TMP/poptrace/popt; delete it after a change of popt), compiles the module of
# FUNC with ccv0p -S and cuts the function out as the input. SEG=1: spopt as shipped (the normal build of src/cmd/cc/popt,
# -DSPOPT -DTRACE, RECON_TMP/poptrace/spopt) and the shipped scc -S. Writes RECON_TMP/poptrace/FUNC.in and FUNC.out: the out
# file holds the nodes after each iteration (/*TRACE iterate n*/, /*TRACE comjump*/) and a line /*CM ...*/ for each
# block moved by codemove. Prints those lines. Run it with the sources of the function as they are now.
# PV=v1: popt of v1 (-DOLD_D20 -DOLD_D52, used by ccv1, ccv1l, ccv1j; RECON_TMP/poptrace/popt.v1); without PV the popt
# without switches, which is that of v0p, v1r and the shipped cc (ccvm, ccvq run it too). IN=FILE.s: the codgen output
# (cc -S without -O, made by the caller with the compiler and flags of the program) in place of the compile of
# src/cmd/cc/PROG; PROG is then only a name.
REPO=`cd "\`dirname "$0"\`/../.." && pwd`; . "$REPO/host/tools/paths.sh"

HERE=`cd \`dirname $0\` && pwd`
REPO=`cd $HERE/../.. && pwd`
EMU=$REPO/host/z8k-emu/z8k-emu
Z="$EMU -r $WEGA_ROOT"
prog=$1 func=$2
case "$IN" in ""|/*) ;; *) IN=`pwd`/$IN ;; esac
[ -n "$prog" ] && [ -n "$func" ] || { sed -n '2,7p' $0; exit 1; }
W=$RECON_TMP/poptrace
mkdir -p $W
if [ -n "$SEG" ]; then P=spopt BD=seg CF="-O -DSPOPT -DTRACE" CCB="$EMU -r $OLDROOT /bin/ccv0p" CCS="$Z /bin/scc"
else P=popt BD=nonsegv0p CF="-O -DTRACE" CCB="$Z /bin/cc" CCS="$EMU -r $OLDROOT /bin/ccv0p"; fi
PB=$P; [ "$PV" = v1 ] && { CF="$CF -DOLD_D20 -DOLD_D52"; PB=$P.v1; }

if [ ! -f $W/$PB ]; then
	rm -rf $W/b
	mkdir -p $W/b/WEGA/src/cmd/cc
	cp -a $REPO/src/cmd/cc/popt $W/b/WEGA/src/cmd/cc/
	ln -s $REPO/src/lib $W/b/WEGA/src/lib
	ln -s $REPO/src/head $W/b/WEGA/src/head
	ln -s $REPO/host $W/b/WEGA/host
	cd $W/b/WEGA/src/cmd/cc/popt/build/$BD || exit 1
	rm -f z2*.o $P
	# the library lies outside the root of the emulator: a relative copy inside the working directory
	cp $REPO/src/lib/libc-v5.a ../l.a
	make -f ../../Makefile $P LIBC=../l.a CC="$CCB" LD="$Z /bin/ld" CFLAGS="$CF" > $W/build.log 2>&1
	[ -f $P ] || { tail -3 $W/build.log; exit 1; }
	cp $P $W/$PB
fi

if [ -n "$IN" ]; then
	awk -v f="$func" '$0 ~ "^\t_" f ":" {p=1} p {print} index($0, "/* _" f " */") {p=0}' "$IN" > $W/$func.in
	cd $W && rm -rf w && mkdir w && cd w
	cp ../$PB tpopt
	$EMU -r $OLDROOT ./tpopt + ../$func.in ../$func.out > /dev/null 2>&1 < /dev/null
	grep -n '/\*CM\|TRACE' ../$func.out | cut -c1-90
	exit 0
fi

cd $REPO/src/cmd/cc/$prog || exit 1
m=`grep -l "^$func *(\|^[a-z].*[ *]$func *(" *.c | head -1`
[ -n "$m" ] || { echo "$func: not found in src/cmd/cc/$prog"; exit 1; }
m=${m%.c}
rm -rf $W/w; mkdir -p $W/w
cp *.c *.h $W/w/ 2>/dev/null
for f in *; do [ -f "$f" ] && case "$f" in *.*) ;; *) head -c 1 "$f" | grep -q '[[:print:]]' && cp "$f" $W/w/ ;; esac; done 2>/dev/null
cd $W/w
$CCS -S $m.c > /dev/null 2>&1 < /dev/null
[ -f $m.s ] || { echo "$m.c: no assembly"; exit 1; }
awk -v f="$func" '$0 ~ "^\t_" f ":" {p=1} p {print} index($0, "/* _" f " */") {p=0}' $m.s > ../$func.in
cp ../$PB tpopt
$EMU -r $OLDROOT ./tpopt + ../$func.in ../$func.out > /dev/null 2>&1 < /dev/null
grep -n '/\*CM\|TRACE' ../$func.out | cut -c1-90

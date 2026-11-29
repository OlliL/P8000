#!/bin/sh
# sanitize.sh [PROG ...]: the host builds (host/cc, host/cas, host/ld, host/ar, host/binutils) built with the sanitizers
# of clang and run on their corpora (corpus.sh --host): a read of memory never written (MemorySanitizer, Linux), a
# write or read outside an object, undefined behaviour (AddressSanitizer and UndefinedBehaviorSanitizer, macOS: no
# MemorySanitizer there). Such a read gives what the memory holds, on the host different from run to run (the stack
# and the heap move with ASLR): a corpus that passes on one run and fails on the next. The original read the same
# place under WEGA, where it holds the same bytes on every run; the host build gives it a value (the comments
# "host: ... (the original: what the frame holds)"), and this run finds the places not yet given one.
#
# Without PROG: every corpus of compare/CORPORA with a host candidate. A report stops the program (exit status 77 or
# the signal of the sanitizer): the case differs from the original, the log of the corpus names it; the report itself
# is a file of $T/reports. The result: one line per corpus, then the reports (the first frame of each, counted).
#
# Environment: WEGA (the WEGA 3.1 tree), OLDROOT (the old compilers, for the originals not in the store),
# CORPUS_DB (the store, default WEGA/.corpus: the originals' results are taken from it), SAN_TMP (default
# /tmp/wega_san; removed and made anew). Not part of checkall: a separate run (make -C host sanitize).
set -u
REPO=`cd "\`dirname "$0"\`/../.." && pwd`
: "${WEGA:?WEGA: the WEGA 3.1 tree}"
T=${SAN_TMP:-/tmp/wega_san}
OLD=${OLDROOT:-$REPO/../tmp/oldroot}
STORE=${CORPUS_DB:-$REPO/.corpus}
NPROC=`nproc 2>/dev/null || sysctl -n hw.ncpu`
case `uname -s` in
Darwin) SAN="-fsanitize=address,undefined -fno-sanitize-recover=undefined" ;;
*) SAN="-fsanitize=memory -fsanitize-memory-track-origins" ;;
esac
HCC="clang $SAN -g -O1 -fno-omit-frame-pointer"

rm -rf $T
mkdir -p $T/WEGA
# a copy of the files git knows (as checkall.sh): the corpora take their inputs from it, the same as in checkall
(cd $REPO && git ls-files -co --exclude-standard -- src host compare | tar cf - -T - 2>/dev/null) | (cd $T/WEGA && tar xf -)
(cd $T/WEGA && find src host compare -type f | sort) > $T/WEGA/.files
W=$T/WEGA/host
: > $T/build.log
make -C $W/z8k-emu >> $T/build.log 2>&1 || { echo "sanitize: the emulator does not build (see $T/build.log)"; exit 1; }
for p in cpp ar binutils cc popt codgen gopt cparse cas ld; do
	make -C $W $p HOSTCC="$HCC" >> $T/build.log 2>&1 || { echo "sanitize: $p does not build (see $T/build.log)"; exit 1; }
done
make -C $W/cas casold HOSTCC="$HCC" >> $T/build.log 2>&1 || { echo "sanitize: casold does not build (see $T/build.log)"; exit 1; }

if [ $# -gt 0 ]; then
	PROGS="$*"
else
	PROGS=
	for p in `grep -v '^#' $T/WEGA/compare/CORPORA`; do
		grep -q "CANDIDATES.*'host'" $T/WEGA/compare/$p/corpus.py 2>/dev/null && PROGS="$PROGS $p"
	done
fi
NC=`expr \( $NPROC + 1 \) / 2`
export T STORE WEGA OLD
# MemorySanitizer stops at its first report; AddressSanitizer: no leak check (the passes end without free); every
# report to a file of its own in $T/reports (log_path: NAME.PID)
mkdir -p $T/reports
L=log_path=$T/reports/san
MSAN_OPTIONS=halt_on_error=1:$L ASAN_OPTIONS=detect_leaks=0:halt_on_error=1:$L UBSAN_OPTIONS=print_stacktrace=1:halt_on_error=1:$L
export MSAN_OPTIONS ASAN_OPTIONS UBSAN_OPTIONS
echo $PROGS | tr ' ' '\n' | xargs -P $NC -I{} sh -c 'CORPUS_DB=$STORE CORPUS_TMP=$T/corpus_{} CORPUS_OPTS=-k JOBS=2 WEGA_ROOT=$WEGA OLDROOT=$OLD sh $T/WEGA/host/tools/corpus.sh --host {} > $T/corpus_{}.log 2>&1'
rc=0
for p in $PROGS; do
	l=`grep 'inputs identical' $T/corpus_$p.log | tail -1`
	[ -n "$l" ] || l="$p: no result (see $T/corpus_$p.log)"
	echo "$l"
	grep -q 'inputs identical' $T/corpus_$p.log && ! grep -q '^DIFF' $T/corpus_$p.log || rc=1
done
# the reports: the first frame of each (function and place), counted
R=`cat $T/reports/san* 2>/dev/null | grep -E '^ *#0 ' | sed 's/^ *#0 0x[0-9a-f]* in //; s|/.*/host/|host/|' | sort | uniq -c | sort -rn`
if [ -n "$R" ]; then
	echo "reports (first frame):"
	echo "$R"
	rc=1
fi
[ $rc = 0 ] && echo "ALL CLEAN" && rm -rf $T
[ $rc = 0 ] || echo "FOUND (the logs are in $T)"
exit $rc

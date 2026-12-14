#!/bin/sh
# cover.sh [execcov.py options]: how much of the original /bin/as, /lib/as2 and /lib/asz2 the corpus of as executes. Runs
# the corpus with --show (only the original) under Z8K_COVER, names the procedures by the build of src/cmd/plz/asm
# (byte-identical with the originals: make there first) and prints host/tools/execcov.py (-u: what is not reached).
# COVKEEP=DIR keeps the records and the nm files in DIR (execcov.py -p PROC on them afterwards).
. `dirname $0`/../../host/tools/paths.sh
T=${TMPDIR:-/tmp}/ascover.$$
mkdir -p $T
B=$REPO/src/cmd/plz/asm/build
for f in as as2.ov asz2.ov; do (cd $B && $EMU -r $WEGA_ROOT /bin/nm $f) > $T/$f.nm; done
Z8K_COVER=$T/cov python3 $REPO/host/recon/corpusrun.py --show as > /dev/null 2>&1
python3 $REPO/host/tools/execcov.py "$@" /bin/as=$WEGA_ROOT/bin/as:$T/as.nm /lib/as2=$WEGA_ROOT/lib/as2:$T/as2.ov.nm \
	/lib/asz2=$WEGA_ROOT/lib/asz2:$T/asz2.ov.nm $T/cov
if [ -n "$COVKEEP" ]; then mkdir -p $COVKEEP; cp $T/* $COVKEEP/; fi
rm -rf $T

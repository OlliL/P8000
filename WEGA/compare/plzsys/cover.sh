#!/bin/sh
# cover.sh [plzcg] [execcov.py options]: how much of the original /usr/bin/plzsys (or, with plzcg, of /usr/bin/plzcg,
# plzcg2, plzcg3) its corpus executes. Runs the corpus with --show (only the original) under Z8K_COVER, names the
# procedures by the builds of src/cmd/plz/sys and cg (byte-identical with the originals: make there first) and prints
# host/tools/execcov.py (-u: what is not reached). COVKEEP=DIR keeps the records and the nm files in DIR.
. `dirname $0`/../../host/tools/paths.sh
N=plzsys
[ "$1" = plzcg ] && { N=plzcg; shift; }
T=${TMPDIR:-/tmp}/plzcover.$$
mkdir -p $T
nm() { (cd $REPO/src/cmd/plz/$1/build && $EMU -r $WEGA_ROOT /bin/nm $2) > $T/$2.nm; }
if [ $N = plzsys ]; then
	nm sys plzsys
	L="/usr/bin/plzsys=$WEGA_ROOT/usr/bin/plzsys:$T/plzsys.nm"
else
	nm cg plzcg; nm cg plzcg2.ov; nm cg plzcg3.ov
	L="/usr/bin/plzcg=$WEGA_ROOT/usr/bin/plzcg:$T/plzcg.nm /usr/lib/plzcg2=$WEGA_ROOT/usr/lib/plzcg2:$T/plzcg2.ov.nm /usr/lib/plzcg3=$WEGA_ROOT/usr/lib/plzcg3:$T/plzcg3.ov.nm"
fi
Z8K_COVER=$T/cov python3 $REPO/host/recon/corpusrun.py --show $N > /dev/null 2>&1
python3 $REPO/host/tools/execcov.py "$@" $L $T/cov
if [ -n "$COVKEEP" ]; then mkdir -p $COVKEEP; cp $T/* $COVKEEP/; fi
rm -rf $T

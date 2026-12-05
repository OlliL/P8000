#!/bin/sh
# Prints the path of a complete root of WEGA 3.1 for this host (the one place that knows how to get it; checkall.sh,
# "libc.py table" and everything else that needs the whole root call this).
# Linux: the root as it is (WEGA_ROOT, WEGA, or ../tmp/wega31_root of the repository).
# macOS: the file system of the checkout is case-insensitive: getty and GETTY, init and INIT (two names of one i-node, the
# Makefile links them) are one name there, so the root of the checkout holds getty and init only (restored once from the floppy
# w31root4: python3 host/tools/wegafs.py extract ../tmp/wega31_disks/w31root4.raw DIR, then etc/getty and etc/init into the
# root; this script stops when they are missing). A copy on the case-sensitive work volume (host/tools/macvol.sh; copied with
# ditto, which keeps the hard links, the set-user-id bits are set again) gets GETTY and INIT as hard links of getty and init.
# It is made once and made again when the root of the checkout is newer.
HERE=`cd "\`dirname "$0"\`" && pwd`
W=${WEGA_ROOT:-${WEGA:-$HERE/../../../tmp/wega31_root}}
if [ "`uname -s`" != Darwin ]; then
	echo $W
	exit 0
fi
# a root that is complete as it is (case-sensitive, with the four names): the work copy itself
if [ -e $W/etc/getty ] && [ -e $W/etc/GETTY ] && [ -e $W/etc/init ] && [ -e $W/etc/INIT ] && [ ! -e $W/ETC ]; then
	echo $W
	exit 0
fi
if [ ! -f $W/etc/getty ] || [ ! -f $W/etc/init ]; then
	echo "wegaroot: etc/getty or etc/init is missing in $W: restore them once from the floppy w31root4 (python3 host/tools/wegafs.py extract ../tmp/wega31_disks/w31root4.raw DIR; copy DIR/getty and DIR/init to $W/etc)" >&2
	exit 1
fi
VOL=`sh $HERE/macvol.sh` || { echo "wegaroot: cannot prepare the work volume" >&2; exit 1; }
D=$VOL/wega31_root
if [ -f $D/.complete ] && [ -z "`find $W -newer $D/.complete 2>/dev/null | head -1`" ]; then
	echo $D
	exit 0
fi
echo "wegaroot: making the complete root $D" >&2
rm -rf $D
ditto $W $D || exit 1	# ditto keeps the hard links (ex, vi, view, edit ...; cp -pR on macOS makes copies) but drops set-user-id
(cd $W && find . -type f \( -perm -4000 -o -perm -2000 \) -print) | while read f; do
	chmod `stat -f %Mp%Lp $W/$f` $D/$f || exit 1
done
for f in getty init; do
	U=`echo $f | tr a-z A-Z`
	rm -f $D/etc/$U && ln $D/etc/$f $D/etc/$U || exit 1
done
touch $D/.complete
echo $D

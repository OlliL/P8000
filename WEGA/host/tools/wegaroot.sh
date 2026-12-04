#!/bin/sh
# Prints the path of a complete root of WEGA 3.1 for this host (the one place that knows how to get it; checkall.sh,
# libcmatrix.py and everything else that needs the whole root call this).
# Linux: the root as it is (WEGA_ROOT, WEGA, or ../tmp/wega31_root of the repository).
# macOS: the file system of the checkout is case-insensitive, the copy of the root lost the files whose names differ only in
# case (getty and GETTY, init and INIT: two names of one i-node, the Makefile links them). A copy on the case-sensitive work
# volume (host/tools/macvol.sh; copied with ditto, which keeps the hard links) gets them from the floppy w31root4 (host/tools/wegafs.py), the second name as a hard link of
# the first. It is made once and made again when the root of the checkout is newer.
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
VOL=`sh $HERE/macvol.sh` || { echo "wegaroot: cannot prepare the work volume" >&2; exit 1; }
D=$VOL/wega31_root
if [ -f $D/.complete ] && [ -z "`find $W -newer $D/.complete 2>/dev/null | head -1`" ]; then
	echo $D
	exit 0
fi
echo "wegaroot: making the complete root $D" >&2
rm -rf $D $D.disk
ditto $W $D || exit 1	# ditto keeps the hard links (ex, vi, view, edit ...; cp -pR on macOS makes copies)
if [ ! -e $D/etc/getty ] || [ ! -e $D/etc/init ]; then
	FL=$W/../wega31_disks/w31root4.raw
	[ -f $FL ] || { echo "wegaroot: $FL is missing (getty, init)" >&2; exit 1; }
	python3 $HERE/wegafs.py extract $FL $D.disk > /dev/null || exit 1
	for f in getty init; do
		cp -p $D.disk/$f $D/etc/$f || exit 1
		U=`echo $f | tr a-z A-Z`
		rm -f $D/etc/$U && ln $D/etc/$f $D/etc/$U || exit 1
	done
	rm -rf $D.disk
fi
touch $D/.complete
echo $D

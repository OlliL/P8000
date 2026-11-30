#!/bin/sh
# macOS only: makes sure the work volume of checkall/corpora is mounted and prints its mount point.
# The volume is an APFS image, case-sensitive (the corpus store holds Makefile and makefile) and mounted noatime (the guest
# clock is 1989: a host that updates atime on reading breaks find -atime in man.dbmgr, mandbmgr then loops without end).
# Environment: WEGA_VOL_IMG (default ~/.cache/wega/wegacs.sparseimage), WEGA_VOL_MNT (default /private/tmp/wega_cs),
# WEGA_VOL_SIZE (default 60g, the image is sparse: it only takes what it holds).
#   macvol.sh                prints the mount point of the persistent volume (it holds the corpus store)
#   macvol.sh scratch [NAME] makes and mounts a fresh volume of its own for the work directory of one checkall run (image
#                            ~/.cache/wega/scratch.NAME.sparseimage on /private/tmp/wega_scratch/NAME; one that is mounted is kept
#                            as it is), prints the mount point
#   macvol.sh drop [NAME]    detaches that volume and deletes its image (seconds; rm -rf of 10 GB of small files takes 10 minutes)
MODE=${1:-persistent}
IMG=${WEGA_VOL_IMG:-$HOME/.cache/wega/wegacs.sparseimage}
MNT=${WEGA_VOL_MNT:-/private/tmp/wega_cs}
SIZE=${WEGA_VOL_SIZE:-60g}
if [ "$MODE" = scratch ] || [ "$MODE" = drop ]; then
	N=${2:-default}
	IMG=`dirname "$IMG"`/scratch.$N.sparseimage
	MNT=`dirname "$MNT"`/wega_scratch/$N	# not beside the persistent volume: the root of every volume is i-node 2, the guest pwd would take the wrong one
	if [ "$MODE" = drop ]; then
		i=0
		while mount | grep -q " on $MNT ("; do
			hdiutil detach -quiet "$MNT" >/dev/null 2>&1 || { [ $i -ge 5 ] && hdiutil detach -quiet -force "$MNT" >&2; }
			i=$((i + 1)); [ $i -ge 10 ] && break
			mount | grep -q " on $MNT (" && sleep 1
		done
		mount | grep -q " on $MNT (" && { echo "macvol: cannot detach $MNT" >&2; exit 1; }
		rm -f "$IMG"; rmdir "$MNT" "`dirname "$MNT"`" 2>/dev/null
		exit 0
	fi
fi
if ! mount | grep -q " on $MNT ("; then
	[ "$MODE" = scratch ] && rm -f "$IMG"	# an image that is not mounted is a leftover
	if [ ! -f "$IMG" ]; then
		mkdir -p "`dirname "$IMG"`"
		hdiutil create -quiet -size $SIZE -type SPARSE -fs 'Case-sensitive APFS' -volname wega_cs "$IMG" >&2 || exit 1
	fi
	mkdir -p "$MNT"
	hdiutil attach -quiet -nobrowse -noverify -mountpoint "$MNT" "$IMG" >&2 || exit 1
fi
mount | grep " on $MNT (" | grep -q noatime || mount -u -o noatime "$MNT" >&2 || exit 1
echo "$MNT"

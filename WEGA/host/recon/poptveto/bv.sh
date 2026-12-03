#!/bin/sh
# bv.sh "EXTRA CFLAGS": spopt of vc with extra switches into OLDROOT/lib/vc/spopt (restore: cp spopt.vc.orig back)
REPO=`cd "\`dirname "$0"\`/../../.." && pwd`; . "$REPO/host/tools/paths.sh"
S=/tmp/claude-1000/-mnt-share-cvs-P8000/6b8d4c9d-ace2-40e9-b4e5-33a880fd019b/scratchpad
O=${O:-$OLDROOT}; W=$WEGA_ROOT; E=$REPO/host/z8k-emu/z8k-emu
rm -rf $S/pb; mkdir -p $S/pb $S/wbin; sh $REPO/host/tools/wbin.sh $S/wbin $W $O $E
mkdir -p $S/pb/src/cmd/cc $S/pb/src/lib; cp -r $REPO/src/cmd/cc/popt $S/pb/src/cmd/cc/popt; cp $REPO/src/lib/libc-v5.a $S/pb/src/lib/
cd $S/pb/src/cmd/cc/popt && rm -f build/segvc/*.o build/segvc/spopt
PATH=$S/wbin:$PATH make -s build/segvc/spopt CFLAGS="-O $1" 2>&1 | tail -3
ls -l build/segvc/spopt && cp build/segvc/spopt $O/lib/vc/spopt

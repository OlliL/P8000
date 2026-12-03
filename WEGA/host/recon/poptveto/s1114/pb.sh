#!/bin/sh
# pb.sh NAME "DEFINES": spopt of vc with the segvc defines replaced by DEFINES (from the working tree) into $S/o_NAME
REPO=`cd "\`dirname "$0"\`/../../../.." && pwd`; . "$REPO/host/tools/paths.sh"
S=/tmp/SCRATCH
O=$OLDROOT; W=$WEGA_ROOT; E=$REPO/host/z8k-emu/z8k-emu
name=$1; B=$S/pb_$name
rm -rf $B $S/o_$name; mkdir -p $B/src/cmd/cc $B/src/lib
[ -d $S/wbin ] || sh $REPO/host/tools/wbin.sh $S/wbin $W $O $E
cp -r $REPO/src/cmd/cc/popt $B/src/cmd/cc/popt; cp $REPO/src/lib/libc-v5.a $B/src/lib/
cd $B/src/cmd/cc/popt && { [ -z "$PSED" ] || sed -i "$PSED" z21.c; } && { [ -z "$PPY" ] || python3 $PPY z21.c; } && sed -i "/segvc\/spopt:/,+1s|-DSPOPT [^\"]*\"|-DSPOPT $2\"|" Makefile && rm -f build/segvc/*.o build/segvc/spopt
PATH=$S/wbin:$PATH make -s build/segvc/spopt 2>&1 | grep -i "error\|undefined" | head -5
[ -f build/segvc/spopt ] || { echo "no build"; exit 1; }
cp -a $O $S/o_$name && cp build/segvc/spopt $S/o_$name/lib/vc/spopt && echo "built o_$name"

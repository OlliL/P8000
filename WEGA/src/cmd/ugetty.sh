# ugetty.sh IN OUT: OUT is getty (IN) without its output, as WEGA's /etc/UGETTY: the 8 calls of puts and putchr in main and
# getname (calr, 2 bytes each: the prompt and the echo of erase and of the line end) replaced by nop (%8D07). The original
# UGETTY is the binary getty patched in this way (the same SCCS line, the same size, these 16 bytes differ).
#
# The offsets are those of the byte-identical getty. The script first checks that the 16 bytes there are the 8 calls of
# that getty; a getty that changed fails here instead of giving a broken UGETTY. The shipped build does not use the
# script: it compiles getty.c with -DUGETTY (src/cmd/Makefile). Only dd, echo and cmp: it also runs on WEGA.
in=$1
out=$2
offs="728 894 1082 1088 1092 1112 1116 1138"
rm -f $out.calls $out.want
for o in $offs; do
	dd if=$in bs=1 skip=$o count=2 >> $out.calls 2>/dev/null
done
echo '\0337\013\0337\0104\0337\0242\0337\0245\0337\0247\0337\0261\0337\0263\0337\0276\c' > $out.want
if cmp -s $out.calls $out.want; then :; else
	echo "ugetty.sh: $in has not the 8 calls of puts and putchr at the offsets of the original getty" 1>&2
	rm -f $out.calls $out.want
	exit 1
fi
rm -f $out.calls $out.want $out
p=0
for o in $offs; do
	dd if=$in bs=1 skip=$p count=`expr $o - $p` >> $out 2>/dev/null
	echo '\0215\07\c' >> $out
	p=`expr $o + 2`
done
dd if=$in bs=1 skip=$p >> $out 2>/dev/null
chmod 755 $out

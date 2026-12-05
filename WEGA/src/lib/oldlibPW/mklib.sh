#!/bin/sh
# mklib.sh LIB AR OBJ...: the archive LIB with the members OBJ in this order, each named after its module (NAME/0_n.o: NAME.o;
# ../libPW/build/nonseg/NAME.o: NAME.o).
lib=$1; ar=$2; shift 2
d=$lib.d
rm -rf $d $lib
mkdir $d
names=
for o in "$@"; do
	case $o in
	../libPW/build/nonseg/*) n=`basename $o` ;;
	*) n=`dirname $o`.o ;;
	esac
	cp $o $d/$n || exit 1
	names="$names $n"
done
(cd $d && $ar r ../`basename $lib` $names) || exit 1
rm -rf $d

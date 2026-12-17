# mkcrt0.sh NAME  - write the start-up file of the program NAME to the standard output
#
# crt0.s.in is the start-up code of the system; crt0.list gives for every program the three
# things that differ: the text behind the jump, the revision and the SCCS stamp (build time).
# A pad field of - means: no jump and no text in front of the code (codgen, scodgen).
# Field 6 of crt0.list gives the template: empty for crt0.s.in, scrt0 for scrt0.s.in (the start-up code
# of the segmented programs and of ps, pstat, yacc; it has no jump and no text). Field 7 is the segment of
# _environ in the template (scrt0 only: 2 for segmented programs, 0 for ps and pstat). Field 6 stamp1: crt0.s.in with the
# stamp in front of the word %0000 in the data (an older start-up: mkstr, ex and the others of 11/82, see crt0list.py).
# Field 6 old: the externs of an older /lib/crt0.o (dfilter): one per line, __callex, _exit, the common _environ, _main
# (the order of its symbol table).
# Field 6 zilog: the start-up of the programs of Zilog (1981: uimage, plz, plzsys, plzcg, as): main returns into _exit
# itself (call _exit), no __callex.
# Field 6 blank: the stamp without "Rev : ", revision and time as blanks of the list (LOAD, a binary of Zilog patched).
# The list is made from the original programs by host/tools/crt0list.py. An empty stamp means that the
# program has no stamp in the data.
# Fields of crt0.list are separated by a tab; lines with # are comments.
# NAME can be the short one of a crt0-NAME.s that would be longer than 14 characters (DIRSIZ) with the name of the program.
dir=`dirname $0`
name=$1
case $name in
diff3p)	name=diff3prog ;;
prenv)	name=printenv ;;
spout)	name=spellout ;;
ttycfg)	name=ttyconfig ;;
esac
line=`grep "^$name	" $dir/crt0.list | head -1`
if [ -z "$line" ]
then
	echo "mkcrt0: $1 is not in crt0.list" >&2
	exit 1
fi
pad=`echo "$line" | cut -f2`
rev=`echo "$line" | cut -f3`
stamp=`echo "$line" | cut -f4`
kind=`echo "$line" | cut -f6`
envseg=`echo "$line" | cut -f7`
if [ "$kind" = "scrt0" ]
then
	# segmented start-up code: the same jump and pad text as crt0.s.in (field 2), the segment of _environ (field 7)
	src=`sed -e "s/PADTEXT/$pad/" -e "s/ENVSEG/$envseg/" $dir/scrt0.s.in`
	if [ "$pad" = "-" ]
	then
		# no jump and no text (gopt): the program starts with the code
		src=`echo "$src" | sed -e '/^	jr	L1$/d' -e '/^	.byte	"PADTEXT"/d' -e '/^L1:$/d' -e '/^	.byte	"-",/d'`
	fi
elif [ "$pad" = "-" ]
then
	# no pad text: the jump over the text (and the text) is dropped, the program starts with the code
	# (codgen, scodgen); the stamp rule below still applies
	src=`sed -e '/^	jr	L1$/d' -e '/^	.byte	"PADTEXT"/d' -e '/^L1:$/d' $dir/crt0.s.in`
else
	src=`sed -e "s/PADTEXT/$pad/" $dir/crt0.s.in`
fi
if [ "$kind" = "stamp1" ]
then
	# the stamp first, then the word
	src=`echo "$src" | sed -e '/^	.word	%0000$/d' -e '/STAMPTIME/a\\
	.word	%0000'`
fi
if [ "$kind" = "old" ]
then
	src=`echo "$src" | awk '$0 == "\t.extern\t__callex, _exit, _main" { print "\t.extern\t__callex"; print "\t.extern\t_exit"; next }
		$0 == "\t.comm\t2, _environ" { print; print "\t.extern\t_main"; next } { print }'`
fi
if [ "$kind" = "zilog" ]
then
	src=`echo "$src" | sed -e 's/^	.extern	__callex, _exit, _main$/	.extern	_exit, _main/' -e 's/^	call	__callex$/	call	_exit/'`
fi
if [ "$kind" = "blank" ]
then
	src=`echo "$src" | sed -e 's/"Rev : REVNUM"/"REVNUM"/'`
fi
if [ -z "$stamp" ]
then
	# no stamp: the line with the stamp is dropped
	echo "$src" | sed -e "/STAMPTIME/d"
else
	echo "$src" | sed -e "s/REVNUM/$rev/" -e "s;STAMPTIME;$stamp;"
fi

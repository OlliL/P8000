
# the empty line at the beginning of this script is important so WEGA executes it as bourne shell script, not csh - check execvp.c
#
# mkdirs.sh DIR ...: the directories with all above them, those that exist stay (the mkdir of WEGA has no -p)

r=0
for d in $*
do
	case $d in
	/*)	p=/ ;;
	*)	p= ;;
	esac
	for c in `echo $d | sed 's,/, ,g'`
	do
		p=$p$c
		if [ ! -d $p ]
		then
			mkdir $p 2>/dev/null
			if [ ! -d $p ]
			then
				echo "mkdirs.sh: cannot make $p" >&2
				r=1
			fi
		fi
		p=$p/
	done
done
exit $r

# shipar.sh ARCHIVE ARHDR.O MEMBER...: the archive of make shipped, made by ar (the same arguments as the mkar.sh of each
# library, whose header table ARHDR.O holds the sizes of the original members; it is not used here)
out=$1
shift
shift
rm -f $out
ar r $out $*

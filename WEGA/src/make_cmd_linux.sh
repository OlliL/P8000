REPO=`cd "\`dirname "$0"\`/.." && pwd`; . "$REPO/host/tools/paths.sh"
export PATH="$WBIN:${PATH}"
make $*

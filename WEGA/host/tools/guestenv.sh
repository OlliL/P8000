# Sourced (. guestenv.sh) before the emulator runs on a host whose default file system is case-insensitive (macOS): the guest's
# /tmp is then a directory on the case-sensitive work volume (host/tools/macvol.sh), or the cc driver's cc.N.s and cc.N.S are one
# file ("local ascii table overflow"), and the warnings about the working directory are off (it is the checkout). A caller that
# sets Z8K_TMPDIR itself (checkall.sh: one per run) keeps its own. Nothing on Linux.
if [ "`uname -s`" = Darwin ] && [ -z "$Z8K_TMPDIR" ]; then
	_G=${WEGA_VOL_MNT:-/private/tmp/wega_cs}/guesttmp
	if [ ! -d "$_G" ]; then
		_V=`sh "${GUESTENV_HERE:-\`dirname "$0"\`}/macvol.sh"` && mkdir -p "$_V/guesttmp" && _G=$_V/guesttmp
	fi
	Z8K_TMPDIR=$_G
	Z8K_NOCASEWARN=1
	export Z8K_TMPDIR Z8K_NOCASEWARN
fi

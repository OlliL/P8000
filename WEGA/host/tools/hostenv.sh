# Sourced (. hostenv.sh, $REPO set) by the scripts that run on the host: what a BSD host (macOS) lacks, for the PATH
# (host/tools/shim: timeout, touch -d, stat, wc, od). The root of WEGA is host/tools/wegaroot.sh, the emulator environment
# host/tools/guestenv.sh (through the emu of wbin.sh).
command -v timeout >/dev/null 2>&1 || PATH=$REPO/host/tools/shim:$PATH
export PATH

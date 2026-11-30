"""Corpus of sysgen (host/recon/corpusrun.py): the original csh script /etc/sysgen against src/cmd/sysgen.sh, at its place in the tree
(INSTALLED), on the cases of compare/sysgen/tests.txt. The script works in /usr/sys/conf of the tree and writes ../h/mdsize.h, ../h/ver.h,
../dev/LIB2 and builds the kernel with make (scc, sld): /usr/sys is a COPY in the layer over the tree (the files are written, a link
would write the tree; their times are made old, objects younger than sources, so that make builds only what a case changes: the
times of the copy would decide otherwise). The kernel and the boot program it makes are copied to the case directory afterwards (wega.out, boot.out): their
bytes are compared, with the headers of /usr/sys/h. vi (the first question) is not answered with y: no screen."""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'sysgen'
ORIG = 'etc/sysgen'
PROG = 'sysgen'
CANDIDATES = {'wega': 'src/cmd/sysgen.sh'}
INSTALLED = True
TIMEOUT = 900
ROOT_WRITES = ['usr/sys/']	# what the program writes into the tree: the kernel, the boot program and the headers it makes in the copy of /usr/sys
PRE = ['machine: user 0 0', 'machine: time 600000000',
       'host: mkdir -p $Z8K_OVERLAY/usr $Z8K_OVERLAY/tmp && cp -r $WEGA_ROOT/usr/sys $Z8K_OVERLAY/usr/sys && chmod -R u+w $Z8K_OVERLAY/usr/sys && find $Z8K_OVERLAY/usr/sys -exec touch -d "1989-01-01" {} + && find $Z8K_OVERLAY/usr/sys -name "*.o" -exec touch -d "1989-01-02" {} +']
def normalize(kind, text):
    """the path in the messages 'New wega : DIR/wega' and 'New boot : DIR/boot': the directory of the layer holds the name of the
    side and is cut by the old pwd after 64 characters; in /usr/sys/dev/LIB2 the dates of the members (ar_lib2)"""
    if kind == '/usr/sys/dev/LIB2':
        return ar_lib2(text)
    return re.sub(r'(New (?:wega|boot) : )\S*', r'\1DIR', text) if kind == 'output' else text


def ar_lib2(data):
    """the archive with the dates of its members set to 0: ar takes the date of a member from stat of the object, and that is
    the time of the host when the case compiled it (z8k-emu: `machine: time` fixes time(), not the times of the files;
    measured 2026-11-30: driver, the member ebio.o one second apart between the sides). The format: the magic 0xff65, then
    each member: name[14], date (4), uid, gid, mode (2), size (4), the data padded to an even length"""
    if data[:2] != b'\xffe':
        return data
    out, o = bytearray(data), 2
    while o + 26 <= len(out):
        out[o + 14:o + 18] = bytes(4)
        size = int.from_bytes(out[o + 22:o + 26], 'big')
        o += 26 + size + (size & 1)
    return bytes(out)


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), '/etc/sysgen', prefix=PRE)

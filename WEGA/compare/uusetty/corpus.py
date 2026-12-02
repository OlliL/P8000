"""Corpus of uusetty (host/recon/corpusrun.py): the original /usr/lib/uucp/uusetty against the build (src/cmd/uucp/setty.c:
WEGA's source written from the binary, shipped cc, /lib/libc.a), at its place in the tree (INSTALLED), on the cases of
compare/uusetty/tests.txt (host/recon/casefile.py). uusetty TTY ! takes a uucp line from init when nobody is logged in on
it (/etc/utmp): the line 2:..:/etc/UGETTY TTY SPEED of /etc/inittab is killed, init 2 runs, the line comes back.
Not in the corpus: every path that runs /etc/init (a speed found, or uusetty TTY SPEED), which would start init in the
emulator; the cases end before (no utmp, logged in, no line, speed 0)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'uusetty'
ORIG = 'usr/lib/uucp/uusetty'
PROG = 'uusetty'
CANDIDATES = {'wega': 'src/cmd/uucp/uusetty'}
INSTALLED = True
TIMEOUT = 60
ROOT_WRITES = ['etc/']

PRE = ['machine: time 600000000', 'machine: user 0 0']


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), '/usr/lib/uucp/uusetty', prefix=PRE)

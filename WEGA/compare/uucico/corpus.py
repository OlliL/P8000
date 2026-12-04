"""Corpus of uucico (host/recon/corpusrun.py): the original /usr/lib/uucp/uucico against the build (src/cmd/uucp: 3BSD
cico.c and the uucp modules with the changes of WEGA, shipped cc, /lib/libc.a), at its place in the tree (INSTALLED), on
the cases of compare/uucico/tests.txt (host/recon/casefile.py). uucico has no modem here: the cases are the flags, the
status check of a system and the lock/exit paths of a master call without a device.
Not in the corpus: a real call (device, modem), the slave handshake on a line (-r0 reads the line), -x (the debug lines hold pids)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'uucico'
ORIG = 'usr/lib/uucp/uucico'
PROG = 'uucico'
CANDIDATES = {'wega': 'src/cmd/uucp/uucico'}
INSTALLED = True
TIMEOUT = 60
ROOT_WRITES = ['usr/spool/uucp/', 'usr/lib/uucp/']

PRE = ['machine: time 600000000', 'machine: user 0 0', 'machine: pids']


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), '/usr/lib/uucp/uucico', prefix=PRE)

"""Corpus of str (host/recon/corpusrun.py): the original /usr/bin/str against the build (src/cmd/problems: str.c, getfield.c,
written from the binary; the shipped cc, libc-v12), on the cases of compare/str/tests.txt (host/recon/casefile.py): the man
pages (str.M, strfile.5) and the messages of the source. The answers are the standard input; the description ends with DEL
(the delimiter of that field). /usr/lib/problems/seqno and strfile are copies of the tree's files in the layer (ROOT_COPY), the
report NNN.prob is written there (ROOT_WRITES); the time and the process numbers of the guest are fixed (machine: time,
pids): the name of the temporary file and the date of the report."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'str'
ORIG = 'usr/bin/str'
PROG = 'str'
CANDIDATES = {'wega': 'src/cmd/problems/str'}
ALIASES = {'dtr': 'usr/bin/str'}
ROOT_COPY = ['usr/lib/problems/seqno', 'usr/lib/problems/strfile']
ROOT_WRITES = ['usr/lib/problems/', 'tmp/']
TIMEOUT = 60
PRE = ['machine: pids', 'machine: time 600000000', 'host: mkdir -p $Z8K_OVERLAY/tmp']


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'str', prefix=PRE)

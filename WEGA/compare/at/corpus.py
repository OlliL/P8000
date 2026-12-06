"""Corpus of at (host/recon/corpusrun.py): the original /usr/bin/at against the build (src/cmd/at.c: V7 at.c with the WEGA
changes, ccv0, libc-v11), on the cases of compare/at/tests.txt (host/recon/casefile.py): the man page (at.1) and the
paths of the source. The guest clock is 600000000 (Thu Jan 5 1989, 05:40 local); the memo file goes to /usr/spool/at in
the layer over the tree; the guest pids are fixed (the last field of the name is pid % 100)."""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'at'
ORIG = 'usr/bin/at'
PROG = 'at'
CANDIDATES = {'wega': 'src/cmd/at'}
TIMEOUT = 60
ROOT_WRITES = ['usr/spool/at/']


def normalize(name, data):
    """the cd line of a memo file holds the directory of the run"""
    if isinstance(data, bytes):
        return re.sub(rb'(?m)^cd /.*$', b'cd CASEDIR', data)
    return re.sub(r'(?m)^cd /.*$', 'cd CASEDIR', data)


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'at', prefix=['machine: time 600000000', 'machine: pids'])

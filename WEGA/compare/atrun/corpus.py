"""Corpus of atrun (host/recon/corpusrun.py): the original /usr/lib/atrun against the build (src/cmd/atrun.c: V7 atrun with
the edits of WEGA, ccv0, libc-v1), at its place in the tree (INSTALLED), on the cases of compare/atrun/tests.txt
(host/recon/casefile.py). atrun runs the jobs of /usr/spool/at whose time has come (names yy.ddd.hhmm.uu) and writes the
time to /usr/spool/at/lasttimedone; a job file whose mode is not 0440 is removed with a message."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'atrun'
ORIG = 'usr/lib/atrun'
PROG = 'atrun'
CANDIDATES = {'wega': 'src/cmd/atrun'}
INSTALLED = True
TIMEOUT = 60
ROOT_WRITES = ['usr/spool/at/']

PRE = ['machine: time 600000000', 'machine: user 0 0']


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), '/usr/lib/atrun', prefix=PRE)

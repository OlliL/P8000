"""Corpus of calprog (host/recon/corpusrun.py): the original /usr/lib/calprog against the build (src/cmd/calprog.c: System
III's, ccv0, libc-v1), on the cases of compare/calprog/tests.txt (host/recon/casefile.py): the egrep pattern of calendar for
the clock of the machine. main ends without exit: the exit status is not compared."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'calprog'
ORIG = 'usr/lib/calprog'
PROG = 'calprog'
CANDIDATES = {'wega': 'src/cmd/calprog'}
RC_UNDEFINED = True
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'calprog')

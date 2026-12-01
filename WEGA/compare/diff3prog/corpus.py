"""Corpus of diff3prog (host/recon/corpusrun.py): the original /usr/lib/diff3prog against the build (src/cmd/diff3prog.c:
System III's, ccv0, oldv7 stdio.h, libc-v1), on the cases of compare/diff3prog/tests.txt (host/recon/casefile.py). main ends
without exit: the exit status is not compared."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'diff3prog'
ORIG = 'usr/lib/diff3prog'
PROG = 'diff3prog'
CANDIDATES = {'wega': 'src/cmd/diff3prog'}
RC_UNDEFINED = True
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'diff3prog')

"""Corpus of cal (host/recon/corpusrun.py): the original /usr/bin/cal against the build (src/cmd/cal), on the cases of
compare/cal/tests.txt (host/recon/casefile.py): the man page (cal.1) and every message, option and path of the source (System III cal.c, ccv0)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'cal'
ORIG = 'usr/bin/cal'
PROG = 'cal'
CANDIDATES = {'wega': 'src/cmd/cal'}
TIMEOUT = 60
RC_UNDEFINED = True   # after "Bad argument" main ends without exit: the status is what main leaves in r2


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'cal 1983')

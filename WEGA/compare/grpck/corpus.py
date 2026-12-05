"""Corpus of grpck (host/recon/corpusrun.py): the original /usr/bin/grpck against the build (src/cmd/grpck), on the cases of
compare/grpck/tests.txt (host/recon/casefile.py): the man page (grpck.1M) and every message, option and path of the source (System III grpck.c, ccv0 PLZ)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'grpck'
ORIG = 'usr/bin/grpck'
PROG = 'grpck'
CANDIDATES = {'wega': 'src/cmd/grpck'}
TIMEOUT = 60
RC_UNDEFINED = True   # main of the original ends without exit: the status is what main leaves in r2


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'grpck t.in')

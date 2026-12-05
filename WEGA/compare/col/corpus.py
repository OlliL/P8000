"""Corpus of col (host/recon/corpusrun.py): the original /usr/bin/col against the build (src/cmd/col), on the cases of
compare/col/tests.txt (host/recon/casefile.py): the man page (col.1) and every message, option and path of the source (System III col.c, ccv0 PLZ)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'col'
ORIG = 'usr/bin/col'
PROG = 'col'
CANDIDATES = {'wega': 'src/cmd/col'}
TIMEOUT = 60
RC_UNDEFINED = True   # main of the original ends without exit: the status is what main leaves in r2


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'col')

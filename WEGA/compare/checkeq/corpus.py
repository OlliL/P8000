"""Corpus of checkeq (host/recon/corpusrun.py): the original /usr/bin/checkeq against the build (src/cmd/checkeq), on the cases of
compare/checkeq/tests.txt (host/recon/casefile.py): the man page (eqn.1) and every message, option and path of the source (System III checkeq.c, ccv1)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'checkeq'
ORIG = 'usr/bin/checkeq'
PROG = 'checkeq'
CANDIDATES = {'wega': 'src/cmd/checkeq'}
TIMEOUT = 60
RC_UNDEFINED = True   # main of the original ends without exit: the status is what main leaves in r2


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'checkeq t.in')

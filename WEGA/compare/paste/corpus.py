"""Corpus of paste (host/recon/corpusrun.py): the original /usr/bin/paste against the build (src/cmd/paste), on the cases of
compare/paste/tests.txt (host/recon/casefile.py): the man page (paste.1) and every message, option and path of the source (System III paste.c, ccv0)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'paste'
ORIG = 'usr/bin/paste'
PROG = 'paste'
CANDIDATES = {'wega': 'src/cmd/paste'}
TIMEOUT = 60
RC_UNDEFINED = True   # main of the original ends without exit: the status is what main leaves in r2


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'paste t.in')

"""Corpus of cut (host/recon/corpusrun.py): the original /usr/bin/cut against the build (src/cmd/cut), on the cases of
compare/cut/tests.txt (host/recon/casefile.py): the man page (cut.1) and every message, option and path of the source."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'cut'
ORIG = 'usr/bin/cut'
PROG = 'cut'
CANDIDATES = {'wega': 'src/cmd/cut'}
TIMEOUT = 60
RC_UNDEFINED = True   # main of the original ends without exit: the status is what main leaves in r2


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'cut -c1-3 t.in')

"""Corpus of look (host/recon/corpusrun.py): the original /usr/bin/look against the build (src/cmd/look.c: V7 look.c with the WEGA changes, ccv1, libc-v9), on the cases of
compare/look/tests.txt (host/recon/casefile.py): the man page (look.1) and the paths of the source."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'look'
ORIG = 'usr/bin/look'
PROG = 'look'
CANDIDATES = {'wega': 'src/cmd/look'}
TIMEOUT = 30
RC_UNDEFINED = True   # main ends with return without a value (V7)


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'look')

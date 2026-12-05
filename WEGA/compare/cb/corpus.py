"""Corpus of cb (host/recon/corpusrun.py): the original /usr/bin/cb against the build (src/cmd/cb), on the cases of
compare/cb/tests.txt (host/recon/casefile.py): the man page (cb.1) and every message, option and path of the source (System III cb.c, ccv0, libc-v1)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'cb'
ORIG = 'usr/bin/cb'
PROG = 'cb'
CANDIDATES = {'wega': 'src/cmd/cb'}
TIMEOUT = 60
RC_UNDEFINED = True   # main of the original ends without exit


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'cb')

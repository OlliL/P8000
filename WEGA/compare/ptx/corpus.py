"""Corpus of ptx (host/recon/corpusrun.py): the original /usr/bin/ptx against the build (src/cmd/ptx), on the cases of
compare/ptx/tests.txt (host/recon/casefile.py): the man page (ptx.1) and every message, option and path of the source (System III ptx.c with the eign of WEGA, ccv0 PLZ, libc-v1)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'ptx'
ORIG = 'usr/bin/ptx'
PROG = 'ptx'
CANDIDATES = {'wega': 'src/cmd/ptx'}
TIMEOUT = 60
RC_UNDEFINED = True   # main of the original ends without exit


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'ptx')

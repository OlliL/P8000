"""Corpus of checkcw (host/recon/corpusrun.py): the original /usr/bin/checkcw against the build (src/cmd/checkcw), on the cases of
compare/checkcw/tests.txt (host/recon/casefile.py): the man page (checkcw.1) and every message, option and path of the source (System III checkcw.c, ccv1, libc-v9)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'checkcw'
ORIG = 'usr/bin/checkcw'
PROG = 'checkcw'
CANDIDATES = {'wega': 'src/cmd/checkcw'}
TIMEOUT = 60
RC_UNDEFINED = True   # main of the original ends without exit


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'checkcw')

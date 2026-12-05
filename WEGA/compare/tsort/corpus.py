"""Corpus of tsort (host/recon/corpusrun.py): the original /usr/bin/tsort against the build (src/cmd/tsort), on the cases of
compare/tsort/tests.txt (host/recon/casefile.py): the man page (tsort.1) and every message, option and path of the source (System III tsort.c, ccvm, the shipped libc)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'tsort'
ORIG = 'usr/bin/tsort'
PROG = 'tsort'
CANDIDATES = {'wega': 'src/cmd/tsort'}
TIMEOUT = 60
RC_UNDEFINED = True   # main of the original ends without exit


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'tsort')

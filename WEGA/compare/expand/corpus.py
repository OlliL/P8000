"""Corpus of expand (host/recon/corpusrun.py): the original /usr/bin/expand against the build (src/cmd/expand), on the cases of
compare/expand/tests.txt (host/recon/casefile.py): the man page (expand.1) and every message, option and path of the source (2BSD expand.c, ccv0)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'expand'
ORIG = 'usr/bin/expand'
PROG = 'expand'
CANDIDATES = {'wega': 'src/cmd/expand'}
TIMEOUT = 60
RC_UNDEFINED = True   # main ends without exit: the status is what main leaves in r2


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'expand t.in')

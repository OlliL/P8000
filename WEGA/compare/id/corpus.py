"""Corpus of id (host/recon/corpusrun.py): the original /usr/bin/id against the build (src/cmd/id), on the cases of
compare/id/tests.txt (host/recon/casefile.py): the man page (id.1) and every message, option and path of the source (System III id.c, ccv1, libc-v6)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'id'
ORIG = 'usr/bin/id'
PROG = 'id'
CANDIDATES = {'wega': 'src/cmd/id'}
TIMEOUT = 60
RC_UNDEFINED = True   # main of the original ends without exit


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'id')

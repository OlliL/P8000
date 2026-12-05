"""Corpus of pcat (host/recon/corpusrun.py): the original /usr/bin/pcat against the build (src/cmd/pcat), on the cases of
compare/pcat/tests.txt (host/recon/casefile.py): the man page (pcat.1) and every message, option and path of the source (System III pcat.c, ccv0p; the .z files are made by the original pack)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'pcat'
ORIG = 'usr/bin/pcat'
PROG = 'pcat'
CANDIDATES = {'wega': 'src/cmd/pcat'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'pcat t.in')

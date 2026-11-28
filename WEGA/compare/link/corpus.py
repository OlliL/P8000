"""Corpus of link (host/recon/corpusrun.py): the original /etc/link against the build (src/cmd/link.c), on the cases of
compare/link/tests.txt (host/recon/casefile.py): the man page (link.M) and every message, exit status and path of the source."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'link'
ORIG = 'etc/link'
PROG = 'link'
CANDIDATES = {'wega': 'src/cmd/link'}
TIMEOUT = 120


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'link')

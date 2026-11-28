"""Corpus of clri (host/recon/corpusrun.py): the original /etc/clri against the build (src/cmd/clri.c), on the cases of
compare/clri/tests.txt (host/recon/casefile.py): the man page (clri.M) and every message, exit status and path of the source."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'clri'
ORIG = 'etc/clri'
PROG = 'clri'
CANDIDATES = {'wega': 'src/cmd/clri'}
TIMEOUT = 120


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'clri')

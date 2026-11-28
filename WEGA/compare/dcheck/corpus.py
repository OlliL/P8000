"""Corpus of dcheck (host/recon/corpusrun.py): the original /etc/dcheck against the build (src/cmd/dcheck.c), on the cases of
compare/dcheck/tests.txt (host/recon/casefile.py): the man page (dcheck.M) and every message, exit status and path of the source."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'dcheck'
ORIG = 'etc/dcheck'
PROG = 'dcheck'
CANDIDATES = {'wega': 'src/cmd/dcheck'}
TIMEOUT = 120


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'dcheck')

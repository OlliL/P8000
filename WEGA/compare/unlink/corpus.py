"""Corpus of unlink (host/recon/corpusrun.py): the original /etc/unlink against the build (src/cmd/unlink.c), on the cases of
compare/unlink/tests.txt (host/recon/casefile.py): the man page (unlink.M) and every message, exit status and path of the source."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'unlink'
ORIG = 'etc/unlink'
PROG = 'unlink'
CANDIDATES = {'wega': 'src/cmd/unlink'}
TIMEOUT = 120


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'unlink')

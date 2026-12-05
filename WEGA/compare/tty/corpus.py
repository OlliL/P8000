"""Corpus of tty (host/recon/corpusrun.py): the original /usr/bin/tty against the build (src/cmd/tty), on the cases of
compare/tty/tests.txt (host/recon/casefile.py): the man page (tty.1) and every message, option and path of the source (System III tty.c, ccv0)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'tty'
ORIG = 'usr/bin/tty'
PROG = 'tty'
CANDIDATES = {'wega': 'src/cmd/tty'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'tty')

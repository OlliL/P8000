"""Corpus of xargs (host/recon/corpusrun.py): the original /usr/bin/xargs against the build (src/cmd/xargs), on the cases of
compare/xargs/tests.txt (host/recon/casefile.py): the man page (xargs.1) and every message, option and path of the source (System III xargs.c, ccv1)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'xargs'
ORIG = 'usr/bin/xargs'
PROG = 'xargs'
CANDIDATES = {'wega': 'src/cmd/xargs'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'xargs')

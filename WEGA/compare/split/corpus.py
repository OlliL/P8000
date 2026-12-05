"""Corpus of split (host/recon/corpusrun.py): the original /usr/bin/split against the build (src/cmd/split), on the cases of
compare/split/tests.txt (host/recon/casefile.py): the man page (split.1) and every message, option and path of the source (WEGA's split written from the binary on System III split.c, ccv0)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'split'
ORIG = 'usr/bin/split'
PROG = 'split'
CANDIDATES = {'wega': 'src/cmd/split'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'split t.in')

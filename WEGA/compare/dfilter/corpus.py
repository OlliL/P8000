"""Corpus of dfilter (host/recon/corpusrun.py): the original /usr/bin/dfilter against the build (src/cmd/dfilter), on the cases of
compare/dfilter/tests.txt (host/recon/casefile.py): the man page (dfilter.1) and every message of the source (written from the binary)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'dfilter'
ORIG = 'usr/bin/dfilter'
PROG = 'dfilter'
CANDIDATES = {'wega': 'src/cmd/dfilter'}
TIMEOUT = 60
INSTALLED = True   # the steps of sh -c call /usr/bin/dfilter: the candidate lies there in the layer


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'dfilter')

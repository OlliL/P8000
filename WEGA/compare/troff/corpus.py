"""Corpus of troff (host/recon/corpusrun.py): the original /usr/bin/troff against the build (src/cmd/text/troff.d: V7 troff
with the WEGA sccsids and changes; ccv0), on the cases of compare/troff/tests.txt (host/recon/casefile.py): the requests of the
manual (NROFF/TROFF User's Manual), the options and the messages of the source."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'troff'
ORIG = 'usr/bin/troff'
PROG = 'troff'
CANDIDATES = {'wega': 'src/cmd/text/troff.d/troff'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'troff')

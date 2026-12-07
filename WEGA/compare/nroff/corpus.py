"""Corpus of nroff (host/recon/corpusrun.py): the original /usr/bin/nroff against the build (src/cmd/text/roff.d: System III nroff 1.115
with the WEGA sccsids 2.1 07/08/83; ccvm), on the cases of compare/nroff/tests.txt (host/recon/casefile.py): the requests of the
manual (NROFF/TROFF User's Manual), the options and the messages of the source."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'nroff'
ORIG = 'usr/bin/nroff'
PROG = 'nroff'
CANDIDATES = {'wega': 'src/cmd/text/roff.d/nroff'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'nroff')

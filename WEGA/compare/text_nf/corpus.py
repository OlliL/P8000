"""Corpus of text_nf (host/recon/corpusrun.py): the original /usr/lib/text_nf against the build (src/cmd/backend: backend.c, 2.7 05/31/83: text without the filter),
at its place in the tree (INSTALLED), on the cases of compare/text_nf/tests.txt (host/recon/casefile.py). The clock is fixed (the
title page prints the time)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'text_nf'
ORIG = 'usr/lib/text_nf'
PROG = 'text_nf'
CANDIDATES = {'wega': 'src/cmd/backend/text_nf'}
INSTALLED = True
TIMEOUT = 60

PRE = ['machine: time 600000000']


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), '/usr/lib/text_nf', prefix=PRE)

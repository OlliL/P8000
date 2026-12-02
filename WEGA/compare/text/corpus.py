"""Corpus of text (host/recon/corpusrun.py): the original /usr/lib/text against the build (src/cmd/backend: backend.c, 2.7 03/23/83: the title page of 58 columns, -T runs stty),
at its place in the tree (INSTALLED), on the cases of compare/text/tests.txt (host/recon/casefile.py). The clock is fixed (the
title page prints the time)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'text'
ORIG = 'usr/lib/text'
PROG = 'text'
CANDIDATES = {'wega': 'src/cmd/backend/text'}
INSTALLED = True
TIMEOUT = 60

PRE = ['machine: time 600000000']


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), '/usr/lib/text', prefix=PRE)

"""Corpus of lp_ban (host/recon/corpusrun.py): the original /usr/lib/lp_ban against the build (src/cmd/backend: backend.c, 2.5 11/22/82 with the title page of the spooler (sitefile, a box of FROM/TO/FILE/TIME, the title in big letters)),
at its place in the tree (INSTALLED), on the cases of compare/lp_ban/tests.txt (host/recon/casefile.py). The clock is fixed (the
title page prints the time)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'lp_ban'
ORIG = 'usr/lib/lp_ban'
PROG = 'lp_ban'
CANDIDATES = {'wega': 'src/cmd/backend/lp_ban'}
INSTALLED = True
TIMEOUT = 60

PRE = ['machine: time 600000000']


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), '/usr/lib/lp_ban', prefix=PRE)

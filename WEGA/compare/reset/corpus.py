"""Corpus of reset (host/recon/corpusrun.py): the original /usr/bin/reset against the build (src/cmd/reset), on the cases of
compare/reset/tests.txt (host/recon/casefile.py): the man page (reset.1): on the console of the emulator (machine: console keep) the modes are
spoiled by stty, reset sets the login defaults, stty prints them."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'reset'
ORIG = 'usr/bin/reset'
PROG = 'reset'
CANDIDATES = {'wega': 'src/cmd/reset'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'reset')

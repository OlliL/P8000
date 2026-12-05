"""Corpus of tabs (host/recon/corpusrun.py): the original /usr/bin/tabs against the build (src/cmd/tabs), on the cases of
compare/tabs/tests.txt (host/recon/casefile.py): the man page (tabs.1) and every message of the source: the preset codes, repetitive and arbitrary
tabs, the file form, -T and +m; stdout is no terminal (the escape sequences go to a file)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'tabs'
ORIG = 'usr/bin/tabs'
PROG = 'tabs'
CANDIDATES = {'wega': 'src/cmd/tabs'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'tabs')

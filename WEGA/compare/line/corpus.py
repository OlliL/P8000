"""Corpus of line (host/recon/corpusrun.py): the original /usr/bin/line against the build (src/cmd/line), on the cases of
compare/line/tests.txt (host/recon/casefile.py): the man page (line.1) and the source: a line, EOF, long lines, binary bytes."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'line'
ORIG = 'usr/bin/line'
PROG = 'line'
CANDIDATES = {'wega': 'src/cmd/line'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'line')

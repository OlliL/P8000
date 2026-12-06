"""Corpus of csplit (host/recon/corpusrun.py): the original /usr/bin/csplit against the build (src/cmd/csplit), on the cases of
compare/csplit/tests.txt (host/recon/casefile.py): the man page (csplit.1) and every message and option of the source (System III csplit.c with the WEGA sccsid, ccvm, the shipped libc)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'csplit'
ORIG = 'usr/bin/csplit'
PROG = 'csplit'
CANDIDATES = {'wega': 'src/cmd/csplit'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'csplit')

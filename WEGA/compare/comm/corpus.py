"""Corpus of comm (host/recon/corpusrun.py): the original /usr/bin/comm against the build (src/cmd/comm), on the cases of
compare/comm/tests.txt (host/recon/casefile.py): the man page (comm.1) and every message, option and path of the source (System III comm.c, ccvm, the shipped libc)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'comm'
ORIG = 'usr/bin/comm'
PROG = 'comm'
CANDIDATES = {'wega': 'src/cmd/comm'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'comm')

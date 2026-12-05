"""Corpus of join (host/recon/corpusrun.py): the original /usr/bin/join against the build (src/cmd/join), on the cases of
compare/join/tests.txt (host/recon/casefile.py): the man page (join.1) and every message, option and path of the source (System III join.c, ccv0 PLZ, libc-v1)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'join'
ORIG = 'usr/bin/join'
PROG = 'join'
CANDIDATES = {'wega': 'src/cmd/join'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'join')

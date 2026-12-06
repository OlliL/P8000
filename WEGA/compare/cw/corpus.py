"""Corpus of cw (host/recon/corpusrun.py): the original /usr/bin/cw against the build (src/cmd/cw), on the cases of
compare/cw/tests.txt (host/recon/casefile.py): the man page (cw.1) and every message and option of the source (System III cw.c with the WEGA sccsid, the shipped cc, libc-v12)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'cw'
ORIG = 'usr/bin/cw'
PROG = 'cw'
CANDIDATES = {'wega': 'src/cmd/cw'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'cw')

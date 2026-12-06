"""Corpus of cu (host/recon/corpusrun.py): the original /usr/bin/cu against the build (src/cmd/cu), on the cases of
compare/cu/tests.txt (host/recon/casefile.py): the man page (cu.1) and every message and option of the source (Plexus cu.c with the changes of WEGA (3.6), -Dddt, the shipped cc, libc-v15)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'cu'
ORIG = 'usr/bin/cu'
PROG = 'cu'
CANDIDATES = {'wega': 'src/cmd/cu'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'cu')

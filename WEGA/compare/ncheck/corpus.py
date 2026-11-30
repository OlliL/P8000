"""Corpus of ncheck (host/recon/corpusrun.py): the original /etc/ncheck against the build (src/cmd/ncheck.c: System III
ncheck.c with the WEGA sccsid, the shipped cc, libc.a), on the cases of compare/ncheck/tests.txt (host/recon/casefile.py):
the man page (ncheck.M) and every message, exit status and branch of the source; file systems of host/tools/wegafs.py."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'ncheck'
ORIG = 'etc/ncheck'
PROG = 'ncheck'
CANDIDATES = {'wega': 'src/cmd/ncheck'}
TIMEOUT = 120


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'ncheck')

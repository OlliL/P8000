"""Corpus of awk (host/recon/corpusrun.py): the original /usr/bin/awk against the build (src/cmd/awk: the awk of V7 with the
WEGA sccsids; ccv1, libm, libc-v6), on the cases of compare/awk/tests.txt
(host/recon/casefile.py): the man page (the awk of V7) and every message of the source."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'awk'
ORIG = 'usr/bin/awk'
PROG = 'awk'
CANDIDATES = {'wega': 'src/cmd/awk/awk'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'awk')

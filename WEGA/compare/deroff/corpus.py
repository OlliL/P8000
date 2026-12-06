"""Corpus of deroff (host/recon/corpusrun.py): the original /usr/bin/deroff against the build (src/cmd/deroff), on the cases of
compare/deroff/tests.txt (host/recon/casefile.py): the man page (deroff.1) and every message and option of the source (System III deroff.c with the WEGA sccsid, ccv0, oldv7, libc-v1)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'deroff'
ORIG = 'usr/bin/deroff'
PROG = 'deroff'
CANDIDATES = {'wega': 'src/cmd/deroff'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'deroff')

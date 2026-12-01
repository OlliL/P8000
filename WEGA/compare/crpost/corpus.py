"""Corpus of crpost (host/recon/corpusrun.py): the original /usr/lib/cref/crpost against the build (src/cmd/cref/crpost.c:
System III's, ccv0, libc-v1), on the cases of compare/crpost/tests.txt (host/recon/casefile.py): the sorted output of cref
(fields split by tabs) printed with repeated leading fields left out; to stdout. main ends with exit() without an argument:
the exit status is not compared."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'crpost'
ORIG = 'usr/lib/cref/crpost'
PROG = 'crpost'
CANDIDATES = {'wega': 'src/cmd/cref/crpost'}
RC_UNDEFINED = True
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'crpost')

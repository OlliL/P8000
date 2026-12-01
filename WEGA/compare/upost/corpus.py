"""Corpus of upost (host/recon/corpusrun.py): the original /usr/lib/cref/upost against the build (src/cmd/cref/upost.c:
System III's, ccv0, libc-v1), on the cases of compare/upost/tests.txt (host/recon/casefile.py): the lines of the files
(key TAB rest) whose key is not on the line before or after; to stdout. main ends with exit() without an argument: the exit
status is not compared."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'upost'
ORIG = 'usr/lib/cref/upost'
PROG = 'upost'
CANDIDATES = {'wega': 'src/cmd/cref/upost'}
RC_UNDEFINED = True
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'upost')

"""Corpus of hyphen (host/recon/corpusrun.py): the original /usr/bin/hyphen against the build (src/cmd/hyphen), on the cases of
compare/hyphen/tests.txt (host/recon/casefile.py): the man page (hyphen.1) and every message, option and path of the source (System III hyphen.c, ccv1, libc-v4 with putchar)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'hyphen'
ORIG = 'usr/bin/hyphen'
PROG = 'hyphen'
CANDIDATES = {'wega': 'src/cmd/hyphen'}
TIMEOUT = 60
RC_UNDEFINED = True   # main ends without exit after the last file


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'hyphen t.in')

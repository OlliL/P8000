"""Corpus of error (host/recon/corpusrun.py): the original /usr/bin/error against the build (src/cmd/error), on the cases of
compare/error/tests.txt (host/recon/casefile.py): the man page (error.1) and every message and option of the source (the 4BSD error with richieccom of 4.1cBSD and unquote of WEGA, ccv1 (errorsubr.c ccv1l), oldv7, libc-v16)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'error'
ORIG = 'usr/bin/error'
PROG = 'error'
CANDIDATES = {'wega': 'src/cmd/error/error'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'error')

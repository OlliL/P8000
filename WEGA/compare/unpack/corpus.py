"""Corpus of unpack (host/recon/corpusrun.py): the original /usr/bin/unpack against the build (src/cmd/unpack), on the cases of
compare/unpack/tests.txt (host/recon/casefile.py): the man page (unpack.1) and every message, option and path of the source (System III unpack.c, ccv0p; the .z files are made by the original pack)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'unpack'
ORIG = 'usr/bin/unpack'
PROG = 'unpack'
CANDIDATES = {'wega': 'src/cmd/unpack'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'unpack t.in')

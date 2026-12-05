"""Corpus of uniq (host/recon/corpusrun.py): the original /usr/bin/uniq against the build (src/cmd/uniq), on the cases of
compare/uniq/tests.txt (host/recon/casefile.py): the man page (uniq.1) and every message, option and path of the source (System III uniq.c, ccvm, the shipped libc)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'uniq'
ORIG = 'usr/bin/uniq'
PROG = 'uniq'
CANDIDATES = {'wega': 'src/cmd/uniq'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'uniq')

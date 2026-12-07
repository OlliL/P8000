"""Corpus of mmchek (host/recon/corpusrun.py): the original /usr/bin/mmchek against the build (src/cmd/text/mmchek.d: System III
chekl.l and chekmain.c; lex, the shipped cc, libl, libc-v8), on the cases of compare/mmchek/tests.txt (host/recon/casefile.py):
the man page (mmchek.1) and every message of chekl.l and chekmain.c."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'mmchek'
ORIG = 'usr/bin/mmchek'
PROG = 'mmchek'
CANDIDATES = {'wega': 'src/cmd/text/mmchek.d/mmchek'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'mmchek t.in')

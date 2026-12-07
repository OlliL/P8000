"""Corpus of bcheck (host/recon/corpusrun.py): the original /usr/bin/bcheck against the build (src/cmd/bcheck.c, written from
the binary; ccv1, the shipped libcisam, libc-v9), on the cases of compare/bcheck/tests.txt (host/recon/casefile.py): its usage
text and the messages of the source. The C-ISAM files come from data/ (made by data/mkisam.c with the shipped cc and
libcisam: good 60 records, big 101; magic, short, node and rec are damaged copies); the answers are the standard input or
-n, -y; the repaired files are compared."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'bcheck'
ORIG = 'usr/bin/bcheck'
PROG = 'bcheck'
CANDIDATES = {'wega': 'src/cmd/bcheck'}
TIMEOUT = 120


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'bcheck')

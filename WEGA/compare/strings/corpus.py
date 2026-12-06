"""Corpus of strings (host/recon/corpusrun.py): the original /usr/bin/strings against the build (src/cmd/strings.c: 3BSD strings.c for s.out, ccvm), on the cases of
compare/strings/tests.txt (host/recon/casefile.py): the man page (strings.1) and the paths of the source."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'strings'
ORIG = 'usr/bin/strings'
PROG = 'strings'
CANDIDATES = {'wega': 'src/cmd/strings'}
TIMEOUT = 30
RC_UNDEFINED = True   # main ends without exit (3BSD)


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'strings')

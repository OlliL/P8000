"""Corpus of apropos (host/recon/corpusrun.py): the original /usr/bin/apropos against the build (src/cmd/apropos.c: 3BSD apropos.c with the WEGA sccsid, ccv0, oldv7, libc-v11), on the cases of
compare/apropos/tests.txt (host/recon/casefile.py): the man page (apropos.1) and the paths of the source."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'apropos'
ORIG = 'usr/bin/apropos'
PROG = 'apropos'
CANDIDATES = {'wega': 'src/cmd/apropos'}
TIMEOUT = 30
INSTALLED = True   # apropos reads /usr/lib/whatis of the tree


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), '/usr/bin/apropos')

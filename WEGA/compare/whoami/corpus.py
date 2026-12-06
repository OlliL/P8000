"""Corpus of whoami (host/recon/corpusrun.py): the original /usr/bin/whoami against the build (src/cmd/whoami.c: 4BSD whoami.c with the WEGA sccsid, ccvm, libc), on the cases of
compare/whoami/tests.txt (host/recon/casefile.py): the man page (whoami.1) and the paths of the source."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'whoami'
ORIG = 'usr/bin/whoami'
PROG = 'whoami'
CANDIDATES = {'wega': 'src/cmd/whoami'}
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'whoami')

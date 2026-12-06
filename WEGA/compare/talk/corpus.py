"""Corpus of talk (host/recon/corpusrun.py): the original /usr/bin/talk against the build (src/cmd/talk.c: V7 write.c with the WEGA sccsid and a handshake, ccv0, oldv7, libc-v1), on the cases of
compare/talk/tests.txt (host/recon/casefile.py): the man page (talk.1) and the paths of the source."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'talk'
ORIG = 'usr/bin/talk'
PROG = 'talk'
CANDIDATES = {'wega': 'src/cmd/talk'}
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'talk', prefix=['machine: time 600000000'])

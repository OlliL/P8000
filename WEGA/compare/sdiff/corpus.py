"""Corpus of sdiff (host/recon/corpusrun.py): the original /usr/bin/sdiff against the build (src/cmd/sdiff), on the cases of
compare/sdiff/tests.txt (host/recon/casefile.py): the man page (sdiff.1) and every message, option and path of the source (System III sdiff.c, ccv0 PLZ, libc-v1 with popen 0_2 in front)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'sdiff'
ORIG = 'usr/bin/sdiff'
PROG = 'sdiff'
CANDIDATES = {'wega': 'src/cmd/sdiff'}
TIMEOUT = 60
RC_UNDEFINED = True   # main of the original ends without exit


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'sdiff')

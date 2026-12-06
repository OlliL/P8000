"""Corpus of getNAME (host/recon/corpusrun.py): the original /usr/bin/getNAME against the build (src/cmd/getNAME.c: 2.9BSD getNAME.c with the WEGA sccsid, ccv0, oldv7, libc-v11), on the cases of
compare/getNAME/tests.txt (host/recon/casefile.py): the man page (getNAME.1) and the paths of the source."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'getNAME'
ORIG = 'usr/bin/getNAME'
PROG = 'getNAME'
CANDIDATES = {'wega': 'src/cmd/getNAME'}
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'getNAME')

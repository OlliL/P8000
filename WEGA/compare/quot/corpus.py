"""Corpus of quot (host/recon/corpusrun.py): the original /usr/bin/quot against the build (src/cmd/quot.c: V7 quot.c with
the WEGA changes, ccvm), on the cases of compare/quot/tests.txt (host/recon/casefile.py): the man page (quot.1) and the
paths of the source. The file systems are images made by host/tools/wegafs.py."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'quot'
ORIG = 'usr/bin/quot'
PROG = 'quot'
CANDIDATES = {'wega': 'src/cmd/quot'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'quot')

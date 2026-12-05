"""Corpus of mesg (host/recon/corpusrun.py): the original /usr/bin/mesg against the build (src/cmd/mesg), on the cases of
compare/mesg/tests.txt (host/recon/casefile.py): the man page (mesg.1) and every message, option and path of the source (System III mesg.c, ccv0; the console of the machine is the terminal)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'mesg'
ORIG = 'usr/bin/mesg'
PROG = 'mesg'
CANDIDATES = {'wega': 'src/cmd/mesg'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'mesg')

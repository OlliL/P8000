"""Corpus of uuclean (host/recon/corpusrun.py): the original /usr/lib/uucp/uuclean against the build (src/cmd/uucp:
32V uuclean.c and sdmail.c, the shipped cc), on the cases of compare/uuclean/tests.txt (host/recon/casefile.py): the
files of the case directory (-d.) whose names begin with a prefix (-p) and whose ctime is older than -n hours are removed;
the clock of the machine lies after (time 2000000000) or before (time 600000000) the ctime of the files the case makes."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'uuclean'
ORIG = 'usr/lib/uucp/uuclean'
PROG = 'uuclean'
CANDIDATES = {'wega': 'src/cmd/uucp/uuclean'}
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'uuclean')

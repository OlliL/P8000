"""Corpus of uimage (host/recon/corpusrun.py): the original /usr/bin/uimage against the build (src/cmd/plz/uimage, ztoc.1.c
written from the binary, ccv0 without -O), on the cases of compare/uimage/tests.txt (host/recon/casefile.py): zobj files made
by the original plzsys and plzcg (the test modules of host/recon/plzcat.d, segmented and not) and by as -z (PLZ/ASM), -v, -o,
and the messages of the command line."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'uimage'
ORIG = 'usr/bin/uimage'
PROG = 'uimage'
CANDIDATES = {'wega': 'src/cmd/plz/uimage/uimage'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'uimage')

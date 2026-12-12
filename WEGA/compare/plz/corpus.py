"""Corpus of plz (host/recon/corpusrun.py): the original /usr/bin/plz against the build (src/cmd/plz/nplz.c written from
the binary, ccv0 without -O), on the cases of compare/plz/tests.txt (host/recon/casefile.py): the driver over the original
cpp, plzsys, plzcg, uimage, as and ld of the tree: compile, link, -v, -c, -z, -t, -L, -E, -P, -D, -I, -U, -l, -e, -o, .s, .z,
.t and capital suffixes, and its messages."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'plz'
ORIG = 'usr/bin/plz'
PROG = 'plz'
CANDIDATES = {'wega': 'src/cmd/plz/plz'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'plz')

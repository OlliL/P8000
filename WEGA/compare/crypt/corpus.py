"""Corpus of crypt (host/recon/corpusrun.py): the original /usr/bin/crypt against the build (src/cmd/crypt), on the cases of
compare/crypt/tests.txt (host/recon/casefile.py): the man page (crypt.1) and every message, option and path of the source (System III crypt.c, ccv0p; the key by /usr/lib/makekey of the tree)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'crypt'
ORIG = 'usr/bin/crypt'
PROG = 'crypt'
CANDIDATES = {'wega': 'src/cmd/crypt'}
TIMEOUT = 60
INSTALLED = True   # the steps of sh -c call /usr/bin/crypt: the candidate lies there in the layer


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'crypt key')

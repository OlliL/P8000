"""Corpus of spellin (host/recon/corpusrun.py): the original /usr/bin/spellin against the build (src/cmd/spell/spellin), on the cases of
compare/spellin/tests.txt (host/recon/casefile.py): the man page (spellin.1) and every message, option and path of the source (System III spellin.c, ccv0)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'spellin'
ORIG = 'usr/bin/spellin'
PROG = 'spellin'
CANDIDATES = {'wega': 'src/cmd/spell/spellin'}
TIMEOUT = 60
INSTALLED = True   # the steps of sh -c call /usr/bin/spellin: the candidate lies there in the layer


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'spellin')

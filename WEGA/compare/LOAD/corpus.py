"""Corpus of LOAD (host/recon/corpusrun.py): the original /usr/bin/LOAD against the build (src/cmd/comm.d), on the cases of
compare/LOAD/tests.txt (host/recon/casefile.py): the man page (load.1) and COMM of the Dienstprogramme A and every message of the source (written from the binary)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'LOAD'
ORIG = 'usr/bin/LOAD'
PROG = 'LOAD'
CANDIDATES = {'wega': 'src/cmd/comm.d/LOAD'}
TIMEOUT = 60
INSTALLED = True   # the steps of sh -c call /usr/bin/LOAD: the candidate lies there in the layer


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'LOAD')

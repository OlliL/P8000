"""Corpus of objdu (host/recon/corpusrun.py): the original /usr/bin/objdu against the build (src/cmd/objdu), on the cases of
compare/objdu/tests.txt (host/recon/casefile.py): the man page (objdu.1) and every message of the source (written from the binary)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'objdu'
ORIG = 'usr/bin/objdu'
PROG = 'objdu'
CANDIDATES = {'wega': 'src/cmd/objdu'}
TIMEOUT = 60
INSTALLED = True   # the steps of sh -c call /usr/bin/objdu: the candidate lies there in the layer


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'objdu')

"""Corpus of objhdr (host/recon/corpusrun.py): the original /usr/bin/objhdr against the build (src/cmd/objhdr), on the cases of
compare/objhdr/tests.txt (host/recon/casefile.py): the man page (objhdr.1) and every message of the source (written from the binary)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'objhdr'
ORIG = 'usr/bin/objhdr'
PROG = 'objhdr'
CANDIDATES = {'wega': 'src/cmd/objhdr'}
TIMEOUT = 60
INSTALLED = True   # the steps of sh -c call /usr/bin/objhdr: the candidate lies there in the layer


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'objhdr')

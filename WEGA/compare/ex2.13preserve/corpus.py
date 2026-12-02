"""Corpus of ex2.13preserve (host/recon/corpusrun.py): the original /usr/lib/ex2.13preserve against the build (src/cmd/ex:
expreserve.c of Plexus with the WEGA sccsid, ccv0 without -O, libc-v11), at its place in the tree (INSTALLED), on the cases
of compare/ex2.13preserve/tests.txt (host/recon/casefile.py). expreserve saves the editor buffers of /tmp (Ex*) to
/usr/preserve and mails their owners; with no argument it saves the buffer on its standard input."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'ex2.13preserve'
ORIG = 'usr/lib/ex2.13preserve'
PROG = 'ex2.13preserve'
CANDIDATES = {'wega': 'src/cmd/ex/ex2.13preserve'}
INSTALLED = True
TIMEOUT = 60
ROOT_WRITES = ['usr/preserve/', 'tmp/']

PRE = ['machine: time 600000000']


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), '/usr/lib/ex2.13preserve', prefix=PRE)

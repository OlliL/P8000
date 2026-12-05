"""Corpus of unget (host/recon/corpusrun.py): the original /usr/bin/unget against src/cmd/sccs/unget, at its place in the tree
(INSTALLED), on the cases of compare/unget/tests.txt (System III sccs/src/unget.c, ccv1, comobj, libPW-v1). The SCCS files are made in the
case by admin, get and delta of the tree (the user is root: they need a user in the password file); the clock is fixed."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'unget'
ORIG = 'usr/bin/unget'
PROG = 'unget'
CANDIDATES = {'wega': 'src/cmd/sccs/unget'}
INSTALLED = True
TIMEOUT = 120

PRE = ['machine: user 0 0', 'machine: time 600000000', 'host: mkdir -p $Z8K_OVERLAY/tmp']


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), '/usr/bin/unget', prefix=PRE)

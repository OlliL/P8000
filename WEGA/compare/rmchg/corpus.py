"""Corpus of rmchg (host/recon/corpusrun.py): the original /usr/bin/rmchg against src/cmd/sccs/rmchg, at its place in the tree
(INSTALLED), on the cases of compare/rmchg/tests.txt (System III sccs/src/rmchg.c, ccv1, comobj, libPW-v1). The SCCS files are made in the
case by admin, get and delta of the tree (the user is root: they need a user in the password file); the clock is fixed."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'rmchg'
ORIG = 'usr/bin/rmchg'
PROG = 'rmchg'
CANDIDATES = {'wega': 'src/cmd/sccs/rmchg'}
INSTALLED = True
TIMEOUT = 120

PRE = ['machine: user 0 0', 'machine: time 600000000', 'host: mkdir -p $Z8K_OVERLAY/tmp']


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), '/usr/bin/rmchg', prefix=PRE)

"""Corpus of get (host/recon/corpusrun.py): the original /usr/bin/get against src/cmd/sccs/get, at its place in the tree
(INSTALLED), on the cases of compare/get/tests.txt (System III sccs/src/get.c, ccv1, comobj, the shipped libPW, libc-v9). The SCCS files are made in the
case by admin, get and delta of the tree (the user is root: they need a user in the password file); the clock is fixed."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'get'
ORIG = 'usr/bin/get'
PROG = 'get'
CANDIDATES = {'wega': 'src/cmd/sccs/get'}
INSTALLED = True
TIMEOUT = 120

PRE = ['machine: user 0 0', 'machine: time 600000000', 'host: mkdir -p $Z8K_OVERLAY/tmp']


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), '/usr/bin/get', prefix=PRE)

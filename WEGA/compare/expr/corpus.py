"""Corpus of expr (host/recon/corpusrun.py): the original /usr/bin/expr against the build (src/cmd/expr), on the cases of
compare/expr/tests.txt (host/recon/casefile.py): the man page (expr.1) and every message and operator of the source (V7 expr.y with the
%union and the fixes of WEGA, yacc, ccvm, the shipped libc)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'expr'
ORIG = 'usr/bin/expr'
PROG = 'expr'
CANDIDATES = {'wega': 'src/cmd/expr'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'expr')

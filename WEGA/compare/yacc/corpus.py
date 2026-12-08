"""Corpus of yacc (host/recon/corpusrun.py): the original /usr/bin/yacc against the build (src/cmd/yacc: y1.c .. y4.c of
System III with the WEGA sccsids; sccv1, slibc-v11), on the cases of compare/yacc/tests.txt (host/recon/casefile.py):
grammars with the options -v (y.output), -d (y.tab.h), the skeleton /usr/lib/yaccpar of the tree, the conflicts and the
messages of the grammar reader (error, errori, errorc, errorii)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'yacc'
ORIG = 'usr/bin/yacc'
PROG = 'yacc'
CANDIDATES = {'wega': 'src/cmd/yacc/yacc'}
TIMEOUT = 120


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'yacc')

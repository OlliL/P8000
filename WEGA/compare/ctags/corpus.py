"""Corpus of ctags (host/recon/corpusrun.py): the original /usr/bin/ctags against the build (src/cmd/ctags: 3BSD ctags.c with the
Fortran part of Zilog, ftags.lex written from the tables of the binary, yywrap.c; ccv1, libc-v9), on the cases of
compare/ctags/tests.txt (host/recon/casefile.py): the man page (ctags.1) and every message and path of the sources. -u runs
mv, fgrep and sort by system(): the tools of the tree."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'ctags'
ORIG = 'usr/bin/ctags'
PROG = 'ctags'
CANDIDATES = {'wega': 'src/cmd/ctags/ctags'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'ctags')

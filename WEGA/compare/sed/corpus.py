"""Corpus of sed (host/recon/corpusrun.py): the original /usr/bin/sed against the build (src/cmd/sed: System III sed0.c,
sed1.c, sed.h with the WEGA sccsids and <regexp.h>; ccvm, /lib/libc.a), on the cases of compare/sed/tests.txt
(host/recon/casefile.py): the man page (sed.1) and every message of the source."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'sed'
ORIG = 'usr/bin/sed'
PROG = 'sed'
CANDIDATES = {'wega': 'src/cmd/sed/sed'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'sed')

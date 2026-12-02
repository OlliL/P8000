"""Corpus of lint1 (host/recon/corpusrun.py): the original /usr/lib/lint1 against the build (src/cmd/lint: System III's
mip and lerror.c, msgbuf.c, lint.c with the WEGA sccsids, ccv1, libc-v9), at its place in the tree (INSTALLED);
the cases (compare/lint1/tests.txt, host/recon/casefile.py) run the script /usr/bin/lint, which runs the lint1 of the tree
and then lint1 on the intermediate file: the checks across files (arguments, values, multiple definitions, library)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'lint1'
ORIG = 'usr/lib/lint1'
PROG = 'lint1'
CANDIDATES = {'wega': 'src/cmd/lint/lint1'}
INSTALLED = True
TIMEOUT = 120
ROOT_WRITES = ['tmp/']

PRE = ['machine: pids']


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), '/usr/bin/lint', prefix=PRE)

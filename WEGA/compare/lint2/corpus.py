"""Corpus of lint2 (host/recon/corpusrun.py): the original /usr/lib/lint2 against the build (src/cmd/lint: System III's
lpass2.c, lerror2.c, msgbuf2.c, mip/messages.c with the WEGA sccsids, ccv1, libc-v9), at its place in the tree (INSTALLED);
the cases (compare/lint2/tests.txt, host/recon/casefile.py) run the script /usr/bin/lint, which runs the lint1 of the tree
and then lint2 on the intermediate file: the checks across files (arguments, values, multiple definitions, library)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'lint2'
ORIG = 'usr/lib/lint2'
PROG = 'lint2'
CANDIDATES = {'wega': 'src/cmd/lint/lint2'}
INSTALLED = True
TIMEOUT = 120
ROOT_WRITES = ['tmp/']

PRE = ['machine: pids']


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), '/usr/bin/lint', prefix=PRE)

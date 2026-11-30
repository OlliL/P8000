"""Corpus of kdb (host/recon/corpusrun.py): the original /etc/kdb against the build (src/cmd/kdb.c: written from the
binary, ccvm, libc-v8), on the cases of compare/kdb/tests.txt (host/recon/casefile.py): the arguments and the errors; the
emulator has no /dev/kmem, so a run with a valid argument ends at its open."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'kdb'
ORIG = 'etc/kdb'
PROG = 'kdb'
CANDIDATES = {'wega': 'src/cmd/kdb'}
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'kdb')

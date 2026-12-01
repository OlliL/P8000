"""Corpus of upkeep (host/recon/corpusrun.py): the original /etc/upkeep against the build (src/cmd/upkeep.c: written from
the binary, ccv0p, libc-v7), on the cases of compare/upkeep/tests.txt (host/recon/casefile.py): every flag (i, l, d, f, s,
m with add, change, delete, correct) on a directory d of the case, the answers on stdin, and the messages of the checks.
Every case runs as root (upkeep changes modes and owners) with fixed process numbers (the temporary files /tmp/upk.a*).
Not in the corpus: two flags in two arguments (-l -d: the dispatch loops for ever, KNOWLEDGE.md), the end of the input in
the question of -s (ask loops for ever), other owners (the files of a case all belong to the user of the case)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'upkeep'
ORIG = 'etc/upkeep'
PROG = 'upkeep'
CANDIDATES = {'wega': 'src/cmd/upkeep'}
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'upkeep')

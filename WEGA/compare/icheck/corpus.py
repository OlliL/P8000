"""Corpus of icheck (host/recon/corpusrun.py): the original /etc/icheck against the build (src/cmd/icheck.c: V7 icheck.c
as WEGA changed it, ccv1, libc-v6), on the cases of compare/icheck/tests.txt (host/recon/casefile.py): file system images
of host/tools/wegafs.py, compared after the run (-s writes the free list)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'icheck'
ORIG = 'etc/icheck'
PROG = 'icheck'
CANDIDATES = {'wega': 'src/cmd/icheck'}
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'icheck')

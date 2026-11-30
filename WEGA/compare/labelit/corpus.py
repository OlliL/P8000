"""Corpus of labelit (host/recon/corpusrun.py): the original /etc/labelit against the build (src/cmd/labelit.c: System III
labelit.c as WEGA changed it, ccv1, libc-v16.a), on the cases of compare/labelit/tests.txt (host/recon/casefile.py): the
man page (labelit.M) and every message, exit status and branch of the source; the images it reads and writes in the case
directory (a file system of host/tools/wegafs.py, a tape: a file named rmt*)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'labelit'
ORIG = 'etc/labelit'
PROG = 'labelit'
CANDIDATES = {'wega': 'src/cmd/labelit'}
TIMEOUT = 120


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'labelit')

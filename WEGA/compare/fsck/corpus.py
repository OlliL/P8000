"""Corpus of fsck (host/recon/corpusrun.py): the original /etc/fsck against the build (src/cmd/fsck.c: the Plexus fsck.c
as WEGA changed it, ccvm, libc.a), on the cases of compare/fsck/tests.txt (host/recon/casefile.py): file system images
of host/tools/wegafs.py, compared after the run; -f writes /tmp/fsck.err."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'fsck'
ORIG = 'etc/fsck'
PROG = 'fsck'
CANDIDATES = {'wega': 'src/cmd/fsck'}
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'fsck')

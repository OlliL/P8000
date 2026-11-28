"""Corpus of chroot (host/recon/corpusrun.py): the original /etc/chroot against the build (src/cmd/chroot.c), on the cases of
compare/chroot/tests.txt (host/recon/casefile.py): the man page (chroot.M) and every message, exit status and path of the source."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'chroot'
ORIG = 'etc/chroot'
PROG = 'chroot'
CANDIDATES = {'wega': 'src/cmd/chroot'}
TIMEOUT = 120


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'chroot')

"""Corpus of umount (host/recon/corpusrun.py): the original /etc/umount against the build (src/cmd/umount.c: System III
umount.c with the SCCS line of WEGA, ccv1, libc-v9.a), on the cases of compare/umount/tests.txt (host/recon/casefile.py):
the man page (umount.M) and every message, exit status and path of the source; the table /etc/mnttab it rewrites (a copy
in the layer over the tree, ROOT_COPY). A file system to unmount: an image of the case (wegafs.py) as md4, mounted by the
original /etc/mount in a step before."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'umount'
ORIG = 'etc/umount'
PROG = 'umount'
CANDIDATES = {'wega': 'src/cmd/umount'}
TIMEOUT = 60
ROOT_COPY = ['etc/mnttab']	# umount writes it anew


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'umount')

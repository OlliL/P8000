"""Corpus of mount (host/recon/corpusrun.py): the original /etc/mount against the build (src/cmd/mount.c: System III
mount.c as WEGA changed it, ccv1, libc-v6.a), on the cases of compare/mount/tests.txt (host/recon/casefile.py): the man
page (mount.M) and every message, exit status and path of the source; the table /etc/mnttab it rewrites (a copy in the
layer over the tree, ROOT_COPY). A file system to mount: an image of the case (wegafs.py) as md4."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'mount'
ORIG = 'etc/mount'
PROG = 'mount'
CANDIDATES = {'wega': 'src/cmd/mount'}
TIMEOUT = 60
ROOT_COPY = ['etc/mnttab']	# mount writes it anew


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'mount')

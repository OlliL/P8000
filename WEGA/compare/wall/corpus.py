"""Corpus of wall (host/recon/corpusrun.py): the original /etc/wall against the build (src/cmd/wall.c: V7 wall.c with the
SCCS line of WEGA, ccv0 with the PLZ order, libc-v1.a), on the cases of compare/wall/tests.txt (host/recon/casefile.py): the
man page (wall.M) and every message, exit status and path of the source. The terminals of the users are image files
(machine: device ttyN image:FILE), /etc/utmp is made by the case in the layer over the tree (host/tools/mkutmp.py)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'wall'
ORIG = 'etc/wall'
PROG = 'wall'
CANDIDATES = {'wega': 'src/cmd/wall'}
TIMEOUT = 60
INSTALLED = True	# called as /etc/wall from the shell step (no-terminal)


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'wall', prefix=['machine: time 600000000'])

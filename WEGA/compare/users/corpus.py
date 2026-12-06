"""Corpus of users (host/recon/corpusrun.py): the original /usr/bin/users against the build (src/cmd/users.c:
4BSD users.c with the WEGA sccsid, ccv0, oldv7, libc-v1), on the cases of compare/users/tests.txt (host/recon/casefile.py):
the man page (users.1) and the paths of the source."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'users'
ORIG = 'usr/bin/users'
PROG = 'users'
CANDIDATES = {'wega': 'src/cmd/users'}
TIMEOUT = 30
RC_UNDEFINED = True   # main ends without exit (4BSD users.c): the status is a register left over


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'users')

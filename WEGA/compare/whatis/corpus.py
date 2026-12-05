"""Corpus of whatis (host/recon/corpusrun.py): the original /usr/bin/whatis against the build (src/cmd/whatis), on the cases of
compare/whatis/tests.txt (host/recon/casefile.py): the man page (whatis of Berkeley) and every message, option and path of the source (2BSD whatis.c, ccv0)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'whatis'
ORIG = 'usr/bin/whatis'
PROG = 'whatis'
CANDIDATES = {'wega': 'src/cmd/whatis'}
TIMEOUT = 60
INSTALLED = True   # whatis reads /usr/lib/whatis of the tree
RC_UNDEFINED = True   # main of the original ends without exit: the status is what main leaves in r2


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), '/usr/bin/whatis')

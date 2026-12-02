"""Corpus of fwtmp (host/recon/corpusrun.py): the original /usr/lib/acct/fwtmp against the build (src/cmd/acct/fwtmp.c:
System III's with the WEGA sccsid, ccv1r, libc-v10), on the cases of compare/fwtmp/tests.txt (host/recon/casefile.py):
fwtmp [-ic]: utmp records binary to text (default), text to binary (-ic), text to text (-i)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'fwtmp'
ORIG = 'usr/lib/acct/fwtmp'
PROG = 'fwtmp'
CANDIDATES = {'wega': 'src/cmd/acct/fwtmp'}
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'fwtmp')

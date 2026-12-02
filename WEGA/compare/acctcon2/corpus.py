"""Corpus of acctcon2 (host/recon/corpusrun.py): the original /usr/lib/acct/acctcon2 against the build (src/cmd/acct/acctcon2.c:
System III's with the WEGA sccsid, ccv1r, libc-v10), on the cases of compare/acctcon2/tests.txt (host/recon/casefile.py):
acctcon2: ctmp lines (dev, uid, name, prime, nonprime connect seconds, start) on stdin become tacct records (binary) on stdout."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'acctcon2'
ORIG = 'usr/lib/acct/acctcon2'
PROG = 'acctcon2'
CANDIDATES = {'wega': 'src/cmd/acct/acctcon2'}
RC_UNDEFINED = True
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'acctcon2')

"""Corpus of acctdisk (host/recon/corpusrun.py): the original /usr/lib/acct/acctdisk against the build (src/cmd/acct/acctdisk.c:
System III's, ccv1r, libc-v13), on the cases of compare/acctdisk/tests.txt (host/recon/casefile.py): lines "uid<TAB>login<TAB>
blocks" on stdin become tacct records (binary) on stdout. main ends without exit: the exit status is not compared."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'acctdisk'
ORIG = 'usr/lib/acct/acctdisk'
PROG = 'acctdisk'
CANDIDATES = {'wega': 'src/cmd/acct/acctdisk'}
RC_UNDEFINED = True
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'acctdisk')

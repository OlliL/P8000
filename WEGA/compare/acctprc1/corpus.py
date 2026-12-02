"""Corpus of acctprc1 (host/recon/corpusrun.py): the original /usr/lib/acct/acctprc1 against the build (src/cmd/acct/acctprc1.c:
System III's with the WEGA sccsid, ccv1r, libc-v10, lib/a.a; not byte-identical yet), on the cases of compare/acctprc1/tests.txt (host/recon/casefile.py):
acctprc1 [ctmp]: pacct records on stdin become ptmp lines (uid, name, prime/nonprime cpu, kcore) on stdout."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'acctprc1'
ORIG = 'usr/lib/acct/acctprc1'
PROG = 'acctprc1'
CANDIDATES = {'wega': 'src/cmd/acct/acctprc1'}
RC_UNDEFINED = True
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'acctprc1')

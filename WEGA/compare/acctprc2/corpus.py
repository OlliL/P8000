"""Corpus of acctprc2 (host/recon/corpusrun.py): the original /usr/lib/acct/acctprc2 against the build (src/cmd/acct/acctprc2.c:
System III's with the WEGA sccsid, ccv1r, libc-v10, lib/a.a; not byte-identical yet), on the cases of compare/acctprc2/tests.txt (host/recon/casefile.py):
acctprc2: ptmp lines on stdin become tacct records (binary) per uid on stdout."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'acctprc2'
ORIG = 'usr/lib/acct/acctprc2'
PROG = 'acctprc2'
CANDIDATES = {'wega': 'src/cmd/acct/acctprc2'}
RC_UNDEFINED = True
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'acctprc2')

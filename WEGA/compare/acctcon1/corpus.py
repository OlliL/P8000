"""Corpus of acctcon1 (host/recon/corpusrun.py): the original /usr/lib/acct/acctcon1 against the build (src/cmd/acct/acctcon1.c:
System III's with the WEGA sccsid 1.4, ccv1, lib/a1.a, libc-v9; not byte-identical yet: the pnpsplit of WEGA reads a holidays file),
on the cases of compare/acctcon1/tests.txt (host/recon/casefile.py): wtmp records on stdin become ctmp lines on stdout."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'acctcon1'
ORIG = 'usr/lib/acct/acctcon1'
PROG = 'acctcon1'
CANDIDATES = {'wega': 'src/cmd/acct/acctcon1'}
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'acctcon1')

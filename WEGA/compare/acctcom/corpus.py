"""Corpus of acctcom (host/recon/corpusrun.py): the original /usr/lib/acct/acctcom against the build (src/cmd/acct/acctcom.c:
System III's with the WEGA sccsid and getgrnam, ccv1, lib/a1.a, libc-v4), on the cases of compare/acctcom/tests.txt
(host/recon/casefile.py): the man page (acctcom.1) and every option and message of the source."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'acctcom'
ORIG = 'usr/bin/acctcom'
PROG = 'acctcom'
CANDIDATES = {'wega': 'src/cmd/acct/acctcom'}
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'acctcom')

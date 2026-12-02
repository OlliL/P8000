"""Corpus of acctdusg (host/recon/corpusrun.py): the original /usr/lib/acct/acctdusg against the build (src/cmd/acct/acctdusg.c:
System III's with the WEGA sccsid, ccv1r, libc-v10, lib/a.a; not byte-identical yet), on the cases of compare/acctdusg/tests.txt (host/recon/casefile.py):
acctdusg [-u file] [-p passwd]: file names on stdin, their blocks charged to the owner of the home directory they lie in."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'acctdusg'
ORIG = 'usr/lib/acct/acctdusg'
PROG = 'acctdusg'
CANDIDATES = {'wega': 'src/cmd/acct/acctdusg'}
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'acctdusg')

"""Corpus of acctcms (host/recon/corpusrun.py): the original /usr/lib/acct/acctcms against the build (src/cmd/acct/acctcms.c:
System III's with the WEGA sccsid, ccv1r, libc-v10, lib/a.a; not byte-identical yet), on the cases of compare/acctcms/tests.txt (host/recon/casefile.py):
acctcms [-acjns] [file ...]: the command summary of pacct records (or, -s, of cms records); -a ASCII report."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'acctcms'
ORIG = 'usr/lib/acct/acctcms'
PROG = 'acctcms'
CANDIDATES = {'wega': 'src/cmd/acct/acctcms'}
RC_UNDEFINED = True
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'acctcms')

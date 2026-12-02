"""Corpus of wtmpfix (host/recon/corpusrun.py): the original /usr/lib/acct/wtmpfix against the build (src/cmd/acct/wtmpfix.c:
System III's with the WEGA sccsid, ccv1q, libc-v10), on the cases of compare/wtmpfix/tests.txt (host/recon/casefile.py):
wtmpfix [file ...]: utmp records of the files (or stdin) to stdout, the times before a date change ("|", "{") adjusted; a bad record stops it."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'wtmpfix'
ORIG = 'usr/lib/acct/wtmpfix'
PROG = 'wtmpfix'
CANDIDATES = {'wega': 'src/cmd/acct/wtmpfix'}
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'wtmpfix')

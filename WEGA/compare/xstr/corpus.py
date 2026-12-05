"""Corpus of xstr (host/recon/corpusrun.py): the original /usr/bin/xstr against the build (src/cmd/xstr, xstr.c of Plexus
(UCB) with the WEGA sccsid; ccv0p with the bss in PLZ order, libc-v11.a), on the cases of compare/xstr/tests.txt
(host/recon/casefile.py): -c into the file strings (new, hashed, appended, suffixes), a single file (x.c and xs.c through
the temporary /tmp/xstr*), "-" for stdin, xstr alone (xs.c), -v, the escapes of strings and characters, comments, the
messages."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'xstr'
ORIG = 'usr/bin/xstr'
PROG = 'xstr'
CANDIDATES = {'wega': 'src/cmd/xstr'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'xstr -c a.c')

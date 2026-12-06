"""Corpus of script (host/recon/corpusrun.py): the original /usr/bin/script against the build (src/cmd/script.c: 3BSD script.c with the WEGA shell from /etc/passwd, ccv0, libc-v1), on the cases of
compare/script/tests.txt (host/recon/casefile.py): the man page (script.1) and the paths of the source."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'script'
ORIG = 'usr/bin/script'
PROG = 'script'
CANDIDATES = {'wega': 'src/cmd/script'}
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'script', prefix=['machine: time 600000000'])

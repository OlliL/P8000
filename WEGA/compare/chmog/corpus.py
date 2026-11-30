"""Corpus of chmog and chog (host/recon/corpusrun.py): the original /etc/chmog (its link /etc/chog) against the build
(src/cmd/chmog.c: written from the binary, ccv1, libc-v6), on the cases of compare/chmog/tests.txt
(host/recon/casefile.py): mode, owner and group of the files (ls -l of the original /bin/ls), the names and numbers of
users and groups, the usage of both names, an unknown name of the program (xchmog), the errors of chmod and chown."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'chmog'
ORIG = 'etc/chmog'
PROG = 'chmog'
ALIASES = {'chog': 'etc/chog', 'xchmog': 'etc/chmog'}	# chog the link; xchmog a name the program does not know
CANDIDATES = {'wega': 'src/cmd/chmog'}
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'chmog')

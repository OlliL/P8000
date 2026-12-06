"""Corpus of whois (host/recon/corpusrun.py): the original /usr/bin/whois against the build (src/cmd/whois.c, written from the
binary: no source of it in WEGA 3.1; ccvm, /lib/libc.a), on the cases of compare/whois/tests.txt (host/recon/casefile.py): the
man pages (whois.1, whois.5) and every message and path of the binary. /etc/whois, /etc/local and /etc/passwd are copies in the
layer (each case writes its own data base); -m writes /etc/whois anew and keeps the old one as /etc/owhois (whois.copy,
whois.temp and the lock file /etc/passwd.tmp are removed again). Every case runs as root with fixed process numbers."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'whois'
ORIG = 'usr/bin/whois'
PROG = 'whois'
CANDIDATES = {'wega': 'src/cmd/whois'}
TIMEOUT = 60
ROOT_COPY = ['etc/whois', 'etc/passwd']
ROOT_WRITES = ['etc/whois', 'etc/owhois', 'etc/whois.copy', 'etc/whois.temp', 'etc/passwd.tmp', 'etc/local', 'etc/w2/']
PRE = ['machine: user 0 0', 'machine: pids']


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'whois', prefix=PRE)

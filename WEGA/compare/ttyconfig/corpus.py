"""Corpus of ttyconfig (host/recon/corpusrun.py): the original /etc/ttyconfig against the build (src/cmd/ttyconfig.c:
written from the binary, ccvm, libc.a), on the cases of compare/ttyconfig/tests.txt (host/recon/casefile.py): the options,
the port lists and the errors; the emulator has no mdmctl (system call 62: every board reads as missing) and no tty of
the majors 8 and 23 in /dev, so every port is unknown."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'ttyconfig'
ORIG = 'etc/ttyconfig'
PROG = 'ttyconfig'
CANDIDATES = {'wega': 'src/cmd/ttyconfig'}
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'ttyconfig')

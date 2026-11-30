"""Corpus of setlp (host/recon/corpusrun.py): the original /etc/setlp against the build (src/cmd/setlp.c: written from
the binary, the shipped cc, libc-v12), on the cases of compare/setlp/tests.txt (host/recon/casefile.py): the options and
the errors; the emulator has no /dev/lp, so every run that gets past the options ends with "can't open device"."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'setlp'
ORIG = 'etc/setlp'
PROG = 'setlp'
CANDIDATES = {'wega': 'src/cmd/setlp'}
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'setlp')

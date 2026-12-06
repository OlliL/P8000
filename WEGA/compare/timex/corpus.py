"""Corpus of timex (host/recon/corpusrun.py): the original /usr/bin/timex against the build (src/cmd/timex), on the cases of
compare/timex/tests.txt (host/recon/casefile.py): the man page (timex.1) and every message and option of the source (System III sa/timex.c with the changes of WEGA, ccv1, libc-v9)."""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'timex'
ORIG = 'usr/bin/timex'
PROG = 'timex'
CANDIDATES = {'wega': 'src/cmd/timex'}
TIMEOUT = 60


def after_step(argv, rc, out, err, rd):
    """real, user and sys are times(2) of the emulator: the clock and the CPU time of the host, one tick more or less
    under load (the original against itself: UNSTABLE); the lines stay, their values are masked"""
    mask = lambda t: re.sub(r'^(real|user|sys)([ \t]+).*$', r'\1\2T', t, flags=re.M)
    return mask(out), mask(err)


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'timex')

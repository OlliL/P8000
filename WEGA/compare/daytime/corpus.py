"""Corpus of daytime (host/recon/corpusrun.py): the original /usr/bin/daytime against the build (src/cmd/daytime.c: 2BSD daytime.c with the WEGA sccsid and twelve quadrants, ccv0, oldv7, libc-v1), on the cases of
compare/daytime/tests.txt (host/recon/casefile.py): the man page (daytime.1) and the paths of the source."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'daytime'
ORIG = 'usr/bin/daytime'
PROG = 'daytime'
CANDIDATES = {'wega': 'src/cmd/daytime'}
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'daytime', prefix=['machine: time 600000000'])

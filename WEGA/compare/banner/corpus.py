"""Corpus of banner (host/recon/corpusrun.py): the original /usr/bin/banner against the build (src/cmd/banner), on the cases of
compare/banner/tests.txt (host/recon/casefile.py): the man page (banner.1) and every message, option and path of the source (System III banner.c, ccv0)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'banner'
ORIG = 'usr/bin/banner'
PROG = 'banner'
CANDIDATES = {'wega': 'src/cmd/banner'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'banner ABC')

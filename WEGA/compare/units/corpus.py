"""Corpus of units (host/recon/corpusrun.py): the original /usr/bin/units against the build (src/cmd/units, units.c of
System III with the WEGA changes; ccv1l, libc-v3 with fltioc 0_4), on the cases of compare/units/tests.txt
(host/recon/casefile.py): conversions with the table /usr/lib/units of the tree (prefixes, powers, quotients,
conformability), a table of the case (the argument), the dump (-), the messages."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'units'
ORIG = 'usr/bin/units'
PROG = 'units'
CANDIDATES = {'wega': 'src/cmd/units/units'}
TIMEOUT = 120


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'units')

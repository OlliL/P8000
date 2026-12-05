"""Corpus of spellout (host/recon/corpusrun.py): the original /usr/bin/spellout against the build (src/cmd/spell/spellout), on the cases of
compare/spellout/tests.txt (host/recon/casefile.py): the man page (spellout.1) and every message, option and path of the source (System III spellout.c, ccv0)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'spellout'
ORIG = 'usr/bin/spellout'
PROG = 'spellout'
CANDIDATES = {'wega': 'src/cmd/spell/spellout'}
TIMEOUT = 60
INSTALLED = True   # the steps of sh -c call /usr/bin/spellout: the candidate lies there in the layer


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'spellout')

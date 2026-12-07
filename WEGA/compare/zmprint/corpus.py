"""Corpus of zmprint (host/recon/corpusrun.py): the original /usr/bin/zmprint against the build (src/cmd/zmenu/zmprint.c,
written from the binary; ccv0, libc-v1), on the cases of compare/zmprint/tests.txt (host/recon/casefile.py): the man page
(mkmenu.1, dotmenu.5, menupath.5) and the messages of the source. zmprint reads no input. The date and time of the head
are masked."""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'zmprint'
ORIG = 'usr/bin/zmprint'
PROG = 'zmprint'
CANDIDATES = {'wega': 'src/cmd/zmenu/zmprint'}
TIMEOUT = 60
CLOCK = re.compile(r'[A-Z][a-z][a-z] [A-Z][a-z][a-z] [ 0-9][0-9]\.     \([0-9][0-9]:[0-9][0-9][^)]*\)')


def after_step(argv, rc, out, err, dir):
    if isinstance(out, bytes):
        return re.sub(CLOCK.pattern.encode(), b'Day Mon dd.     (hh:mm)', out), err
    return CLOCK.sub('Day Mon dd.     (hh:mm)', out), err


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'zmprint', prefix=('env: HOME=.',))

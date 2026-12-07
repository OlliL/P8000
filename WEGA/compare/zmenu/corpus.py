"""Corpus of zmenu (host/recon/corpusrun.py): the original /usr/bin/zmenu against the build (src/cmd/zmenu/zmenu.c, written from
the binary; ccv0, libcurses-v1, libtermlib-v1, libc-v1), on the cases of compare/zmenu/tests.txt (host/recon/casefile.py):
the man pages (zmenu.1, dotmenu.5, menupath.5) and the messages of the source. The date and time in the head are masked."""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'zmenu'
ORIG = 'usr/bin/zmenu'
PROG = 'zmenu'
CANDIDATES = {'wega': 'src/cmd/zmenu/zmenu'}
TIMEOUT = 60
CLOCK = re.compile(r'[A-Z][a-z][a-z] [A-Z][a-z][a-z] [ 0-9][0-9]\.     \([0-9][0-9]:[0-9][0-9][^)]*\)')


def after_step(argv, rc, out, err, dir):
    if isinstance(out, bytes):
        return re.sub(CLOCK.pattern.encode(), b'Day Mon dd.     (hh:mm)', out), err
    return CLOCK.sub('Day Mon dd.     (hh:mm)', out), err


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'zmenu',
                             prefix=('env: TERM=p8000-A', 'env: HOME=.'))

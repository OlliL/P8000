"""Corpus of vnews (host/recon/corpusrun.py): the original /usr/bin/vnews against the build (src/cmd/screen/vnews.c, written
from the binary; ccv0, libscreen-v1, libcurses-v1, libtermlib-v1, libc-v1), on the cases of compare/vnews/tests.txt
(host/recon/casefile.py): the man page (vnews.1), the help text (/usr/lib/screen/vnewshelp) and the messages of the source.
The items are those of the tree (/usr/lib/news: news, wega) and those a case puts into the layer (the layer's directory is
listed with the tree's); the modification times are those of the tree, so the date of the head of an item is masked."""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'vnews'
ORIG = 'usr/bin/vnews'
PROG = 'vnews'
CANDIDATES = {'wega': 'src/cmd/screen/vnews'}
TIMEOUT = 60
CLOCK = re.compile(r'[A-Z][a-z][a-z] [A-Z][a-z][a-z] [ 0-9][0-9] [0-9][0-9]:[0-9][0-9]:[0-9][0-9] [0-9]{4}')


def after_step(argv, rc, out, err, dir):
    if isinstance(out, bytes):
        return re.sub(CLOCK.pattern.encode(), b'Day Mon dd hh:mm:ss yyyy', out), err
    return CLOCK.sub('Day Mon dd hh:mm:ss yyyy', out), err


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'vnews', prefix=('env: TERM=p8000-A',))

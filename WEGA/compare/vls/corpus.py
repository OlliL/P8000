"""Corpus of vls (host/recon/corpusrun.py): the original /usr/bin/vls against the build (src/cmd/screen/vls.c, written from
the binary; ccv0, libscreen-v1, libcurses-v1, libtermlib-v1, libc-v1), on the cases of compare/vls/tests.txt
(host/recon/casefile.py): the man page (vls.1), the help text (/usr/lib/screen/vlshelp) and the messages of the source.
vls wants a terminal on its standard output (gtty): every case runs on the console of the machine (machine: console), the
keys are its standard input; the guest is the user doc (5) and the clock is fixed, so the owner and the dates of the long
listing are those of the case. Not in the corpus: the long listing of a directory (its size is that of the host's file
system)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'vls'
ORIG = 'usr/bin/vls'
PROG = 'vls'
CANDIDATES = {'wega': 'src/cmd/screen/vls'}
TIMEOUT = 60
IN_TMP = True
PRE = ('env: TERM=p8000-A', 'machine: user 5 0', 'machine: time 600000000')


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'vls', prefix=PRE)

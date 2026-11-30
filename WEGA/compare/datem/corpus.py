"""Corpus of datem (host/recon/corpusrun.py): the original /etc/datem against the build (src/cmd/datem.c: written from the
binary, ccv1, libc-v6), on the cases of compare/datem/tests.txt (host/recon/casefile.py): the date and time typed on
stdin (MM/DD/YY or DD-mon-YY, HH:MM), every message of the checks, and the argument datem gives /bin/date: in every
case /bin/date of the case's layer is a copy of the original /bin/echo, which prints it (MMDDhhmmYY).
Not in the corpus: the timeout (SIGALRM after 2 minutes of real time without input) and the end of the input (gets
returns NULL: datem clears the error and asks again, for ever in the time loop, where the alarm is off)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'datem'
ORIG = 'etc/datem'
PROG = 'datem'
CANDIDATES = {'wega': 'src/cmd/datem'}
TIMEOUT = 30
ROOT_FILES = ['bin/echo']	# copied by a host line into the layer as /bin/date


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'datem')

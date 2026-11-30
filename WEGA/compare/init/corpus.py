"""Corpus of init (host/recon/corpusrun.py): the original /etc/init against the build (src/cmd/init.c: System III init.c
as WEGA changed it, with ttytype.c and the termcap of libtermlib, ccv1, libc-v9.a and kill, setpgrp of libc.a: open, the
library differs), on the cases of compare/init/tests.txt (host/recon/casefile.py): what init does when it is not process
1: a new state for the running init (kill of process 1), the messages and exit statuses."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'init'
ORIG = 'etc/init'
PROG = 'init'
CANDIDATES = {'wega': 'src/cmd/init'}
TIMEOUT = 60


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'init')

"""Corpus of update (host/recon/corpusrun.py): the original /etc/update against the build (src/cmd/update.c: written from
the binary, ccv1, libc-v9.a), on the cases of compare/update/tests.txt (host/recon/casefile.py): the parent ends at once
with exit 0, the child stays (it ignores the signals 1 .. 19) until SIGKILL; the process numbers fixed (machine: pids)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'update'
ORIG = 'etc/update'
PROG = 'update'
CANDIDATES = {'wega': 'src/cmd/update'}
TIMEOUT = 60
INSTALLED = True	# the case calls it as /etc/update from a shell (the kill in the same step: a process of an earlier step is
				# not known to the emulator in the next one)


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'update')

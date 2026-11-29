"""Corpus of ps (host/recon/corpusrun.py): the original /bin/ps against the build. The cases are the blocks of
compare/ps/tests.txt (host/recon/casefile.py: the format; the default step is ps). The machine (the template dump of
tests.txt: the MMU table, the proc table with six processes, their user blocks) is read live through /dev/kmem, /dev/mem
and /dev/swap, and with -k as the crash dump core of the case; without it ps stops with "ps: no mem": the listings -e,
-f, -l, the selections -p -u -g -t -a -d, the zombie, the swapped process. The usage and the error messages too.
Every case has an expectation on the original, written from the source."""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
NAME = 'ps'
ORIG = 'bin/ps'
PROG = 'ps'
CANDIDATES = {'wega': 'src/cmd/ps/ps'}
TESTS = os.path.join(HERE, 'tests.txt')


def generate(g):
    return casefile.generate(g, TESTS, 'ps', prefix=['machine: time 425000000', 'machine: pids'])

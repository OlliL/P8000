"""Corpus of shut (host/recon/corpusrun.py): the original /etc/shut against the build (src/cmd/shut.c: written from the
binary, ccv1, libc-v13), on the cases of compare/shut/tests.txt (host/recon/casefile.py): the arguments and the questions
of the times, every message of the checks, the first warning on the console and to the terminals of /etc/utmp (a file
/dev/ttyN of the case's layer stands for a terminal). The tree has no /etc/utmp: a case that needs one writes it into
its layer.
Not in the corpus: what follows the first warning. shut sleeps whole minutes of real time between the warnings (at
least five), so a case that gets that far is ended by SIGINT while shut sleeps; the later warnings, "FINAL WARNING SENT"
and the timeout of a write to a terminal (alarm of 60 s) are not reached."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'shut'
ORIG = 'etc/shut'
PROG = 'shut'
CANDIDATES = {'wega': 'src/cmd/shut'}
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'shut')

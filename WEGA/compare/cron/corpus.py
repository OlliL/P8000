"""Corpus of cron (host/recon/corpusrun.py): the original /etc/cron against the build (src/cmd/cron.c: System III cron.c
with the WEGA SCCS line, ccv0 with -H, libc-v1.a), on the cases of compare/cron/tests.txt (host/recon/casefile.py): the
man page (cron.M) and the source: the table /usr/lib/crontab of the case, its log /usr/lib/cronlog, the commands it starts.
The daemon is started and killed in one shell step (machine: pids; compare/README.md, section 8)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'cron'
ORIG = 'etc/cron'
PROG = 'cron'
CANDIDATES = {'wega': 'src/cmd/cron'}
TIMEOUT = 60
INSTALLED = True	# called as /etc/cron from the shell step
ROOT_COPY = ['usr/lib/crontab']	# the case writes its own table


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'cron')

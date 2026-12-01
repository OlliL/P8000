"""Corpus of dqueuer (host/recon/corpusrun.py): the original /etc/dqueuer against the build (src/cmd/queuer: written from
the binary, the shipped cc, libc-v12), on the cases of compare/dqueuer/tests.txt (host/recon/casefile.py): the options, the
errors, and -n (the summary of /usr/spool/queuer/config, no daemon). What needs a running dqueuer (signals between processes,
the locks of the active configuration file, the devices) is listed in increment 175."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'dqueuer'
ORIG = 'etc/dqueuer'
PROG = 'dqueuer'
CANDIDATES = {'wega': 'src/cmd/queuer/dqueuer'}
TIMEOUT = 60
ROOT_WRITES = ['usr/spool/queuer/statusdir/']	# -n makes the status files of the devices and classes
ROOT_COPY = ['usr/spool/queuer/config']	# the cfg- cases write their own configuration


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'dqueuer')

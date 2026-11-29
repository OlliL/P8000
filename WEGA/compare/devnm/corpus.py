"""Corpus of devnm (host/recon/corpusrun.py): the original /etc/devnm against the build (src/cmd/devnm.c), on the cases of
compare/devnm/tests.txt (host/recon/casefile.py): the man page (devnm.M) and every message, exit status and path of the source."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'devnm'
ORIG = 'etc/devnm'
PROG = 'devnm'
CANDIDATES = {'wega': 'src/cmd/devnm'}
TIMEOUT = 120
ROOT_COPY = ['etc/mnttab']	# the case mounted writes it (/etc/mount, /etc/umount)


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'devnm')

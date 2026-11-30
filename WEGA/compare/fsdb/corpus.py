"""Corpus of fsdb (host/recon/corpusrun.py): the original /etc/fsdb against the build (src/cmd/fsdb.c: System III fsdb.c
as WEGA changed it, ccv1; open: the library is not the original one), on the cases of compare/fsdb/tests.txt
(host/recon/casefile.py): commands on stdin against a file system image of host/tools/wegafs.py, which is compared after
the run; every case ends with q."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'fsdb'
ORIG = 'etc/fsdb'
PROG = 'fsdb'
CANDIDATES = {'wega': 'src/cmd/fsdb'}
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'fsdb')

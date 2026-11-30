"""Corpus of setmnt (host/recon/corpusrun.py): the original /etc/setmnt against the build (src/cmd/setmnt.c: System III
setmnt.c as WEGA changed it, ccv1, libc-v9.a), on the cases of compare/setmnt/tests.txt (host/recon/casefile.py): the
man page (setmnt.M) and every message, exit status and path of the source; the table /etc/mnttab it writes."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'setmnt'
ORIG = 'etc/setmnt'
PROG = 'setmnt'
CANDIDATES = {'wega': 'src/cmd/setmnt'}
TIMEOUT = 60
ROOT_COPY = ['etc/mnttab']	# setmnt writes it anew
NMOUNT, ENTRY = 40, 70	# src/cmd/setmnt.c, struct mnttab


def fixed(name, data):
    """the table as the setmnt of the shipped build writes it (-DSHIPPED): at most NMOUNT entries, where the original writes
    one more entry per line beyond them, from the bss behind the table (KNOWLEDGE.md, "Quirks fixed in the shipped build")"""
    if name in ('mt', '/etc/mnttab'):	# the copy of the case, the table in the layer over the tree
        return data[:NMOUNT * ENTRY]
    return data


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'setmnt')

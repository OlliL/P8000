"""Corpus of nq (host/recon/corpusrun.py): the original /usr/bin/nq (lpr is a hard link of it) against the build
(src/cmd/queuer: nq.c written from the binary, the modules of dqueuer with the stamps of 11/18/83; ccvq, the shipped libc),
on the cases of compare/nq/tests.txt (host/recon/casefile.py): the man page (nq.1) and the messages of the source. A case
that needs the active configuration file starts the original /etc/dqueuer first (its child stays behind, the runner ends
it after the last step) and waits for it (sleep); the requests are shown by the original /usr/bin/xq and by the request
files themselves. The process numbers and the clock of the machine are fixed. Not in the corpus (increment 175): the
locks between processes (signalq: dqueuer is never seen active, so every request ends with "dqueuer not active -
request accepted anyway")."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'nq'
ORIG = 'usr/bin/nq'
PROG = 'nq'
CANDIDATES = {'wega': 'src/cmd/queuer/nq'}
TIMEOUT = 60
RC_UNDEFINED = True	# main ends without return or exit: the exit status is what r2 holds (KNOWLEDGE.md)
ROOT_WRITES = ['usr/spool/queuer/', 'tmp/']
PRE = ('machine: pids', 'machine: time 600000000')

REQ = 470	# the size of a request (struct request of src/cmd/queuer/queuer.h)
CWD = 0xb4	# its rq_xb4: the working directory (/bin/pwd), 130 bytes


def normalize(name, data):
    """a request file: a 4-byte offset, then the requests; rq_xb4 of each request is the working directory of the
    run, a directory of the host that is not the same for the original and the build: masked"""
    if 'requestdir/' in name and isinstance(data, bytes):
        b = bytearray(data)
        for o in range(4, len(b) - REQ + 1, REQ):
            b[o + CWD:o + CWD + 130] = bytes(130)
        return bytes(b)
    return data


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'nq', prefix=PRE)

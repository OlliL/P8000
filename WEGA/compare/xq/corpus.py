"""Corpus of xq (host/recon/corpusrun.py): the original /usr/bin/xq against the build (src/cmd/queuer: xq.c written from
the binary, the modules of dqueuer with the stamps of 11/18/83; ccvq, the shipped libc), on the cases of
compare/xq/tests.txt (host/recon/casefile.py): the man page (xq.1) and the messages of the source. A case that needs the
active configuration file starts the original /etc/dqueuer first (its child stays behind, the runner ends it after the
last step) and waits for it (sleep); requests are made by the original /usr/bin/nq. The process numbers and the clock of
the machine are fixed (the pid of dqueuer and the times in the files of /usr/spool/queuer). Not in the corpus (increment
175): the locks between processes (getlkpid: a running device, an active request, the "ACTIVE" of the summary), so every
action on a device ends with "device not active"; the signals to dqueuer (xq ignores the result of signalq)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'xq'
ORIG = 'usr/bin/xq'
PROG = 'xq'
CANDIDATES = {'wega': 'src/cmd/queuer/xq'}
TIMEOUT = 60
RC_UNDEFINED = True	# main ends without return or exit: the exit status is what r2 holds (KNOWLEDGE.md)
ROOT_WRITES = ['usr/spool/queuer/', 'tmp/']
PRE = ('machine: pids', 'machine: time 600000000')


def normalize(name, data):
    """a request file is written by the original nq (not under test) with bytes that differ from run to run (the
    original itself is unstable there): its contents count by their length only"""
    if 'requestdir/' in name and isinstance(data, bytes):
        return bytes(len(data))
    return data


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'xq', prefix=PRE)

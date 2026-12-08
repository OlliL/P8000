"""Corpus of flow (host/recon/corpusrun.py): the original /usr/bin/flow against the build (src/cmd/flow.c, written from the
binary; ccvm, the shipped libc), on the cases of compare/flow/tests.txt (host/recon/casefile.py): the man page (flow.1) and
every message of the source. flow runs cpp, cparse, sort, tbl, nroff and col of the tree. The trace names the file of
cpp by its temporary name /tmp/flow.PID (the "+" lines, then the RESIDES table): after_step puts PID for a number of six
digits, and the process numbers are fixed (machine: pids): a number of another length is the same on every side."""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'flow'
ORIG = 'usr/bin/flow'
PROG = 'flow'
CANDIDATES = {'wega': 'src/cmd/flow'}
TIMEOUT = 120
TMPNAME = re.compile(rb'/tmp/flow\.[0-9]{6}')


def after_step(argv, rc, out, err, dir):
    for f in os.listdir(dir):
        if f.endswith(('.t', '.RESIDES', '.CALLS', '.CALLEDBY')):
            path = os.path.join(dir, f)
            data = open(path, 'rb').read()
            new = TMPNAME.sub(b'/tmp/flow.PID', data)
            if new != data:
                open(path, 'wb').write(new)
    if isinstance(out, bytes):
        return TMPNAME.sub(b'/tmp/flow.PID', out), err
    return re.sub(r'/tmp/flow\.[0-9]{6}', '/tmp/flow.PID', out), err


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'flow t.c', prefix=('machine: pids',))

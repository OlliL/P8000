"""Corpus of tar (host/recon/corpusrun.py): the original /bin/tar against the shipped build, on the cases of
compare/tar/tests.txt (host/recon/casefile.py): every function and modifier of the man page and the messages of the
source. tar runs /bin/pwd (the working directory), /bin/mkdir, and for u /bin/sh, sort, awk, mv of the tree. The cases
run in the guest /tmp (IN_TMP), so that pwd finds /tmp/CASE (the emulator's model of the guest /tmp as a mount); every
file has the time 1988-03-04 05:06:07 UTC before the case starts."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'tar'
ORIG = 'bin/tar'
PROG = 'tar'
CANDIDATES = {'wega': 'src/cmd/tar'}
TIMEOUT = 60
IN_TMP = True
TOUCH = "host: find . -exec touch -h -d '1988-03-04 05:06:07 UTC' {} +"


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'tar tf t.in', prefix=[TOUCH])


def fixed(name, data):
    """an archive as the tar of the shipped build writes it (-DSHIPPED, putfile): the rest of the last block of a file is
    zero, where the original writes what its buffer held before (KNOWLEDGE.md, "Quirks fixed in the shipped build"). The
    archive is walked by its headers (a header that does not check is the end); a link has no data."""
    out = bytearray(data)
    p = 0
    while p + 512 <= len(out):
        h = bytes(out[p:p + 512])
        try:
            sum_ = int(h[148:156].strip(b' \0') or b'-1', 8)
            size = int(h[124:136].strip(b' \0') or b'0', 8)
        except ValueError:
            break
        if sum_ != sum(h[:148]) + 8 * 32 + sum(h[156:]):
            break
        p += 512
        if h[156:157] == b'1':
            continue
        end = p + (size + 511) // 512 * 512
        if end > len(out):	# the file goes on on the next disk
            break
        out[p + size:end] = bytes(end - p - size)
        p = end
    return bytes(out)

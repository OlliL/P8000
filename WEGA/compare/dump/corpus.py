"""Corpus of dump (host/recon/corpusrun.py): the original /bin/dump... against the shipped build (src/cmd/dump.c), on the cases
of compare/dump/tests.txt (host/recon/casefile.py): the file system dumped is an image of the case (machine: device rmd4 image:z.img,
/dev/rz, made by host/tools/wegafs.py), the archive a floppy image (drive 1, /dev/dumpdev), /etc/ddate a file of the case in the layer."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'dump'
ORIG = 'etc/dump'
PROG = 'dump'
CANDIDATES = {'wega': 'src/cmd/dump'}
TIMEOUT = 120

import dumppre  # noqa: E402

RECORD = 22	# struct idates of /etc/ddate: id_name[16], id_incno, a pad byte, id_ddate


def fixed(name, data):
    """/etc/ddate as the dump of the shipped build writes it (-DSHIPPED): behind the name of a record and in its pad byte
    zeros, where the original leaves what its stack or the record it read last holds (KNOWLEDGE.md, "Quirks fixed in the
    shipped build")"""
    if name != '/etc/ddate':
        return data
    out = bytearray(data)
    for o in range(0, len(out) - RECORD + 1, RECORD):
        n = out[o:o + 16].find(0)
        if n >= 0:
            out[o + n:o + 16] = bytes(16 - n)
        out[o + 17] = 0
    return bytes(out)


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'dump', prefix=dumppre.pre())

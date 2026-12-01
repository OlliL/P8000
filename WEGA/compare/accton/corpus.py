"""Corpus of accton (host/recon/corpusrun.py): the original /usr/lib/acct/accton against the build (src/cmd/acct/accton.c:
System III's with three perror calls, ccv1r, libc-v10), on the cases of compare/accton/tests.txt (host/recon/casefile.py).
/usr/adm/pacct is made by a step of the case (cp into the layer); the emulator has no acct call (EINVAL), so a root case
ends in "acctg not on/off" and the perror message of EINVAL."""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'accton'
ORIG = 'usr/lib/acct/accton'
PROG = 'accton'
CANDIDATES = {'wega': 'src/cmd/acct/accton'}
ROOT_WRITES = ['usr/adm/pacct']	# the cases make the accounting file
TIMEOUT = 30


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'accton')


def normalize(what, data):
    """the emulator's line on the acct call names the pc of the call, which is not the same in every build"""
    if not isinstance(data, str):
        return data
    return re.sub(r'(unimplemented system call 51 at )[0-9a-f]{2}:[0-9a-f]{4}', r'\1PC', data)

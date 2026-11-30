"""Corpus of UGETTY (host/recon/corpusrun.py): the original /etc/UGETTY against the build (src/cmd/UGETTY: getty without its
output; the byte-identical build is the linked getty patched by src/cmd/ugetty.sh, the shipped build getty.c compiled with
-DUGETTY), on the cases of the getty corpus (compare/getty/tests.txt, host/recon/casefile.py; the word getty of its steps
is the program under test here): the exit status and the entries of /etc/utmp and /usr/adm/wtmp.
Not in the corpus: the output, which is all UGETTY leaves out (the prompt, the echo of erase, kill and of the name):
z8k-emu does not show what getty writes to dup(0) of the console (EBADF; increment 175). So the cases cannot tell UGETTY
from getty; the patch itself is proven by cmp, and ugetty.sh checks the 8 calls before it patches."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'UGETTY'
ORIG = 'etc/UGETTY'
PROG = 'getty'
CANDIDATES = {'wega': 'src/cmd/UGETTY'}
TIMEOUT = 120
ROOT_WRITES = ['etc/utmp', 'usr/adm/wtmp']	# rmut writes the entry of the line (the tree has neither file)


def generate(g):
    return casefile.generate(g, os.path.join(HERE, '..', 'getty', 'tests.txt'), 'getty')

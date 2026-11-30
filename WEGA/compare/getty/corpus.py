"""Corpus of getty (host/recon/corpusrun.py): the original /etc/getty against the build (src/cmd/getty.c: Plexus getty.c
as WEGA changed it, with ttytype.c and the termcap of libtermlib, the shipped cc, libc.a), on the cases of
compare/getty/tests.txt (host/recon/casefile.py), all on the console (machine: console: isatty, ttyname, the tty ioctls).
getty writes its line into /etc/utmp and /usr/adm/wtmp (new files in the layer, ROOT_WRITES), prompts with the clear string of
the terminal type (/etc/ttytype, /etc/termcap), the message of its speed table, the node name and " login: ", reads the
name and executes /etc/login (the original of the tree), which ends at the end of the input."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'getty'
ORIG = 'etc/getty'
PROG = 'getty'
CANDIDATES = {'wega': 'src/cmd/getty'}
TIMEOUT = 120
ROOT_WRITES = ['etc/utmp', 'usr/adm/wtmp']	# rmut writes the entry of the line (the tree has neither file)


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'getty')

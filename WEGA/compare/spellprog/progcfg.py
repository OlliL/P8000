"""Configuration of the recon toolkit (host/recon/progcfg.py) for spellprog: /usr/lib/spell (nonsegmented); written by host/recon/setup.py."""
import os
NAME = 'spellprog'
ORIG = 'usr/lib/spell'
OWN_LIM = 0x0b90    # the own code: crt0 and the program; the first libc function (rdwr) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0'    # the candidate of the dating (D1 tight); old compilers under WEGA_ROOT=$OLDROOT
SRCDIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'src', 'cmd', 'spell')   # src/cmd/spell, beside the tables

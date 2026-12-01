"""Configuration of the recon toolkit (host/recon/progcfg.py) for dqueuer (nonsegmented); written by host/recon/setup.py."""
NAME = 'dqueuer'
ORIG = 'etc/dqueuer'
OWN_LIM = 0x438e    # the own code: crt0 and the program (the handler of misc.c ends with its longret call at 0x4388); the first libc function (getpwnam) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccvq'    # the shipped passes with the codgen of OLD_D68 (OLDCC.md D68); old compilers under WEGA_ROOT=$OLDROOT
import os
HERE = os.path.dirname(os.path.abspath(__file__))
SRCDIR = os.path.normpath(os.path.join(HERE, '..', '..', 'src', 'cmd', 'queuer'))   # the modules of dqueuer (nq and xq share some)

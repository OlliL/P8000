"""Configuration of the recon toolkit (host/recon/progcfg.py) for crpost (nonsegmented); written by host/recon/setup.py."""
NAME = 'crpost'
ORIG = 'usr/lib/cref/crpost'
OWN_LIM = 0x0564    # the own code: crt0 and the program; the first libc function (printf) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0'    # the candidate of the dating (D1 tight); old compilers under WEGA_ROOT=$OLDROOT
import os
SRCDIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'src', 'cmd', 'cref')   # src/cmd/cref

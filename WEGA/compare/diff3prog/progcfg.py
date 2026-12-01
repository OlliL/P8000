"""Configuration of the recon toolkit (host/recon/progcfg.py) for diff3prog (nonsegmented); written by host/recon/setup.py."""
NAME = 'diff3prog'
ORIG = 'usr/lib/diff3prog'
OWN_LIM = 0x09fc    # the own code: crt0 and the program; the first libc function (fseek) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0'    # the candidate of the dating (D1 tight); old compilers under WEGA_ROOT=$OLDROOT
import os
SRCDIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'src', 'cmd')

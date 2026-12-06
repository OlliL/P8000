"""Configuration of the recon toolkit (host/recon/progcfg.py) for sdiff (nonsegmented); written by host/recon/setup.py."""
NAME = 'sdiff'
ORIG = 'usr/bin/sdiff'
OWN_LIM = 0x0b24    # the own code: crt0 and the program; the first libc member (popen 0_2) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0'    # the candidate of the dating (D1 tight); old compilers under WEGA_ROOT=$OLDROOT

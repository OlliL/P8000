"""Configuration of the recon toolkit (host/recon/progcfg.py) for pack (nonsegmented); written by host/recon/setup.py."""
NAME = 'pack'
ORIG = 'usr/bin/pack'
OWN_LIM = 0x0912    # the own code: crt0 and the program; the first libc member (fltioc 0_5, __fltuse) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0'    # the candidate of the dating (D1 tight); old compilers under WEGA_ROOT=$OLDROOT

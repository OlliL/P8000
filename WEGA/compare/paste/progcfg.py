"""Configuration of the recon toolkit (host/recon/progcfg.py) for paste (nonsegmented); written by host/recon/setup.py."""
NAME = 'paste'
ORIG = 'usr/bin/paste'
OWN_LIM = 0x04f0    # the own code: crt0 and the program; the first libc function (fputs) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0'    # the candidate of the dating (D1 tight); old compilers under WEGA_ROOT=$OLDROOT

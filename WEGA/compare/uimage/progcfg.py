"""Configuration of the recon toolkit (host/recon/progcfg.py) for uimage (nonsegmented); written by host/recon/setup.py."""
NAME = 'uimage'
ORIG = 'usr/bin/uimage'
OWN_LIM = 0x1e06    # the own code: crt0 and the program; the first libc function (putchar) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0'    # the candidate of the dating (D1 tight); old compilers under WEGA_ROOT=$OLDROOT

"""Configuration of the recon toolkit (host/recon/progcfg.py) for plz (nonsegmented); written by host/recon/setup.py."""
NAME = 'plz'
ORIG = 'usr/bin/plz'
OWN_LIM = 0x1368    # the own code: crt0 and the program; the first libc function (printf) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0'    # Zilog 1981, ccv0 without -O as uimage (compare/uimage); old compilers under WEGA_ROOT=$OLDROOT

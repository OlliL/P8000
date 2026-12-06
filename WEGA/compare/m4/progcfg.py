"""Configuration of the recon toolkit (host/recon/progcfg.py) for m4 (nonsegmented); written by host/recon/setup.py."""
NAME = 'm4'
ORIG = 'usr/bin/m4'
OWN_LIM = 0x1ac0    # the own code: crt0 and the program; the first libc function (system) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0'    # the candidate of the dating (D1 tight); old compilers under WEGA_ROOT=$OLDROOT

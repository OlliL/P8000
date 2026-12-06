"""Configuration of the recon toolkit (host/recon/progcfg.py) for deroff (nonsegmented); written by host/recon/setup.py."""
NAME = 'deroff'
ORIG = 'usr/bin/deroff'
OWN_LIM = 0x329c    # the own code: crt0 and the program; the first libc function (getopt) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0'    # the candidate of the dating (D1 tight); old compilers under WEGA_ROOT=$OLDROOT

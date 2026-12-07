"""Configuration of the recon toolkit (host/recon/progcfg.py) for nroff (nonsegmented); written by host/recon/setup.py."""
NAME = 'nroff'
ORIG = 'usr/bin/nroff'
OWN_LIM = 0x7e50    # the own code: crt0 and the program; the first libc function (printf) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/cc'      # the candidate of the dating (D1 loose); old compilers under WEGA_ROOT=$OLDROOT

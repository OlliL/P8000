"""Configuration of the recon toolkit (host/recon/progcfg.py) for LOAD (nonsegmented); written by host/recon/setup.py."""
NAME = 'LOAD'
ORIG = 'usr/bin/LOAD'
OWN_LIM = 0x06a2    # the own code: crt0 and the program; the first libc function (getchar) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/cc'      # the candidate of the dating (D1 loose); old compilers under WEGA_ROOT=$OLDROOT

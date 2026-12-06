"""Configuration of the recon toolkit (host/recon/progcfg.py) for timex (nonsegmented); written by host/recon/setup.py."""
NAME = 'timex'
ORIG = 'usr/bin/timex'
OWN_LIM = 0x06d0    # the own code: crt0 and the program; the first libc function (fltioc) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv1'    # the candidate of the dating (D1 slots); old compilers under WEGA_ROOT=$OLDROOT

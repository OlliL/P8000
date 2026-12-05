"""Configuration of the recon toolkit (host/recon/progcfg.py) for pcat (nonsegmented); written by host/recon/setup.py."""
NAME = 'pcat'
ORIG = 'usr/bin/pcat'
OWN_LIM = 0x0458    # the own code: crt0 and the program; the first libc function (printf) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0p'   # measured: ccv0p (OLD_D2W6: rr6 for the long of getdict); setup.py proposed ccv0

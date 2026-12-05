"""Configuration of the recon toolkit (host/recon/progcfg.py) for unpack (nonsegmented); written by host/recon/setup.py."""
NAME = 'unpack'
ORIG = 'usr/bin/unpack'
OWN_LIM = 0x04da    # the own code: crt0 and the program; the first libc function (printf) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0p'   # measured: ccv0p as pcat; setup.py proposed ccv0

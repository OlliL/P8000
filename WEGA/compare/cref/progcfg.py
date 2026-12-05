"""Configuration of the recon toolkit (host/recon/progcfg.py) for cref (nonsegmented); written by host/recon/setup.py."""
NAME = 'cref'
ORIG = 'usr/bin/cref'
OWN_LIM = 0x1506    # the own code: crt0 and the program; the first libc function (fopen) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/cc'      # dr.c, put.c, acts.c 11/18/83: the shipped cc and libc.a

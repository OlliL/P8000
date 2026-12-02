"""Configuration of the recon toolkit (host/recon/progcfg.py) for ex2.13preserve (nonsegmented); written by host/recon/setup.py."""
NAME = 'ex2.13preserve'
ORIG = 'usr/lib/ex2.13preserve'
OWN_LIM = 0x0500    # the own code: crt0 and the program; the first libc member (getpwuid 0_2) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0'    # without -O (measured)

"""Configuration of the recon toolkit (host/recon/progcfg.py) for units (nonsegmented); written by host/recon/setup.py."""
NAME = 'units'
ORIG = 'usr/bin/units'
OWN_LIM = 0x09ec    # the own code: crt0 and the program; the libc starts with fltioc 0_4 (__fltuse)
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv1l'   # units.c 2.1 01/14/83: ccv1l (the frames; ccv1j gets the order of main's printf), libc-v3 + fltioc 0_4

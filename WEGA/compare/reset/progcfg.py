"""Configuration of the recon toolkit (host/recon/progcfg.py) for reset (nonsegmented); written by hand (setup.py found no library walk for so small a program)."""
NAME = 'reset'
ORIG = 'usr/bin/reset'
OWN_LIM = 0x00b2    # the own code: crt0 and the program; the first libc function (__callex) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/cc'    # reset.c 1.3 12/13/83: the shipped cc and libc

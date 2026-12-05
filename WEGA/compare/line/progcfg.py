"""Configuration of the recon toolkit (host/recon/progcfg.py) for line (nonsegmented); written by hand (setup.py found no library walk for so small a program)."""
NAME = 'line'
ORIG = 'usr/bin/line'
OWN_LIM = 0x00f0    # the own code: crt0 and the program; the first libc function (__callex) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0'    # line.c 2.1 07/24/82: ccv0, libc-v1

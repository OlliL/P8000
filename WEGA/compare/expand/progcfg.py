"""Configuration of the recon toolkit (host/recon/progcfg.py) for expand (nonsegmented); written by host/recon/setup.py."""
NAME = 'expand'
ORIG = 'usr/bin/expand'
OWN_LIM = 0x032e    # the own code: crt0 and the program; the first libc function (freopen) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0'    # 2BSD expand.c, ccv0 with $(PLZ) (the bss in PLZ order)

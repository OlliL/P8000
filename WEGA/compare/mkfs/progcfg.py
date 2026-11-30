"""Configuration of the recon toolkit (host/recon/progcfg.py) for mkfs (nonsegmented); written by host/recon/setup.py."""
NAME = 'mkfs'
ORIG = 'etc/mkfs'
OWN_LIM = 0x0e68    # the own code: crt0 and the program; the first libc function (fopen) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/cc'

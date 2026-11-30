"""Configuration of the recon toolkit (host/recon/progcfg.py) for getty (nonsegmented); written by host/recon/setup.py."""
NAME = 'getty'
ORIG = 'etc/getty'
OWN_LIM = 0x0758    # the own code: crt0, getty.c, ttytype.c; the termcap of libtermlib (tgetent) starts here, libc at 0x0c06
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/cc'      # the shipped cc

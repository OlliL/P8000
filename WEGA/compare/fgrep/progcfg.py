"""Configuration of the recon toolkit (host/recon/progcfg.py) for fgrep (nonsegmented); written by host/recon/setup.py."""
NAME = 'fgrep'
ORIG = 'usr/bin/fgrep'
OWN_LIM = 0x078e    # the own code: crt0 and the program; the first libc function (getopt) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccvm'    # the candidate of the dating (D1 loose); old compilers under WEGA_ROOT=$OLDROOT

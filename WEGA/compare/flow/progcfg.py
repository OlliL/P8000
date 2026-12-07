"""Configuration of the recon toolkit (host/recon/progcfg.py) for flow (nonsegmented); written by host/recon/setup.py."""
NAME = 'flow'
ORIG = 'usr/bin/flow'
OWN_LIM = 0x1138    # the own code: crt0 and the program; the first libc function (fgets) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccvm'    # the candidate of the dating (D1 loose); old compilers under WEGA_ROOT=$OLDROOT

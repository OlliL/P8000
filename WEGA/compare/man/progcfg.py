"""Configuration of the recon toolkit (host/recon/progcfg.py) for man (nonsegmented); written by host/recon/setup.py."""
NAME = 'man'
ORIG = 'usr/bin/man'
OWN_LIM = 0x0a0a    # the own code: crt0 and the program; the first libc function (printf) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/cc'      # the candidate of the dating (D1 loose); old compilers under WEGA_ROOT=$OLDROOT

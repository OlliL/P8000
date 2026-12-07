"""Configuration of the recon toolkit (host/recon/progcfg.py) for mmchek (nonsegmented); written by host/recon/setup.py."""
NAME = 'mmchek'
ORIG = 'usr/bin/mmchek'
OWN_LIM = 0x10da    # the own code: crt0 and the program; the first libc function (fopen) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/cc'      # the candidate of the dating (D1 loose); old compilers under WEGA_ROOT=$OLDROOT

"""Configuration of the recon toolkit (host/recon/progcfg.py) for csplit (nonsegmented); written by host/recon/setup.py."""
NAME = 'csplit'
ORIG = 'usr/bin/csplit'
OWN_LIM = 0x0e88    # the own code: crt0 and the program; the first libc function (fgets) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccvm'    # the candidate of the dating (D1 loose); old compilers under WEGA_ROOT=$OLDROOT

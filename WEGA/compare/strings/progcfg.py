"""Configuration of the recon toolkit (host/recon/progcfg.py) for strings (nonsegmented); written by host/recon/setup.py."""
NAME = 'strings'
ORIG = 'usr/bin/strings'
OWN_LIM = 0x033e    # the own code: crt0 and the program; the first libc function (freopen) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccvm'    # the candidate of the dating (D1 loose); old compilers under WEGA_ROOT=$OLDROOT

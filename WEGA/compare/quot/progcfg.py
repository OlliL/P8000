"""Configuration of the recon toolkit (host/recon/progcfg.py) for quot (nonsegmented); written by host/recon/setup.py."""
NAME = 'quot'
ORIG = 'usr/bin/quot'
OWN_LIM = 0x08d8    # the own code: crt0 and the program; the first libc function (getpwent) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccvm'    # the candidate of the dating (D1 loose); old compilers under WEGA_ROOT=$OLDROOT

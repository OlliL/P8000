"""Configuration of the recon toolkit (host/recon/progcfg.py) for uucico (nonsegmented); written by host/recon/setup.py."""
NAME = 'uucico'
ORIG = 'usr/lib/uucp/uucico'
OWN_LIM = 0x6c82    # the own code: crt0 and the program; the first libc function (getpwnam) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/cc'      # the candidate of the dating (D1 loose); old compilers under WEGA_ROOT=$OLDROOT

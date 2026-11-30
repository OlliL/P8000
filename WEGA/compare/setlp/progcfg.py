"""Configuration of the recon toolkit (host/recon/progcfg.py) for setlp (nonsegmented); written by host/recon/setup.py."""
NAME = 'setlp'
ORIG = 'etc/setlp'
OWN_LIM = 0x0256    # the own code: crt0 and the program; the first libc function (getopt) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/cc'      # the candidate of the dating (D1 loose); old compilers under WEGA_ROOT=$OLDROOT

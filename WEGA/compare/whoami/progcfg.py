"""Configuration of the recon toolkit (host/recon/progcfg.py) for whoami (nonsegmented); written by host/recon/setup.py."""
NAME = 'whoami'
ORIG = 'usr/bin/whoami'
OWN_LIM = 0x0082    # the own code: crt0 and the program; the first libc function (getgrgid) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccvm'    # the candidate of the dating (D1 loose); old compilers under WEGA_ROOT=$OLDROOT

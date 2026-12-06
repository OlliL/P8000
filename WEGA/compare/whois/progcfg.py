"""Configuration of the recon toolkit (host/recon/progcfg.py) for whois (nonsegmented); written by host/recon/setup.py."""
NAME = 'whois'
ORIG = 'usr/bin/whois'
OWN_LIM = 0x13d0    # the own code: crt0 and the program; the libc starts with getpw (libc.py members; setup took a stray __callex fit at 0x0b1a)
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccvm'    # the candidate of the dating (D1 loose); old compilers under WEGA_ROOT=$OLDROOT

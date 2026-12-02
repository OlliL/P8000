"""Configuration of the recon toolkit (host/recon/progcfg.py) for lp_ban (nonsegmented); written by host/recon/setup.py."""
NAME = 'lp_ban'
ORIG = 'usr/lib/lp_ban'
OWN_LIM = 0x12b2    # the own code: crt0 and the program; the first libc function (__callex) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0p'    # measured: ccv0p fits (byte-identical), ccv0 leaves the chrtab index and the total form

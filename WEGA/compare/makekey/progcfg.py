"""Configuration of the recon toolkit (host/recon/progcfg.py) for makekey (nonsegmented); written by hand (setup.py found no library walk: crypt is in no libc)."""
NAME = 'makekey'
ORIG = 'usr/lib/makekey'
OWN_LIM = 0x007c    # the own code: crt0 and main; __callex (libc) starts here
ORIG_LIM = 0x10000
CC = '/bin/ccv0'    # 07/82; main is equal (masked) with ccv0, ccv0p, ccv1

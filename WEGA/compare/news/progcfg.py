"""Configuration of the recon toolkit (host/recon/progcfg.py) for news (nonsegmented); written by host/recon/setup.py."""
NAME = 'news'
ORIG = 'usr/bin/news'
OWN_LIM = 0x087c    # the own code: crt0 and the program; the first libc function (getgrgid) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/cc'      # news.c 2.2 11/18/83: the shipped cc (ccvm gives the same bytes), libc.a

"""Corpus of news (host/recon/corpusrun.py): the original /usr/bin/news against the build (src/cmd/news, news.c of System
III with the WEGA changes: /usr/lib/news, setret, stdout unbuffered, the pause after 22 lines; the shipped cc and libc.a),
on the cases of compare/news/tests.txt (host/recon/casefile.py): the items of /usr/lib/news of the tree, -a -n -s, named
items, the time stamp $HOME/.news_time, the messages."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
import casefile  # noqa: E402

NAME = 'news'
ORIG = 'usr/bin/news'
PROG = 'news'
CANDIDATES = {'wega': 'src/cmd/news/news'}
TIMEOUT = 60
ROOT_WRITES = ['tmp/.news_time']	# the time stamp of news in $HOME (/tmp)


def generate(g):
    return casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'news')

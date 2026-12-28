"""Prueft, ob jeder Text des Blatts im PDF gefunden wird (pdftotext und MuPDF). Aufruf: plan_pruefen.py I4_09"""
import sys, importlib, subprocess, re, os, collections, pymupdf
from ablage import einzel
m = importlib.import_module('blatt_'+(sys.argv[1] if len(sys.argv) > 1 else 'I4_09')); f = einzel(m.ZIEL)
T = [e['s'].replace('^', '').strip() for e in m.zeichne().el if e['t'] == 't']; s = pymupdf.open(f)[0]
a = subprocess.run(['pdftotext', '-layout', f, '-'], capture_output=True, text=True).stdout; norm = lambda x: re.sub(r'\s+', ' ', x)
b = s.get_text(flags=pymupdf.TEXTFLAGS_TEXT & ~pymupdf.TEXT_DEHYPHENATE)
print(len(T), 'Texte; fehlt in pdftotext:', [t for t in T if norm(t) not in norm(a)], '; fehlt in MuPDF:', [t for t in T if norm(t) not in norm(b)])

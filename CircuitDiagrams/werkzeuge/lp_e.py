"""Bestueckungsplaene mit Rahmen E (Raster 2,5 mm): gemeinsame Bausteine fuer Leistungsteil und Steuerteil"""
import math
from lp_a3 import LPA3
from nb_teile import Plan, ZUEGE, glatt
from nb_rahmen_e import rahmen_e, E
S = lambda px, py: E(px*2.042, py*2.042)   # Lage im 1600 px breiten Uebersichtsbild -> mm
class LPE(LPA3):
    G = 2.5
    def __init__(s, name, titel): Plan.__init__(s, name, 420, 297, titel); s.name_ = name; rahmen_e(s)
    def waag(s, x0, x1, y, t, tx, ty, h=2.3, sp=10, fest=False): s.zwei((x0, y), (x1, y), .55, .85); s.B(tx, ty, t, h, sp=sp, fest=fest)
    def senk(s, x, y0, y1, t, tx, ty, h=2.3, sp=10): s.zwei((x, y0), (x, y1), .55, .85); s.B(tx, ty, t, h, True, sp=sp)
    def loet(s, x, y, t=None, tx=0, ty=0, ring=False, h=2.3, b=.95, fest=False):
        """Loetstift mit waagerechtem Strich; ring = Doppelring"""
        ring and (s.kreis(*s.R(x, y), 1.75, .3), s.kreis(*s.R(x, y), 1.3, .3)); s.RL([(x-b, y), (x+b, y)], .6); s.dot(*s.R(x, y), .95); t and s.B(tx, ty, t, h, sp=10, fest=fest)
    def rk(s, x0, y0, x1, y1, w=.45): s.RL([(x0, y0), (x1, y0), (x1, y1), (x0, y1), (x0, y0)], w)
    def kr(s, x, y, r, w=.4): s.linie(s.bogen(*s.R(x, y), r*s.G, 0, 360, n=48) if False else [(s.R(x, y)[0]+r*s.G*math.cos(a*math.pi/36), s.R(x, y)[1]+r*s.G*math.sin(a*math.pi/36)) for a in range(73)], w)
    def strk(s, x, y, r, w=.3, n=9, an=.62):
        cx, cy = s.R(x, y)
        for i in range(n): a0 = 2*math.pi*i/n; s.linie([(cx+r*s.G*math.cos(a0+a*an*2*math.pi/n/6), cy+r*s.G*math.sin(a0+a*an*2*math.pi/n/6)) for a in range(7)], w)
    def ku(s, q, w=.35): s.linie(glatt(s.P(q)), w)
    def elko(s, x, y, r, pins, plus, t, tx, ty, h=2.4): s.kr(x, y, r); [s.dot(*s.R(*k), .85) for k in pins]; s.pl(*plus, .8); s.B(tx, ty, t, h, sp=10)
    def name3(s, n, x, y, breite):
        """Unterschrift aus stl_neu.NAMEN, links unten bei (x, y)"""
        from stl_neu import NAMEN; Z = NAMEN[n][2]; a = min(u for q in Z for u, _ in q); b = max(u for q in Z for u, _ in q); o = min(w for q in Z for _, w in q); u = max(w for q in Z for _, w in q); k = breite/(b-a); base = o+(u-o)*.7
        for q in Z: s.linie([(x+(c-a)*k, y+(d-base)*k) for c, d in glatt(list(q))], .3)
    def fs(s, x0, x1, y, h, t, w=.3): s.f(S(x0, 0)[0], x1 and S(x1, 0)[0], S(0, y)[1], h, t, w)
    def lin(s, *q, w=.18): s.linie([S(*k) for k in q], w)

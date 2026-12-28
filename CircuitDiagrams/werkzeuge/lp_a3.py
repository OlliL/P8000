"""Bestueckungsplaene A3 (Rahmen D): gemeinsame Bausteine. Raster 2,54 mm vom 0-Punkt, x nach links, y nach oben."""
import math
from nb_teile import A3
from blatt_LP1_01 import LP
from blatt_LP8_01 import P8
class LPA3(A3):
    X0, Y0, G = 281.6, 196.6, 2.54
    dot = LP.dot; bogen = LP.bogen; rund = LP.rund; t = LP.t; mitte = LP.mitte; strichel = LP.strichel; pfeil = P8.pfeil
    def R(s, x, y): return s.X0-x*s.G, s.Y0-y*s.G
    def P(s, z): return [s.R(*q) for q in zip(*[iter(map(float, z.split()))]*2)] if isinstance(z, str) else [s.R(*q) for q in z]
    def RL(s, q, w=.35, weiss=False): s.linie(s.P(q), w, weiss=weiss)
    def B(s, x, y, t, h=2.2, rot=False, sp=8, fest=False, w=.3):
        x, y = s.R(x, y); e = s.text(0, 0, h, t, sp=sp, stift=w, fix=True, dreh=(x, y, -90)) if rot else s.t(x, y, t, h, sp, stift=w)
        if fest: e['fest'] = 1
        return e
    def pl(s, x, y, r=.9): a, b = s.R(x, y); s.h_(b, a-r, a+r, .3); s.v_(a, b-r, b+r, .3)
    def raster(s, B, H, w=.09, rand=.35):
        s.ebene = 'Raster'
        for i in range(1, int(B)+1): s.RL([(i, 0), (i, H)], w)
        for i in range(1, int(H)+1): s.RL([(0, i), (B, i)], w)
        s.ebene = 'Plan'; s.RL([(0, 0), (B, 0), (B, H), (0, H), (0, 0)], rand)
    def ew(s, y, x0, x1, bar, y0, y1, pin, w=.6): s.RL([(x0, y), (x1, y)], w); s.RL([(bar, y0), (bar, y1)], w*.75); s.dot(*s.R(*pin), .75)      # IC liegend
    def ns(s, x, y0, y1, bar, x0, x1, pin, w=.5): s.RL([(x, y0), (x, y1)], w); s.RL([(x0, bar), (x1, bar)], w*1.2); s.dot(*s.R(*pin), .75)      # IC stehend
    def zwei(s, a, b, w=.4, r=.7): s.RL([a, b], w); s.dot(*s.R(*a), r); s.dot(*s.R(*b), r)
    def rundc(s, a, b, r=.72):
        """Kondensator mit Kreis in der Mitte"""
        m = ((a[0]+b[0])/2, (a[1]+b[1])/2); n = math.dist(a, b); d = ((b[0]-a[0])/n*r, (b[1]-a[1])/n*r); s.zwei(a, (m[0]-d[0], m[1]-d[1]), .4, .7); s.el.pop(); s.zwei(b, (m[0]+d[0], m[1]+d[1]), .4, .7); s.el.pop(); s.kreis(*s.R(*m), r*s.G, .35)
    def achse_x(s, y, x1, werte, xt, feiner=()):
        s.linie([(x1, y), (s.X0, y)], .25); s.pfeil(x1, y, 180, 6, 1.1); s.v_(s.X0, s.Y0, y+9.5, .25); s.t(xt, y+2.2, 'X', 4.6, stift=.5)
    def tabelle(s, x, y, w=.25, rand=.45): s.rechteck(x[0], y[0], x[-1], y[-1], rand); [s.v_(a, y[0], y[-1], w) for a in x[1:-1]]; [s.h_(b, x[0], x[-1], w) for b in y[1:-1]]

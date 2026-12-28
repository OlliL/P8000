"""Bestueckungsplaene Uhr und WDOS (Karte 150 x 140, Rahmen E 'darg'): gemeinsame Bausteine, Koordinaten in Blatt-mm"""
import math
from blatt_UH_01 import EW
from nb_teile import glatt
class LPW(EW):
    def kr(s, x, y, r, w=.4, a=0, b=360): n = max(8, int(abs(b-a)/6)); s.linie([(x+r*math.cos(math.radians(a+(b-a)*i/n)), y+r*math.sin(math.radians(a+(b-a)*i/n))) for i in range(n+1)], w)
    def re(s, x0, y0, x1, y1, w=.5): s.linie([(x0, y0), (x1, y0), (x1, y1), (x0, y1), (x0, y0)], w)
    def voll(s, *q, w=.15): s.linie(list(q)+[q[0]], w); s.el[-1]['voll'] = 1
    def dot(s, x, y, r=.7): s.kreis(x, y, r, .1, True)
    def hoch(s, x, y, t, h, sp=6): return s.text(0, 0, h, t, sp=sp, fix=True, dreh=(x, y, -90))
    def mh(s, x, y, t, h, sp=6):
        """senkrecht, Mitte bei (x, y)"""
        e = s.text(0, 0, h, t, sp=sp, fix=True)
        from plan_zeichnen import rechts
        b = rechts(e); e['dreh'] = (x+h/2, y+b/2, -90); return e
    def mw(s, x, y, t, h, sp=6): e = s.mitte_(x, y+h/2, t, h); return e
    def hebel(s, x, y, unten=False, loch=1.8):
        """Lp-Hebel; x = linke Kante, y = Hoehe der Platinenkante; unten = gespiegelt"""
        d = -1 if unten else 1; k = lambda q: [(x+a, y+d*b) for a, b in q]
        s.linie(k([(0, -.6), (1.9, -.6), (1.9, 2), (5, 2)])+glatt(k([(5, 2), (5.7, 1.8), (6.2, .8), (5.8, -.4), (5, -1.1), (4.7, -2), (5, -3.1), (5.6, -3.4), (7, -3.4)]))[1:]+glatt(k([(7, -3.4), (9, -3.4), (9.3, -2.6), (10.5, 0), (11.9, 4.2), (11.8, 6), (10.3, 7.3), (7, 9.1)]))+k([(7, 51)])+glatt(k([(7, 51), (7, 53.2), (6, 55.4), (3.9, 56.6)]))[1:]+k([(2.7, 56.6), (2.7, 59), (0, 59), (0, -.6)]), .5)
        s.linie(k([(3.6, 2), (3.6, 0), (5.5, 0)]), .5); s.dot(*k([(7.3, 4.1)])[0], loch)
    def schraube(s, x, y, r=3): s.kr(x, y, r, .55); s.dot(x, y, 1.7); s.h_(y, x-4.2, x+4.2, .3); s.v_(x, y-4.2, y+4.2, .3)
    def x1(s, xr, y1, name, xt, yt, y0=None):
        """Steckverbinder 32 Kontaktreihen, xr = Platinenkante rechts, y1 = oberster Kontakt"""
        for i in range(32): s.h_(y1+2.54*i, xr-10.5, xr-4.1, .9)
        a, b = y1-5, y1+84.1; s.v_(xr-3.3, a+2.8, b-2.8, .5); s.linie([(xr, a), (xr+7.6, a), (xr+7.6, b), (xr, b)], .5)
        for y in (a, b): s.voll((xr-5.6, y-2.8), (xr, y-2.8), (xr, y+2.8), (xr-5.6, y+2.8)); s.kreis(xr-2.7, y, 2.1, .3); s.kr(xr-2.7, y, 1.3, .3)
    def ic(s, x, y, w, h, ecke=True, e=1.7): s.re(x, y, x+w, y+h); ecke and s.voll((x, y), (x+e, y), (x+e, y+e), (x, y+e))
    def pfeil3(s, x, y, w, schaft=3.8, l=5, b=1.9):
        """dicker Richtungspfeil, Spitze bei (x, y), w = Richtung (0 rechts, 90 unten)"""
        c, d = math.cos(math.radians(w)), math.sin(math.radians(w)); s.voll((x, y), (x-l*c-b*d, y-l*d+b*c), (x-l*c+b*d, y-l*d-b*c)); s.linie([(x-l*c, y-l*d), (x-(l+schaft)*c, y-(l+schaft)*d)], .3)
    def pos(s, t, x, y, a, b, *ziel, h=4.2, punkt=False, w=.25):
        """Positionsnummer t bei (x, y), Strich a..b darunter, Hinweislinie ab dem naeheren Ende zu ziel"""
        s.text(x, y, h, t, sp=6, fix=True, stift=.5); yl = y+.9; s.h_(yl, a, b, w); q = ziel[0]; e = a if abs(q[0]-a) < abs(q[0]-b) else b; s.linie([(e, yl), *ziel], w); punkt and s.dot(*ziel[-1], .5)
    def stiftschnitt(s, x, y, k=1):
        """Detail Stift im Lp-Hebel (M 2:1), x/y = links oben; Breite 38, Hoehe 12.7"""
        L = lambda *q, w=.5: s.linie([(x+a, y+k*b) for a, b in q], w)
        L((0, 0), (37.1, 0)); L((0, 12.7), (38.9, 12.7)); L((6.3, 0), (6.3, 12.7)); L((6.3, 5.1), (0, 5.1), (0, 0)); L((6.3, 8.6), (0, 8.6), (0, 12.7)); s.linie(glatt([(x+a, y+k*b) for a, b in ((37.1, 0), (36.2, 4.8), (38.1, 9.8), (38.9, 12.7))]), .2)
        for a, b, d in ((13.4, 0, 4), (13.4, 6.4, 5.8)): s.re(x+a, y+k*b, x+a+3.6, y+k*(b+d), .5)
        L((14, 4), (14, 6.4)); L((16.4, 4), (16.4, 6.4)); L((13.4, 0), (13.4, 12.7)); L((17, 0), (17, 12.7)); L((13.4, .5), (17, .5), w=.9); L((13.4, 12.3), (17, 12.3), w=.8)
        s.linie(glatt([(x+a, y+k*b) for a, b in ((8.7, 0), (10, 2.6), (10.7, 5.1), (10.9, 8.6), (10, 12.7))]), .2); L((21.6, 0), (21.3, 12.7), w=.2); L((10.7, 5.1), (13.4, 5.1), w=.4); L((10.9, 8.6), (13.4, 8.6), w=.4); L((17, 5.1), (21.4, 5.1), w=.4); L((17, 8.6), (21.4, 8.6), w=.4); L((10.8, 0), (13.4, 1.7), w=.4); L((17, 1.7), (20.2, 0), w=.4)
        for q in (((9.6, 1.9), (11.3, .4)), ((10.3, 3.6), (12.4, 1.3)), ((10.9, 5), (13.3, 2.5)), ((12.2, 5), (13.4, 3.8)), ((17.1, 5), (21.4, .9)), ((18.7, 5), (21.4, 2.6)), ((17.1, 3.3), (20.4, .3)), ((20.3, 5), (21.4, 4.1)), ((10.3, 12), (13.3, 8.8)), ((10.4, 10.2), (11.9, 8.7)), ((11.5, 12.6), (13.4, 10.6)), ((17.1, 11), (19.4, 8.7)), ((17.2, 12.6), (21.3, 8.8)), ((19.2, 12.6), (21.3, 10.6))): L(*q, w=.18)
        s.linie([(x+15.2, y-5), (x+15.2, y+2.6)], .15); s.linie([(x+15.2, y+8.9*k), (x+15.2, y+14.8*k)], .15)

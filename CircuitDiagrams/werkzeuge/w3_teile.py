"""WDC Index 3: Schriftfeldkopf zu w_teile (Rahmen D). Die Blattskripte blatt_W3_*.py sind aus blatt_W1_*.py entstanden, Unterschiede von Hand nach dem Foto eingetragen."""
from w_teile import *
# Namenszug zu AeM 405827 (Lesung unsicher), Bildpunkte im 16,4-fach vergroesserten Schriftfeld Bl. 4
_ZI = (((707,800),(728,790),(712,822),(738,815)), ((745,800),(738,822)), ((757,790),(738,860)), ((755,796),(772,792),(768,812),(750,818)), ((781,790),(765,850)), ((779,796),(792,793),(788,812),(774,816)), ((790,815),(801,806)))
class W3N(W3A):
    def kopf3(s, bl, bearb, init, ers, aend, titel, ms, striche, stand='2?.12.'):
        """aend = [(Nr, Mitteilung, Datum, 'H'|'Z'|None)] von unten nach oben; stand '' = im Foto nicht zu lesen"""
        s.ebene = 'Plan'; f = s.f
        for (x, x1, y, h), t in zip(titel, ('P8000/WDC.3', '(Winchester-Disk-Controller)', 'Stromlaufplan')): f(x, x1, y, h, t, .5)
        f(*ms, 4.4, 'Ms 889 433-3', .5); f(385.5, 393, 279, 3.4, 'EAW', .35); f(395.5, 403, 287, 2.2, 'WKEK'); f(402.2, None, 255.9, 3.3, '9', .4); f(409.5, None, 255.9, 3.3, str(bl), .4)
        f(232, 240, 269.8, 2.6, '1986'); a, b = (244.4, 255.3) if len(bearb) > 5 else (245, 252.6); f(a, b, 273.9, 2.6, bearb); f(244.6, 254.6, 278.1, 2.6, '8.1.87'); stand and f(245.5, 254, 286.5, 2.4, stand); f(293.8, 308.5, 286.6, 2.5, ers)
        for (n, t, d, u), y in zip(aend, (260.6, 256.3)):
            f(233.8, None, y, 2.5, n); f(240.6, 257, y, 2.5, 'ÄM '+t); f(260.4, 270.4, y, 2.4, d)
            if u == 'H': s.unterschrift('Heyer neu', 272.6, y, .8)
            if u == 'Z': [s.linie([(229+x/16.4, y-7.3+(q-704)/16.4+.6) for x, q in glatt(list(z))], .3) for z in _ZI]
        s.zug_('Beh'); stand and s.zug_('Mo'); init and s.zug_(init); [s.h_(y, x, x1, .25) for x, x1, y in striche]
    def klammer(s, x, y0, y1, b=2):
        """geschweifte Klammer, Spitze rechts"""
        m = (y0+y1)/2; s.linie(glatt([(x, y0), (x+b*.5, y0+.5), (x+b*.5, m-1), (x+b, m), (x+b*.5, m+1), (x+b*.5, y1-.5), (x, y1)]), .3)

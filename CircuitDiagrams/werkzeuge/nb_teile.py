"""Bausteine fuer die uebrigen Baugruppen (DRAM, Netzteil, Uhr, WDOS, WDC): A2-Blatt auf Grundlage von r8_teile.R8, frei beschriftbares Schriftfeld."""
from r8_teile import *
from r8_teile import ZUEGE
ZUEGE.update({
 'Heyroth': (370, 380, (((415,245),(378,338),(341,443)), ((369,355),(448,327)), ((485,243),(455,350),(429,453)), ((499,355),(572,350),(630,303),(611,273),(541,315),(504,385),(518,432),(572,420)), ((639,294),(649,362),(712,369),(775,261)), ((779,257),(723,397),(677,513),(639,593)), ((770,315),(761,385),(751,455)), ((761,385),(805,338),(835,345)), ((835,350),(821,408),(854,420),(891,350),(877,303),(845,345)), ((961,299),(933,397),(905,443)), ((938,327),(1027,280),(1132,222)), ((1097,222),(1038,350),(999,476)), ((1008,408),(1062,327),(1167,245)), ((1167,245),(1120,350),(1092,467)), ((1097,420),(1148,378),(1167,432),(1213,420),(1237,373),(1218,425),(1272,397)))),
})
ZUEGE['Heyer neu'] = (0, 0, tuple(tuple(((x-803)*2.06, (y-828)*2.06) for x, y in q) for q in (((860,735),(825,810),(803,822)), ((905,735),(870,810)), ((838,780),(885,775)), ((880,800),(915,780),(905,765),(890,790),(900,808),(930,795)), ((935,770),(930,800),(950,805),(985,770),(975,830),(960,870),(950,865),(955,845),(1000,815)),
 ((1000,810),(1030,785),(1020,768),(1005,790),(1015,810),(1050,795)), ((1065,765),(1075,790),(1060,810)), ((1070,785),(1095,770),(1140,770)))))   # Ursprung = linkes Ende der Zeilenlinie; Vorlage Stueckliste DRAM Bl. 2
def glatt(q):
    """Chaikin, Enden bleiben"""
    for _ in range(3): q = [q[0]]+[z for a, b in zip(q, q[1:]) for z in ((.75*a[0]+.25*b[0], .75*a[1]+.25*b[1]), (.25*a[0]+.75*b[0], .25*a[1]+.75*b[1]))]+[q[-1]]
    return q
class A2(R8):
    def unterschrift(s, n, x, y, k=1, w=.3):
        """Unterschrift geglaettet, (x, y) = Versatz bzw. bei 'Heyer neu' linkes unteres Ende"""
        ox, oy, z = ZUEGE[n]; [s.linie([(ox+x+a/70*k, oy+y+b/70*k) for a, b in glatt(list(q))], w) for q in z]
    def __init__(s, name, titel, rahmen=True):
        Plan.__init__(s, name, 594, 420, titel); s.name_ = name; rahmen_a2(s, True); schriftfeld(s, True); s.ebene = 'Plan'
    def f(s, x, x1, y, h, t, w=.3): return s.text(x, y, h, t, 'Schrift', w, x1=x1, sp=8, fix=True)
    def notiz(s, *q):
        """spaetere Handnotizen auf eigener, abschaltbarer Ebene: (x, y, Text, Hoehe)"""
        s.ebene = 'Notizen'; [s.text(x, y, h, t, sp=8, fix=True, farbe=.35) for x, y, t, h in q]; s.ebene = 'Plan'
    def feder(s, x, y, li=True, r=2.1):
        """Steckkontakt: Pfeil mit geschwungenen Fluegeln, Spitze bei (x, y)"""
        q = 1 if li else -1; s.linie([(x+q*3.4, y-r), (x+q*1.7, y-1.2), (x, y), (x+q*1.7, y+1.2), (x+q*3.4, y+r)], .25)
    def ring(s, x, y, r=.95): s.kreis(x, y, r, .3)
    def cv(s, x, y0, y, y1, b=2.2, pol=0):
        """Kondensator in senkrechter Leitung (Platten bei y-.7/y+.7); pol = Elko"""
        s.v_(x, y0, y-(1.2 if pol else .7)); s.v_(x, y+.7, y1); s.h_(y+.7, x-b, x+b, .7); s.rechteck(x-b, y-1.2, x+b, y-.5, .25) if pol else s.h_(y-.7, x-b, x+b, .5)
from nb_rahmen_d import rahmen_d
class A3(A2):
    """A3-Blatt mit Rahmen D"""
    def __init__(s, name, titel): Plan.__init__(s, name, 420, 297, titel); s.name_ = name; rahmen_d(s); s.ebene = 'Plan'
def _mitte(s, x, y, t, h):
    """Text mittig um x"""
    e = s.text(x, y, h, t, sp=6, fix=True); e['x0'] = x-(rechts(e)-x)/2; return e
A2.mitte_ = _mitte
from blatt_LP1_01 import LP as _LP
A2.strichel = _LP.strichel

"""Grundlage aller A2-Stromlaufplaene: Vordruck wie Leiterplatte Index 1, Schriftfeld-Eintraege, Bausteine fuer gedrehte Beschriftung. Vorlage: blatt_I4_03.py"""
import math
from plan_teile import Blatt, balken, rechts
from plan_zeichnen import Plan
from blatt_LP1_01 import rahmen_a2, schriftfeld
from plan_rahmen import stempel_nfd, stempel_datum
class BlattA2(Blatt):
    def __init__(s, name, bl, stand=''):
        Plan.__init__(s, name, 594, 420, f'P 8000/16.4 Stromlaufplan, Ms 889 255-2, Bl. {bl} von 14{stand}'); rahmen_a2(s, True); schriftfeld(s, True); s.bl = bl; s.ebene = 'Plan'
    def bus(s, *q, w=1.1): s.linie(list(q), w)
    def rtext(s, x, y, t, h=2.7, sp=8, roh=False):
        """Text von unten nach oben; x = Grundlinie, y = unteres Ende"""
        return s.text(0, 0, h, t if roh else balken(t), sp=sp, fix=True, dreh=(x, y, -90))
    def leiste(s, x0, x1, y, xs, name, nx, eins, unten=False, zu=5.5):
        """Steckleiste: gestrichelter Kasten mit Federn (y = Oberkante); erste Feder an 5P, letzte = Kontakt 1 an Masse; unten = Anschluesse nach unten"""
        def strich(a, b, z, l=3.4, g=1.5):
            n = max(1, round((b-a+g)/(l+g))); d = (b-a+g)/n; [s.h_(z, a+d*i, a+d*i+d-g) for i in range(n)]
        strich(x0, x1, y); strich(x0, x1, y+3.2); s.v_(x0, y, y+3.2); s.v_(x1, y, y+3.2); q = -1 if unten else 1; r = y+3.2 if unten else y; F = lambda z: r+q*z
        for x in xs: s.v_(x, *sorted((F(-1), F(1)))); s.L(*[(x-1.4*math.cos(math.pi*k/12), F(2.2-1.2*math.sin(math.pi*k/12))) for k in range(13)])
        a, b = xs[0], xs[-1]; s.L((a, F(-.5)), (a, F(-1.5)), (a-zu, F(-1.5))); s.volt(a-zu-(5.9 if zu > 5 else 4.6 if unten else 5.5) if unten else a-11, F(-1.5)+(2.1 if unten else 1.1), h=2.4); s.L((b, F(-.5)), (b, F(-1.8)), (b+(4.5 if unten else 2.9), F(-1.8))); s.v_(b+(4.5 if unten else 2.9), F(-1.8)-1.4, F(-1.8)+1.4, .4)
        s.ic(nx, y-1.2 if unten else y+7.2, name, 2.6); s.t(eins, y-1.2 if unten else y+6.7, '1', 2.4)
    def ruber(s, x, y0, y1): s.v_(x, y1, y0, .3)   # Balken links neben gedrehtem Text
    def rpin(s, x, y, n):
        """Pinnummer gedreht links neben senkrechter Leitung; y = unteres Ende"""
        return s.text(0, 0, 1.8, str(n), sp=6, fix=True, dreh=(x-.55, y, -90))
    def feld(s, titel=(456, 446.3), ms=(441.5, 465.5, 2), datum='01.07.', aend=((2, '405807', '1.7.88'),)):
        """Eintragungen im Schriftfeld; aend von unten nach oben"""
        e = lambda x, y, h, t, w=.3, sp=10: s.text(x, y, h, t, 'Schrift', w, sp=sp, fix=True)
        e(445.5, 361.7, 4.4, 'P 8000 / 16.4', .4, 18); e(439, 368.1, 4.4, 'Stromlaufplan', .4, 18); e(444, 388.9, 4.2, 'Ms  889 255  - 2', .4, 16); e(557, 393.2, 4.2, 'EAW', .4, 14)
        e(575.7, 358.2, 2.7, '14'); b = e(585.6, 358.2, 2.7, str(s.bl)); e(342, 379.7, 2.7, '88'); e(359.5, 386.2, 2.5, datum); e(423.3, 403.4, 2.3, 'gl.Nr.(1)')
        for i, (n, nr, d) in enumerate(aend):
            y = 364.6-7*i; e(340.5, y, 2.5, str(n)); e(350, y, 2.5, 'ÄM '+nr); e(377.5, y, 2.5, d)
            zug = lambda ox, oy, *z: [s.linie([(ox+a/120, oy+b/120) for a, b in q], .3) for q in z]
            if nr == '406054':   # anderes Kuerzel (nur Blatt 11, 1989)
                s.linie([(390+x/22, y-2.4+z/22) for x, z in ((10,20),(28,22),(50,6),(62,-12),(48,-8),(46,18),(60,32),(78,26),(92,8),(98,24),(112,6),(118,20),(134,4),(142,16),(158,0),(168,10),(190,-4),(212,-16),(214,-12))], .3)
                s.linie([(390+x/22, y-2.4+z/22) for x, z in ((206,20),(200,34),(206,46),(216,40),(218,24),(212,16),(206,20))], .3); continue
            zug(391, y-4, [(370,170),(420,140),(450,165),(440,250),(400,315),(355,400),(290,375),(240,405),(240,450),(290,420),(320,455)], [(520,270),(505,345),(470,395)], [(580,155),(625,110)], [(602,400),(602,402)])
        zug(385.5, 382.5, [(250,115),(215,195),(178,290),(155,400),(155,445),(215,440),(265,400)], [(425,240),(350,310),(295,375),(310,410),(345,435),(385,415),(425,385),(480,365),(478,440),(530,430),(590,395),(600,440),(680,410),(685,470),(710,480)],
            [(680,270),(715,250),(755,278)], [(885,268),(830,295),(798,345),(808,410),(850,445),(890,400),(915,320),(955,240)], [(915,320),(895,400),(895,450),(920,480)])

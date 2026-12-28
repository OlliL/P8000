"""Leiterplatte P8000/WDC, bestueckt, Ms 889 432-2, A2"""
from lp_w1 import *
from plan_teile import Blatt as Teile
ZIEL = 'Winchester-Disk-Controller/Index_1/svg/Leiterplatte_01'
def zeichne():
    p = grund('LPW1_01', 'P 8000/WDC Leiterplatte, bestückt, Ms 889 432-2'); platte(p); teile(p); stecker(p); achsen(p); tabellen(p)
    p.t(134, 12.4, '75,74', 4.2, 4, stift=.45); p.t(149, 12.4, 'mit  Lp  verklebt;  C1 mit', 2.8, 9, stift=.4); p.h_(13.4, 138, 197, .35); p.t(155.4, 17.6, 'Pos.  74  verklebt', 2.6, 8, stift=.4)
    p.linie([(138, 13.4), p.R(121, 83)], .35)
    p.t(307, 19.2, '39', 4.4, 8, stift=.45); p.h_(20.2, 304.3, 316, .35); p.linie([(304.3, 20.2), p.R(96.7, 72.2)], .35); a = p.R(73.7, 90.6); p.t(348, 20, '1', 4.4, stift=.45); p.h_(21.4, 345.8, 354, .35); p.linie([(345.8, 21.4), a], .35); p.dot(*a, .6)
    Teile.korrektur(p, 'Platz 400: 10D9 in 9D9', datum='28.12.2026'); feld(p, '889 432 - 432 - 4', 'bestückt', '3.2.88', 'Ms  889  432 - 2', 'WGSK', 'gl.Nr (   )'); return p

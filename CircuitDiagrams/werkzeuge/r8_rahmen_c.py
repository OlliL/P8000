"""Rahmen C (A2 ohne Feldeinteilung, Schriftfeld klein unten rechts), Vorbild 8-Bit-Rechner Stromlaufplan Blatt 3.
Der Scan ist rechts (x > 588) und unten (y > 416,5) abgeschnitten; dort bis zum Aussenrahmen ergaenzt."""
from plan_a2 import *
from plan_zeichnen import rechts
D, F = .3, .8
def rahmen_c(p):
    p.ebene = 'Rahmen'; V = lambda x0, x1, y, h, t: p.text(x0, y, h, t, 'Vordruck', h*.19, x1, 0, fix=True)
    p.versatz = (-5.6, 1.); R, U = 599., 418.4; p.rechteck(6.2, -.4, R, U, 1.2)   # Blattlage wie rahmen_a2
    p.h_(374.9, 411.3, R, F); p.v_(411.3, 374.9, U, F); p.v_(456.7, 374.9, U, .6); p.v_(499.1, 374.9, U, .6); p.v_(578, 374.9, U, F)
    for y in (379.3, 383.4, 387.6, 391.7, 395.9, 400.1, 404.2): p.h_(y, 411.3, 456.7, D)
    p.h_(408.5, 411.3, R, .6); p.h_(391.4, 456.7, R, .6); p.h_(395.9, 456.7, 499.1, .5); p.h_(400.1, 456.7, 499.1, D); p.h_(404.2, 456.7, 499.1, D)
    for x in (419.4, 437.4, 447.1): p.v_(x, 374.9, U, D)
    for x in (466.5, 477.9): p.v_(x, 391.4, 408.5, .5)
    for x0, x1, y, h, t in ((458.1, 497.1, 377.9, 2, 'Zulässige Abweichungen für Maße'), (458.4, 483.7, 381.1, 2, 'ohne Toleranzangabe'), (500.4, 527.3, 378.4, 2.1, 'Halbzeug und Werkstoff'), (500.8, 513.3, 394.6, 2.1, 'Benennung'), (500.8, 519.3, 411.9, 2.2, 'Zeichnungs-Nr.'), (579.7, 589.8, 394.8, 2.2, 'Maßstab'),
        (469.1, 474.3, 394.7, 2.3, 'Tag'), (484.1, 492.2, 394.7, 2.3, 'Name'), (459.3, 464.3, 399.1, 2.1, 'Gez.'), (459.1, 464.7, 403.1, 2.1, 'Gepr.'), (457.7, 465.6, 407.2, 2, 'St.gepr.'), (412.6, 417.9, 411.8, 1.9, 'Aus-'), (412.4, 418.2, 414.6, 1.9, 'gabe'), (420.2, 436.4, 413.3, 2, 'Änd.-Mitt.-Nr.'), (439.6, 444.2, 413.3, 2, 'Tag'), (448.5, 455.6, 413.3, 2, 'Name'), (579.7, 583.3, 412.2, 2.3, 'Bl.'), (579.7, 584.8, 416, 2.3, 'Anz.')): V(x0, x1, y, h, t)

"""Rahmenvorlagen. rahmen_b = A3-Vordruck (Ms ...-3)."""
def rahmen_b(p, passmass=True):
    """Nur was auf allen A3-Blaettern gleich ist; wechselnde Vordrucktexte setzt vordruck_b() je Blatt."""
    p.ebene = 'Rahmen'; T = lambda x0, x1, y, h, t: p.text(x0, y, h, t, 'Vordruck', h*.19, x1, 0, fix=True); d, m, s = .2, .4, .65
    p.rechteck(10, .4, 419.6, 296.6, .75);  # Aussenrahmen, oben/rechts/unten buendig an der Blattkante
    p.linie([(15, 5), (415, 5)], d); p.v_(15, 5, 292, d); p.v_(415, 5, 245.2, d); p.h_(292, 15, 227.2, d)
    for i in range(8):
        for y in (3.9, 295.5): 
            if y < 10 or i < 4: T(39.2+50*i, None, y, 2.4, str(i+1))
        if i < 7: p.v_(65+50*i, 0.8, 5, d)
        if i < 4: p.v_(65+50*i, 292, 296.2, d)
    for i, c in enumerate('ABCDEF'):
        y = (30.6, 80.9, 130.9, 180.9, 230.9, 274.8)[i]; T(11.4, None, y, 2.4, c)
        if i < 5: T(416.2, None, y, 2.4, c); p.h_(55+50*i, 10.6, 15, d)
        if i < 4: p.h_(55+50*i, 415, 419.4, d)
    if passmass:
        p.v_(30, 5.5, 22.7, m); p.v_(45.1, 5.5, 22.7, m); p.h_(12.1, 15.4, 45, .3); p.h_(19.3, 15.4, 45, d)
        T(17, 27.8, 9.4, 2.2, 'Paßmaß'); T(32.4, 43.1, 9.4, 2.2, 'Abmaße')
    # Eigentumsvermerk
    p.h_(277.7, 184.7, 227.2, d); p.v_(184.7, 277.7, 292, d)
    for y, w in ((282.6, [(188.1, 224.9, 'Diese Unterlage ist unser Eigentum.')]),
                 (285.6, [(188.2, 199, 'Mißbrauch,'), (202, 218.4, 'Vervielfältigung'), (220.8, 225.2, 'oder')]),
                 (288.6, [(188.1, 198.3, 'Mitteilung'), (200, 202.3, 'an'), (203.6, 209.5, 'Dritte'), (211, 215.3, 'wird'), (216.6, 225.2, 'verfolgt.')])):
        for a, b, t in w: T(a, b, y, 1.55, t)
    # Schriftfeld; schliesst unten und rechts an den Aussenrahmen an
    p.h_(245.2, 227.2, 419.6, s); p.v_(227.2, 245.2, 296.6, s); p.v_(274.7, 245.2, 296.6, s); p.v_(319, 245.2, 296.6, s); p.v_(401.6, 245.2, 296.6, s)
    p.v_(235.8, 245.2, 287.7, m); p.v_(255.1, 245.2, 287.7, .3); p.v_(264.7, 245.2, 287.7, .3)
    for i in range(7): p.h_(249.5+4.32*i, 227.2, 274.7, d)
    p.h_(279.5, 227.2, 274.7, m); p.h_(287.7, 227.2, 274.7, .55)
    for x in (238.9, 250.5, 263): p.v_(x, 287.7, 296.6, m)
    p.h_(261.9, 274.7, 419.6, s); p.h_(279.4, 274.7, 419.6, s)
    p.v_(284.8, 261.9, 279.4, m); p.v_(297.2, 261.9, 279.4, m)
    for y in (266.4, 270.8, 275): p.h_(y, 274.7, 319, d)
    p.h_(291.2, 319, 401.6, .3); p.h_(288.4, 401.6, 419.6, .5)
    T(228.7, 234.5, 283.2, 2.1, 'Aus-'); T(228.5, 234.6, 286.2, 2.1, 'gabe')
    T(257.7, 262.3, 284.4, 2.1, 'Tag'); T(265.8, 273.1, 284.4, 2.1, 'Name')
    T(278.7, 315.6, 248.8, 2.1, 'Zulässige Abweichungen für'); T(278.5, 315.6, 252.5, 2.1, 'Maße ohne Toleranzangabe')
    T(288.8, 293.4, 265.2, 2.1, 'Tag'); T(304.4, 311.7, 265.2, 2.1, 'Name')
    T(275.9, 281.6, 269.7, 2.1, 'Gez.'); T(276, 282.8, 274, 2.1, 'Gepr.'); T(275.9, 283.8, 277.6, 1.5, 'St.gepr.')
    T(320.6, 334.8, 242.6, 2.1, 'Oberfläche'); T(322.2, 354.7, 248.6, 2.1, 'Halbzeug und Werkstoff')
    T(321.2, 335.5, 265.2, 2.1, 'Benennung'); T(321, 340.6, 282.5, 2.1, 'Zeichnungs-Nr.'); T(404.8, 416.6, 265.9, 2.1, 'Maßstab')
    p.ebene = 'Plan'

def vordruck_b(p, halbzeug, nr):
    """Vordrucktexte, die von Blatt zu Blatt wechseln, frei kombinierbar.
    halbzeug: 'Halb-' (Bl. 7, 9, 13) oder 'Halbzeug-' (Bl. 6, 10, 12); nr: 'Nr.' (Bl. 7, 9) oder 'VP' (Bl. 6, 10, 12, 13)"""
    alt, p.ebene = p.ebene, 'Rahmen'
    z = {'Halb-': ((356.5, 389, 248.2, '(Herstellung aus anderen Halb-'), (356.8, 383.3, 250.3, 'zeugabmess. ist zulässig)')),
         'Halbzeug-': ((356.6, 394.8, 248.2, '(Herstellung aus anderen Halbzeug-'), (356.8, 378.4, 250.3, 'abmess. ist zulässig)'))}[halbzeug]
    for x0, x1, y, s in z: p.text(x0, y, 1.5, s, 'Vordruck', .285, x1, 0, fix=True)
    p.text(236.5, 284.4, 2.1, 'Änd.-Mitt. Nr.' if halbzeug == 'Halb-' else 'Änd.-Mitt.-Nr.', 'Vordruck', 2.1*.19, 254.4, 0, fix=True)
    for y, s in {'Nr.': ((285.7, 'Nr.'), (294.6, 'Nr.')), 'VP': ((282.7, 'VP'), (285.2, 'Nr.'), (291.8, 'P'), (294.3, 'Nr.'))}[nr]:
        p.text(403.2, y, 1.5, s, 'Vordruck', .285, sp=12, fix=True)
    p.ebene = alt

def dreher(x, y, winkel):
    import math
    c, s = math.cos(math.radians(winkel)), math.sin(math.radians(winkel)); return lambda a, b: (x+a*c-b*s, y+a*s+b*c)

def stempel_nfd(p, x, y, winkel=90, farbe=.35):
    """Stempel 'Nur fuer den Dienstgebrauch'. x, y = Textanfang auf der Grundlinie, winkel im Uhrzeigersinn (Masse nach GLE-Blatt 1)."""
    import math
    alt, p.ebene = p.ebene, 'Stempel'; z = dreher(x, y, winkel); pts = []
    for ex, ey, r, w in ((-3.9, -6.9, .8, 180), (65.9, -6.9, 3.6, 270), (65.9, 2.3, 3.6, 0), (-3.9, 2.3, .8, 90)):   # links fast eckig, rechts gerundet
        mx = ex+r if ex < 0 else ex-r; my = ey+r if ey < 0 else ey-r
        for k in range(9): a = math.radians(w+k*90/8); pts.append(z(mx+r*math.cos(a), my+r*math.sin(a)))
    p.linie(pts+pts[:1], .9, farbe)
    for a, t in ((0, 'Nur'), (10.2, 'für'), (18.5, 'den'), (28.7, 'Dienstgebrauch')):   # ueberall gleicher Buchstabenabstand, nie je Wort einpassen
        p.text(a, 0, 4.6, t, 'Stempel', .6, sp=2.5, dreh=(x, y, winkel), farbe=farbe, fix=True)
    p.ebene = alt

DATUM_SP = 14
def stempel_datum(p, x, y, winkel=90, farbe=.35, tag=True):
    """Datumsstempel 12.07.88: alle Zeichen gleich gross, gleich dick, gleiche Sperrung (Wunsch des Nutzers; Unterschiede im Scan kommen vom unsauberen Stempeln).
    tag=False: nur '07.88' abgedrueckt, endet an derselben Stelle"""
    from plan_zeichnen import rechts
    alt, p.ebene = p.ebene, 'Stempel'
    e = p.text(0, .4, 3, '12.07.88', 'Stempel', .42, sp=DATUM_SP, dreh=(x, y, winkel), farbe=farbe, fix=True); r = rechts(e)
    if not tag: e['s'] = '07.88'; e['x0'] = r-rechts(e)
    p.ebene = alt

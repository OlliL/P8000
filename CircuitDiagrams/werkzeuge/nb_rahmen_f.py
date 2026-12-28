"""Rahmen F: Schriftfeld 185 x 64 mm der Compact-Unterlagen (Rs 721 086/124, 1988). Vom Blattrand ist auf den Fotos nichts zu sehen: nur Blattumrandung (geschaetzt), keine Feldbuchstaben.
art 'plan' (handgezeichneter Vordruck) oder 'cad' (gedruckt, mit Blattfeldern). Rueckgabe: linke obere Ecke des Schriftfelds."""
def rahmen_f(p, art='plan'):
    p.versatz = (0, 0); p.ebene = 'Rahmen'; W, HB = p.b, p.h; p.rechteck(20, 5, W-5, HB-5, .8); x0, y0 = W-190, HB-69
    H = lambda y, a, b, w=.25: p.h_(y0+y, x0+a, x0+b, w); V = lambda x, a, b, w=.25: p.v_(x0+x, y0+a, y0+b, w)
    t = lambda a, b, y, h, s, k=.17: p.text(x0+a, y0+y, h, s, 'Aufrecht' if art == 'cad' else 'Vordruck', h*k, None if b is None else x0+b, 0, fix=True)
    H(0, 0, 185, .8); V(0, 0, 64, .8); [H(5*i, 0, 50) for i in range(1, 8)]; H(40, 0, 185, .5); [V(a, 0, 40, .35) for a in (8, 28, 40)]; V(50, 0, 64, .5); V(140, 0, 64, .5)
    [H(y, 0, 50) for y in (44.4, 48.5, 52.5, 56.4, 60.1)]; [V(a, 40, 64, .35) for a in (12.5, 25)]; H(20, 50, 185, .35); H(30, 140, 185, .35); H(57, 50, 140, .35); V(95, 57, 64)
    cad = art == 'cad'
    for q in ((1.5, 5.5, 38.6, 1.9, 'ÄZ'), (10, 24.5, 38.6, 1.9, 'Mitteilung'), (30.5, 37.5, 38.6, 1.9, 'Datum'), (42, 48.5, 38.6, 1.9, 'Name'), (15.5, 22.5, 43.2, 1.8, 'Datum'), (34, 40.5, 43.2, 1.8, 'Name'), (1, 8.7, 47.4, 1.8, 'Bearb.'), (1, 9.4, 51.5, 1.8, 'Konstr.'), (1, 11.2, 55.4, 1.8, 'Technol.'), (1, 9, 63.1, 1.8, 'Stand.'),
        (52, 80 if cad else 74, 3.3, 2.1, 'Halbzeug/Werkstoff' if cad else 'Halbzeug, Werkstoff'), (52, 66, 23.2, 2.1, 'Benennung'), (52, 73 if cad else 67.5, 43.2, 2, 'Dokumenten-Nr.' if cad else 'Zeichnungs-Nr.'), (52, 60, 60, 1.8, 'Ers. für'), (97, 108.5, 60, 1.8, 'Ers. durch'), (141.5, 149.5, 33, 1.8, 'Masse')): t(*q)
    if cad:
        for q in ((141.2, 165.2, 3.2, 1.9, 'Nichtangegebene'), (141.2, 168.5, 6.5, 1.9, 'Grenzabweichungen'), (141.2, 160, 23, 1.9, 'Maßstab (A3)'), (173, 181, 23, 1.9, 'Blatt'), (171, 176, 26.2, 1.8, 'Anz.'), (180.4, 183.8, 26.2, 1.8, 'Nr.')): t(*q)
        V(170, 0, 30, .35); V(177.7, 24.2, 30)
    else:
        for q in ((144.5, 170, 3.6, 2, 'zul. Abw. für Maße'), (144.5, 170, 7, 2, 'ohne Toleranzang.'), (141.5, 151.5, 23.4, 1.9, 'Maßstab')): t(*q)
    p.ebene = 'Plan'; return x0, y0

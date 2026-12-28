"""Rahmen E (A3, Vordruck mit Feldern 1-8/A-F, Passmass/Abmasse), Vorbild Stromversorgung: Leiterplatte Leistungsteil und Steuerteil. Masse aus dem Scan: E(px, py) -> Blatt-mm."""
E = lambda px, py: (20+(px-142)/7.88, 5.5+(py-160)/7.88)
def rahmen_e(p, eigentum=True, kopf='pass', tausch={}):
    """kopf 'pass' = Passmass-Tabelle und Halbzeugfeld (Stromversorgung), 'darg' = Zeile 'Dargestellt auf' (Uhr, WDOS); tausch = {Vordrucktext: Ersatz oder ''}"""
    alt = kopf == 'pass'
    p.versatz = (0, 0); p.ebene = 'Rahmen'; T, D, M = .8, .18, .45
    X = lambda q: E(q, 0)[0]; Y = lambda q: E(0, q)[1]
    H = lambda y, x0, x1, w=D: p.h_(Y(y), X(x0), X(x1), w); V = lambda x, y0, y1, w=D: p.v_(X(x), Y(y0), Y(y1), w)
    t = lambda x0, x1, y, h, s, k=.19: tausch.get(s, s) and p.text(X(x0), Y(y), h, tausch.get(s, s), 'Vordruck', h*k, x1 and X(x0+(x1-x0)*len(tausch.get(s, s))/len(s)), 0, fix=True)
    p.rechteck(X(142), Y(160), X(3264), Y(2412), T); H(193, 186, 3232); V(186, 193, 2380); V(3232, 193, 2008); H(2380, 186, 1806)
    for i in range(1, 8): x = 186+381*i; V(x, 160, 193); x < 1800 and V(x, 2380, 2412)
    for i in range(1, 6): y = 193+381*i-10; V and H(y, 142, 186); y < 2008 and H(y, 3232, 3264)
    for i in range(8): x = 372+381*i; t(x, None, 186, 2.8, str(i+1)); x < 1800 and t(x, None, 2405, 2.8, str(i+1))
    for i, c in enumerate('ABCDEF'): y = 386+381*i-(12 if i == 5 else 0); t(156, None, y, 2.8, c); y < 2008 and t(3240, None, y, 2.8, c)
    if alt: H(247, 190, 410, M); H(301, 190, 410, D); V(299, 197, 338, M); V(413, 197, 338, M); t(202, 283, 227, 2.6, 'Paßmaß'); t(317, 397, 227, 2.6, 'Abmaße')
    H(2008, 1806, 3264, T); V(1806, 2008, 2412, T); [H(y, 1806, 2168) for y in (2042, 2074, 2108, 2141, 2174, 2208, 2242)]; H(2276, 1806, 2168, .5); H(2340, 1806, 2168, .5); [V(x, 2008, 2340, .3) for x in (1871, 2019, 2092)]; [V(x, 2340, 2412, .3) for x in (1899, 1987, 2074)]
    V(2168, 2008, 2412, .5); V(2498, 2008 if alt else 2142, 2412, .5); V(3120, 2008 if alt else 2142, 2412, .5); H(2142, 2168, 2498, .5); [H(y, 2168, 2498, .25) for y in (2178, 2212, 2244)]; H(2278, 2168, 2498, .5); V(2243, 2142, 2278, .3); V(2334, 2142, 2278, .3)
    if not alt: H(2105, 2168, 3264, .3); t(2180, 2330, 2132, 2.6, 'Dargestellt auf')
    H(2144, 2498, 3264, .5); H(2281, 2498, 3264, .5); H(2370, 2498, 3114); H(2348, 3126, 3260)
    for q in ((2190, 2475, 2046, 2.3, 'Zulässige Abweichungen für'), (2196, 2474, 2070, 2.3, 'Maße ohne Toleranzangabe'), (2513, 2768, 2048, 2.3, 'Halbzeug und Werkstoff'), (2782, 3070, 2044, 1.7, '(Herstellung aus anderen Halbzeug-'), (2784, 2947, 2062, 1.7, 'abmess. ist zulässig)'))[:9 if alt else 0]+((2513, 2622, 2178, 2.3, 'Benennung'), (3150, 3236, 2181, 2.3, 'Maßstab'), (2513, 2662, 2312, 2.3, 'Zeichnungs-Nr.'), (2513, 2614, 2404, 2.3, 'Ersatz für'),
        (3130, 3155, 2312, 1.8, 'VP'), (3130, 3154, 2330, 1.8, 'Nr.'), (3130, None, 2372, 1.8, 'O'), (3130, 3152, 2392, 1.8, 'Nr.'), (1814, 1857, 2312, 2.3, 'Aus-'), (1812, 1861, 2334, 2.3, 'gabe'), (1875, 2016, 2322, 2.3, 'Änd.-Mitt.-Nr.'), (2036, 2076, 2322, 2.3, 'Tag'), (2100, 2160, 2322, 2.3, 'Name'), (2273, 2310, 2172, 2.3, 'Tag'), (2386, 2443, 2172, 2.3, 'Name'),
        (2180, 2222, 2207, 2.2, 'Gez.'), (2180, 2230, 2241, 2.2, 'Gepr.'), (2175, 2236, 2270, 1.9, 'St.gepr.')): t(*q)
    if eigentum:
        V(1475, 2254, 2380); H(2254, 1475, 1806)
        for y, x1, s in ((2297, 1784, 'Diese Unterlage ist unser Eigentum.'), (2320, 1786, 'Mißbrauch, Vervielfältigung oder'), (2345, 1784, 'Mitteilung an Dritte wird verfolgt.')): t(1500, x1, y, 2.1, s)
    p.ebene = 'Plan'

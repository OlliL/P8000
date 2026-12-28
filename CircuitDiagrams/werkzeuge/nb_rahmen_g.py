"""Rahmen G (A4 hoch, gleicher Vordruck wie Rahmen D ohne die Zeile Halbzeug/Werkstoff), Vorbild Winchester-Disk-Controller/Index_1/Stromlaufplan_05. Lagen = Rahmen D minus 210,6 mm. Vom Vordruck ist
im Scan der obere Rand nicht zu sehen (Blatt am Rand abgeschnitten); er ist wie bei Rahmen D gesetzt."""
def rahmen_g(p):
    p.versatz = (.1, -2.4); p.ebene = 'Rahmen'; q = 210.6; V = lambda x0, x1, y, h, t: p.text(x0, y, h, t, 'Vordruck', h*.19, x1, 0, fix=True); R, D, M = 1.1, .2, .35
    L, O, RE, U = .5, 3, 208.7, 298.8; p.rechteck(L, O, RE, U, 1.1); IL, IO, IR, IU, HX = 19.8, 9.9, 203.8, 291.5, 14.1
    p.rechteck(IL, IO, IR, IU, R); p.linie([(HX, IU), (HX, IO), (IL, IO)], R); p.h_(IU, HX, IL, R)
    TX, TY = [52.6+52.5*i for i in range(3)], [78.3, 150.7, 223.1]
    for x in TX: p.v_(x, O, IO, D); p.v_(x, IU, U, D)
    for y in TY: p.h_(y, HX, IL, D); p.h_(y, IR, RE, D)
    for i in range(4): x = 25.3+52.5*i; V(x, None, 8, 2.7, str(i+1)); V(x, None, 296.6, 2.7, str(i+1))
    for i, c in enumerate('ABCD'): V(16, None, 45.6+70.3*i, 2.6, c); V(205.3, None, 45.6+70.3*i, 2.6, c)
    def dreieck(*z): p.linie(list(z)+[z[0]], .1); p.el[-1]['voll'] = 1
    x, y = TX[1], TY[1]
    for v in (-1, 1): dreieck((RE, y+.8*v), (RE, y+4.5*v), (IR+.9, y+.8*v)); dreieck((x+1.1*v, U), (x+5.2*v, U), (x+1.1*v, IU+1))
    for x, t, l in ((4.8, 'Vervielfältigungen, Weitergabe an Dritte, Bekanntmachung oder andere Nutzung', 84.5), (7.6, 'dieses Konstruktionsdokumentes sind ohne Genehmigung nicht gestattet. Zuwider-', 84.5), (10.4, 'handlung zieht rechtliche Folgen nach sich.', 46.4)): p.text(0, 0, 1.8, t, 'Vordruck', .32, l, 0, dreh=(x, 290, -90), fix=True)
    # Schriftfeld
    A, B, C = 280.9-q, 371.2-q, 19.8; p.h_(248, IL, IR, M)
    for y in (252, 256.8, 261.6, 270.6, 274.9, 279, 283.1, 287.2): p.h_(y, C, A, D)
    p.h_(266.2, C, A, .6); [p.v_(x-q, 248, 266.2, D) for x in (238.9, 259.3, 271.4)]; [p.v_(x-q, 266.2, IU, D) for x in (243.6, 255.8)]; [p.v_(x, 248, IU, M) for x in (A, B)]
    p.h_(266.8, A, IR, M); p.h_(283.1, A, B, M); p.h_(257.3, B, IR, M); p.v_(400.1-q, 248, 257.3, M); p.v_(407.5-q, 249, 257.3, .4); p.v_(325.9-q, 283.1, IU, M)
    for x0, x1, y, h, t in ((282.9, 296.7, 251.6, 2.3, 'Benennung'), (283.1, 302.7, 270.4, 2.3, 'Zeichnungs-Nr.'), (283, 292.7, 286.6, 2.3, 'Ers. für'), (327.8, 341, 286.6, 2.3, 'Ers. durch'),
      (372.7, 383.7, 251.6, 2.3, 'Maßstab'), (400.9, 406.6, 251, 1.9, 'Bl.-Anz.'), (407.8, 413.3, 251, 1.9, 'Bl.-Nr.'), (372.7, 380.4, 260.7, 2.3, 'Masse'),
      (232.7, 236.4, 264.9, 2.4, 'ÄZ'), (242.4, 255.5, 264.9, 2.4, 'Mitteilung'), (260.9, 269.3, 264.9, 2.4, 'Datum'), (272.4, 279.9, 264.9, 2.4, 'Name'), (245.1, 253.3, 269.6, 2.4, 'Datum'), (264.5, 271.8, 269.6, 2.4, 'Name'),
      (231.8, 239.7, 273.9, 2.3, 'Bearb.'), (231.8, 240.9, 278, 2.3, 'Konstr.'), (231.8, 242, 282.1, 2.3, 'Technol.'), (231.8, 239.7, 290.3, 2.3, 'Stand.')): V(x0-q, x1-q, y, h, t)
    p.ebene = 'Plan'

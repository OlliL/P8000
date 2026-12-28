"""Index_1 Blatt 8 (Bustreiber), abgeleitet aus blatt_I4_08.py; Scan liegt schief und wellig, hier gerade gezeichnet."""
from plan_ableiten import ableiten
ZIEL = '16-Bit-Rechner/Index_1/svg/Stromlaufplan_08'
def zeichne():
    p = ableiten('I4_08', 'I1_08', 8, '11.11.', 'c'); H, V, L = p.h_, p.v_, p.L; D = p.punkte
    e = p.such('PHIDELAY', 58.6, 118.2); r = [q for q in p.el if q['t'] == 't' and q['s'] == '(Bl.3)' and abs(q['y']-118) < 1.5]; assert len(r) == 1; r[0]['s'] = '(Bl.3,6)'
    # --- 1D11 Pin 12/13 an MMUONH, D27 Pin 9/10 verbunden
    p.wegl((185.3, 110), (250, 85.2)); p.weg((219.9, 91.2, 221.5, 93)); p.wegl((223, 92.1)); V(185.3, 94.5, 129.4); H(124.4, 185.3, 200.5); H(129.4, 185.3, 200.5); D((185.3, 124.4))
    L((226, 92.1), (220.7, 92.1), (220.7, 99.4)); D((220.7, 99.4)); p.weg((299.8, 86, 301.6, 87.6), nur='k'); L((275.9, 76.6), (300.7, 76.6), (300.7, 86.8))
    # --- 7D22 Pin 9 offen (kein Massezeichen)
    p.weg((161, 218, 166.5, 218.6), nur='l')
    # --- freie Gatter
    p.gatter(85.7, 340.5, 96, 355.7, (87.6, 339.3, '1D9'), None, (89, 348), (86.8, 358.8, 'DL 011'), ((343.2, 1), (348, 2), (353.3, 13)), ((347.6, 12),), ht=2)
    for y in (343.2, 348, 353.3): H(y, 80.8, 85.7)
    H(347.6, 96, 100.6); p.gatter(86.5, 368.3, 95, 380.5, (88.2, 367.1, '2D6'), None, (89.8, 375.6), (86.8, 383.7, 'DL 004'), ((374.4, 1),), ((374.4, 2, 1),), '1', ht=2); H(374.4, 82.3, 86.5); H(374.4, 95, 100)
    p.korrektur('ZBUSACK- statt ..AK-', datum='28.12.2026'); return p

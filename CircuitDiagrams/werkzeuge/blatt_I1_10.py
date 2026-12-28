"""Index_1 Blatt 10 (CTC Ø, CTC 1, Baudraten, Paritaet), abgeleitet aus blatt_I4_10.py."""
from plan_ableiten import ableiten
ZIEL = '16-Bit-Rechner/Index_1/svg/Stromlaufplan_10'
def zeichne():
    p = ableiten('I4_10', 'I1_10', 10, '6.11.', 'c')
    p.weg((155.8, 98.5, 171, 110), (155.8, 200, 171, 211)); p.weg((44, 204.2, 81, 207.7)); p.H = p.h_
    if any(e['t'] == 'l' and e['p'][0][1] == 207.7 for e in p.el): p.wegl((60, 207.7))
    p.h_(207.7, 112.4, 126.7); p.punkt(112.4, 207.7)
    p.neu('5D16', (178.2, 72.8), '6^D16'); p.neu('5D16', (191, 134), '6^D16'); p.neu('D31', (136.4, 248), '2^D31', x0=134); p.neu('3N1', (57, 243.3), '6R5', x0=56.2); p.wegt('2', 61, 247.6)
    p.korrektur('CTC.1.CE- Bl.7 statt 1', '2D39, IEI statt IET', '2D31, Q1 statt Q2 (Pin 6)', datum='28.12.2026'); return p

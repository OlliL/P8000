"""Index_1 Blatt 14 (Busstecker X9 - X13), abgeleitet aus blatt_I4_14.py; geaendert ist die Belegungsliste."""
import blatt_I4_14 as B
from plan_ableiten import ableiten
ZIEL = '16-Bit-Rechner/Index_1/svg/Stromlaufplan_14'
TAUSCH = (('* BUS CLR PARITY-,1 *', '* BUS CLR PARITY-,1 TESTDATA-,8'), ('BUSA 3,8 MSDOSNMI,5 BUSA 2,8', 'BUSA 3,8 * BUSA 2,8'), ('BUS2CLOCK,1', '*'), ('BUSNVIACK-,2', '*'), ('TAPEQUIT-,10', '*'), ('BUSWAIT-,9', 'BUSWAIT-,6'))
def zeichne():
    alt, S = B.S, B.S
    for a, b in TAUSCH: assert S.count(a) == 1, a; S = S.replace(a, b)
    B.S = S
    try: p = ableiten('I4_14', 'I1_14', 14, '24.11.', 'c')
    finally: B.S = alt
    X = lambda r, k: 168.2+(32-r)*12.02+k*4.03
    p.wegl((X(24, 2), 240)); p.v_(X(24, 2), 209, 285.5)
    p.weg((X(12, 1)-.5, 213.9, X(8, 0)+1, 234.5), nur='l'); p.weg((X(8, 0)-1, 232.5, X(8, 0)+1, 234.7), nur='k')
    e = [q for q in p.el if q['t'] == 't' and q['s'] == 'Bl.1' and q.get('dreh') and abs(q['dreh'][0]-X(4, 2)+.85) < 1]; assert len(e) == 1; p.el = [q for q in p.el if q is not e[0]]
    return p

"""Stueckliste P 8000/16.4 (Index 4), REKONSTRUKTION aus Stromlaufplaenen Index 4 (Stand 1.7.88), Platinenfotos und Stueckliste Index 1.
_P: 'aus Index 1, Pos. n' uebernimmt Benennung, Stoff-Nr., Kat. und me woertlich; sonst steht als Stoff-Nr. 'offen'. Menge '?' = nicht belegt."""
from stl_daten1 import BLATT1
ALT = {}   # Lfd.-Nr. Index 1 -> (Benennung, Stoff-Nr., Kat., Bemerkung, 2. Benennungszeile)
for b in BLATT1:
    for q in b.split('\n'):
        if q[0] == '>': ALT[k] = ALT[k][:4]+(q[1:].split('|')[0],)
        else: m, n, k, s, c, r = q.split('|'); ALT[k] = (n, s, c, r, '')
_P = '''1|leiterplatte, genietet, 16.4|-
2|=2|1vd1-2vd1
2|diode sak 17|3vd1-4vd1
2|z-diode szx 21/8,2|1vd2-2vd2
2|transistor ss 219 d|1vt1-2vt1
2|transistor, typ offen|1vt2-2vt2
2|=3|1c1-2c1
4|=4|1c2-4c2
36|=79|1c3-36c3
12|=6|1c4-12c4
3|=7|1c5-3c5
1|=8|c6
2|kond 33pf|1c7-2c7
1|=10|c8|frequenz wie index 1, im plan ohne
1|=11|c9
1|kond, wert offen|c10
2|=12|1r1-2r1
2|=13|1r2-2r2
1|=14|1r3
4|=15|1r4-4r4
2|widerstand 33,2k|1r5-2r5
1|=17|r6
1|=18|r7
2|=19|1r8-2r8
3|=20|1r9-3r9
1|=83|r10
2|=22|1r11-2r11
2|widerstand 1,21k|1r12-2r12
2|widerstand 215|1r13-2r13
2|widerstand 21,5|1r14-2r14
1|widerstand, wert offen|r15
2|widerstand 464|1r16-2r16
5|widerstandsnetzwerk 4,7k|1n1-5n1
2|=24|1u1-2u1
2|koppler mb 104/4c|1u2-2u2
3|=25|1d1-3d1
2|=26|1d2-2d2
3|=27|1d3-3d3
4|=28|1d4-4d4
2|=29|1d5-2d5
6|=30|1d6-6d6
5|=31|1d7-5d7
3|=32|1d8-3d8
3|=33|1d9-3d9
1|=34|d10
3|=35|1d11-3d11
2|=36|1d12-2d12
1|=37|d13
4|=38|1d14-4d14
1|schaltkreis dl 112d|d15
5|=40|1d16-5d16
1|=41|d17
1|=42|d18
1|=43|d19
4|=44|1d20-4d20
2|=45|1d21-2d21
12|=46|1d22-12d22
1|=47|d23
5|=48|1d24-5d24
3|=49|1d25-3d25
5|=50|1d26-5d26
1|=51|d27
1|=52|d28
1|=53|d29
1|=54|d30
1|=55|d31
2|=56|1d32-2d32
3|schaltkreis 75154|1d33-3d33
1|=59|d35
3|=60|1d36-3d36
3|=61|1d37-3d37
2|=62|1d38-2d38
2|=63|1d39-2d39
4|=64|1d40-4d40
1|=65|1d41
1|=66|2d41
1|=67|3d41
1|=68|4d41
8|steckleiste|1p1-8p1
4|=70|fuer 1d41-4d41
?|=69|wie index 1 ?
?|=71|wie index 1 ?
?|=72|wie index 1 ?
?|=73|1xr1-3xr1
?|=74|wie index 1 ?
2|drahtverbindung, rot|d31-1d7-4d6, foto'''.split('\n')
# Stand 1989 (Bl. 2 und 4: 22.3.89, Bl. 11: 19.7.89) gegenueber der Liste
AEND = '''|stand 1989 (bl. 2, 4 und 11):||||
5|schaltkreis dl 004d statt 6||||platz 8 entfaellt
2|schaltkreis dl 000d statt 3||||platz 62 entfaellt
1|schaltkreis 7406pc||offen||d44, platz 8
1|schaltkreis u74hct00dk||offen||d42, platz 62
2|transistor sf 828 d||offen||1vt1-2vt1
>statt ss 219 d|
2|kond 1nf ? (schlecht lesbar)||offen||1c11-2c11
6|steckleiste statt 8||offen||5p1,6p1 entfallen
|fotos: d35 = z8001b1||||
|fotos: nur 1 zweig r12-r14,c7,vt2||||'''.split('\n')
def positionen():
    """-> Liste von Bloecken (je 1-3 Zeilen, werden nicht getrennt)"""
    o = [['*|p 8000/16.4, bestueckt||offen||']]
    for i, z in enumerate(_P, 1):
        m, n, r, *zu = z.split('|')
        if n[0] == '=': n, s, k, me, z2 = ALT[n[1:]]; me = me if m != '?' and me.startswith(('me', '33312')) else ''
        else: s, k, me, z2 = 'offen', '', '', ''
        if s.startswith('st') and me: me = me.split(',')[0]
        o.append([f'{m}|{n}|{i}|{s}|{k}|{me}']+([f'>{zu[0] if zu else z2 if z2.startswith("tgl") or z2.startswith("b1") else ""}|{r}'] if r != '-' else []))
    a = [];
    for z in AEND: (a[-1].append(z) if z[0] == '>' else a.append([z]))
    a[0:2] = [a[0]+a[1]]; return o+[[' |||||']+a[0]]+a[1:]
def blaetter(n=24):
    B = [[]]
    for p in positionen():
        if len(B[-1])+len(p) > n: B.append([])
        if not B[-1] and p[0].startswith(' '): p = p[1:]
        B[-1] += p
    return ['\n'.join(b) for b in B]
KOPF4 = dict(jahr='', datum='28.12.26', erfasst='(neu)', titel='p 8000/16.4 bestueckt', ausg='', aem='405807', nr='rekonstruktion')
HINWEIS = ('REKONSTRUKTION, keine Originalunterlage. Quellen: Stromlaufplan P 8000/16.4 (Stand 1.7.88), Platinenfotos, Stückliste Index 1.',
           '"offen" = Stoff-Nr. bzw. Angabe nicht bekannt.  "?" = nicht belegt.  Lfd.-Nr. neu vergeben.  Typ und Stoff-Nr. bei gleichem Wert aus Index 1 übernommen.')

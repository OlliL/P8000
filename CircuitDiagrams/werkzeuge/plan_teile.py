"""Bausteine fuer die Blattskripte: einheitliche Textarten und Symbole. Neue Blaetter: class Blatt benutzen (Vorlage blatt_I4_06.py).
Alle Texte stehen fest (kein Abgleich); Stift ist immer gleich breit. '^' vor einem Zeichen = Alt-Form."""
from plan_zeichnen import Plan, rechts
import plan_rahmen as Ra
import re
def balken(t):
    """I mit Querbalken ausser in PIO/SIO/UA..., Minus am Ende lang"""
    t = re.sub(r'-$', '^-', t); return t.replace('I', '^I')
class Blatt(Plan):
    def __init__(s, name, titel, halbzeug, nr, passmass=True):
        super().__init__(name, 420, 297, titel); Ra.rahmen_b(s, passmass); Ra.vordruck_b(s, halbzeug, nr)
    # --- Text
    def t(s, x, y, t, h=2.4, sp=10, **k): return s.text(x, y, h, t, sp=sp, fix=True, **k)
    def sig(s, x, linie, t, xr=None, b=None, h=2.7, hr=2.3, sp=8, roh=False):
        """Signalname ueber seiner Leitung, xr/b = Blattverweis"""
        k = .15 if linie in getattr(s, 'eng', ()) else 0   # s.eng = Leitungen mit engem Abstand nach oben: Text etwas tiefer
        e = s.text(x, linie-.8+k, h, t if roh else balken(t), sp=sp, fix=True)
        if b is not None: s.text(max(xr, rechts(e)+.45), linie-1+k, hr, f'(Bl.{b})', sp=19 if hr > 2.2 else 12, fix=True)
        return e
    def ic(s, x, y, t, h=2.7): return s.text(x, y, h, t.replace('D', '^D'), sp=10, fix=True)
    def pos(s, x, y, t): return s.text(x, y, 2.4, t, sp=10, fix=True)
    def typ(s, x, y, t, h=1.8): return s.text(x, y, h, t, sp=17 if h < 1.9 else 5, fix=True)
    def volt(s, x, y, t='5P', h=2.2): return s.text(x, y, h, t, sp=16, fix=True)
    def und(s, x, y, h=3.3): return s.text(x, y, h, '&', fix=True)
    def rt(s, x, t, xr, y, h=2.4, **k):
        """rechtsbuendig"""
        e = s.text(x, y, h, t, fix=True, **k); e['x0'] = xr-(rechts(e)-x); return e
    def pin(s, x, y, n, re=True, kreis=False, dy=0):
        """Pinnummer ueber der Leitung; x = Kastenkante; re = rechts vom Kasten"""
        d = 1.1 if kreis else .75; e = s.text(x+d, y-.6+dy, 1.8, str(n), sp=6, fix=True)
        if not re: e['x0'] = x-d-(rechts(e)-e['x0'])+.1
        return e
    def label(s, x, y, t, quer=False, h=2.4, sp=8):
        """Anschlussname im Kasten; quer: Balken ueber dem letzten Zeichen, 'alle': ueber allem"""
        e = s.text(x, y, h, t, sp=sp, fix=True)
        if quer: r = rechts(e); s.h_(y-h-.75, (x+.3 if quer == 'alle' else r-1.45), r-.25, .3)
        return e
    def hoch(s, x, y, t, h=1.8, sp=8): return s.text(0, 0, h, t, sp=sp, fix=True, dreh=(x, y, -90))   # von unten nach oben, x = Grundlinie
    # --- Symbole
    def kasten(s, x0, y0, x1, y1, *t, w=.45):
        s.rechteck(x0, y0, x1, y1, w); [s.v_(x, y0, y1, .35) for x in t]
    def L(s, *q, w=.25): s.linie(list(q), w)
    def punkte(s, *q): [s.punkt(*a) for a in q]
    def ringe(s, *q): [s.kreis(*a) for a in q]
    def rh(s, x0, x1, y): s.rechteck(x0, y-1.3, x1, y+1.3, .3)
    def rv(s, x, y0, y1): s.rechteck(x-1.35, y0, x+1.35, y1, .3)
    def masse(s, x, y, b=4.7): s.h_(y, x-b/2, x+b/2, .6)
    def pfeil(s, x, y, li=True, dx=3.8, dy=2.1, w=.25): s.linie([(x+(dx if li else -dx), y-dy), (x, y), (x+(dx if li else -dx), y+dy)], w)
    def korrektur(s, *z, datum='27.12.2026', ab=0, bis=277.7):
        """Block fuer unsere Berichtigungen, gleich gross ueber dem Eigentumsvermerk (A3) bzw. links unten am Schriftfeld (A2); z = kurze Eintraege (hoechstens 4)"""
        dx, dy = (107.7, 133.5) if s.b > 500 else (0, 0)
        s.h_(263.4+dy+ab, 184.7+dx, 227.2+dx, .25); s.v_(184.7+dx, 263.4+dy+ab, bis+dy, .25)
        for i, t in enumerate(z):
            e = s.text(186.2+dx, 267.2+dy+ab+i*3, 1.7, f'{datum}: {t}', sp=11, fix=True)
            assert rechts(e) < 226.6+dx, (t, rechts(e))
    # --- Schriftfeld von Hand; g = Abschnitte der grossen Schablone (x0, x1, Grundlinie, Text)
    def schriftfeld(s, bl, von, gross, ms, eaw, ers, jahr='88', jx=(277.9, 282.3), datum='01.07.', dx=(287.2, 296), kind=(0, 0, 1), am=(237, 253.5), ersatz=False):
        e = lambda x0, x1, y, h, t, w=.3: s.text(x0, y, h, t, 'Schrift', w, x1, fix=True)
        for q in gross: e(q[0], q[1], q[2], 4.2, q[3], .4)
        for q in ms: e(q[0], q[1], q[2], 4.3, q[3], .4)
        for q in (bl, von): e(q[0], q[1], q[2], 3.3, q[3], .4)
        e(230.5, 232.2, 278.6, 2.3, '2'); e(am[0], am[1], 278.6, 2.3, 'AM405807'); e(256.3, 263.7, 278.5, 2.3, '1.7.88')
        e(jx[0], jx[1], 265.4, 2.6, jahr); e(dx[0], dx[1], 269.9, 2.2, datum); e(eaw[0], eaw[1], eaw[2], 2.9, 'EAW')
        if ersatz: s.ebene = 'Rahmen'; s.text(321, 294.9, 2.1, 'Ersatz für', 'Vordruck', 2.1*.19, 335.2, 0, fix=True); s.ebene = 'Plan'
        e(ers[0], ers[1], ers[2], 2.4, 'gl.Nr.(1)' if ersatz else 'Ers.f. gl.Nr.(1)')
        zug = lambda ox, oy, f, *z: [s.linie([(ox+x/120*f, oy+y/120*f) for x, y in q], .3) for q in z]
        zug(305+kind[0], 266+kind[1], kind[2],
            [(250,115),(215,195),(178,290),(155,400),(155,445),(215,440),(265,400)], [(425,240),(350,310),(295,375),(310,410),(345,435),(385,415),(425,385),(480,365),(478,440),(530,430),(590,395),(600,440),(680,410),(685,470),(710,480)],
            [(680,270),(715,250),(755,278)], [(885,268),(830,295),(798,345),(808,410),(850,445),(890,400),(915,320),(955,240)], [(915,320),(895,400),(895,450),(920,480)])
        zug(264, 274.5, 1, [(370,170),(420,140),(450,165),(440,250),(400,315),(355,400),(290,375),(240,405),(240,450),(290,420),(320,455)], [(520,270),(505,345),(470,395)], [(580,155),(625,110)], [(602,400),(602,402)])
    # --- zusammengesetzt; li/re = ((y, Pinnummer[, 1 = Kreis]), ...)
    def pins(s, x, liste, re=True, ring=True):
        for q in liste:
            k = len(q) > 2 and q[2]; s.pin(x, q[0], q[1], re, k)
            if k and ring: s.kreis(x, q[0])
    def gatter(s, x0, y0, x1, y1, name, pos, sym, typ, li, re, zeichen='&', *t, ht=1.8):
        """name/pos/sym/typ = (x, y, Text) bzw. sym = (x, y)"""
        s.kasten(x0, y0, x1, y1, *t); s.ic(*name); pos and s.pos(*pos); s.typ(*typ, h=ht)
        if sym: (s.und(*sym) if zeichen == '&' else s.pos(sym[0], sym[1], zeichen))
        s.pins(x0, li, False); s.pins(x1, re)
    def sigs(s, *q):
        """(x, Leitung, Text, x Verweis, Blatt)"""
        for a in q: s.sig(*a)

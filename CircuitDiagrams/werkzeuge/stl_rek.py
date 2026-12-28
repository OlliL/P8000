"""Rekonstruierte Stuecklisten (keine Originalunterlage): stl_rek.py D3 [...]. Zeilen: Menge|Benennung|Stoff-Nr.|Kat.|me|Bemerkung ('>' = Fortsetzungszeile, '|' am Anfang = Zwischenzeile). Lfd.-Nr. wird neu vergeben; 'offen' = nicht bekannt."""
import sys, re, stl_zeichnen as Z
OF = '"offen" = Stoff-Nr. bzw. Angabe nicht bekannt.  "?" = nicht belegt.  Lfd.-Nr. neu vergeben.'
L = {}
L['D3'] = dict(ziel='Dynamischer-RAM/Index_3/svg/Stueckliste', titel='P 8000/DRAM.3', name='p 8000/1m byte-dram.3', aem='406057', kopf=['*|p 8000/1m byte-dram.3||offen||'],
 hinweis=('REKONSTRUKTION, keine Originalunterlage. Quellen: Bestückungsplan Ms 889 215-3 (Index 3), Platinenfotos, Stückliste DRAM Index 1.', OF+'  Typ und Stoff-Nr. bei gleichem Teil aus Index 1.'),
 zeilen='''1|leiterplatte, genietet|offen|||lp 3, plan: 1
1|diode vqa 17d-tgl 39723|319296173|00||vd1
1|kond 100/10 tgl 38928|332028240|00||c1
21|kond 100n|offen|||1c2-21c2
2|kond edvu-np0-47/2-63 tgl 35780|331117627|00||1c3-2c3
15|sws 33-5-23.207-200|329383084|00||1r1-15r1
4|sws 332-2-23.207-200|329382596|00||1r3-4r3
1|sws 3,01k-2-23.207-200|329382920|00||r4
1|sws 383-2-23.207-200|329382605|00||r5
2|schaltkreis dl 000d-tgl 39865|333184542|00||1d4-2d4
1|schaltkreis dl 002d-tgl 39865|333141152|00||d7
2|schaltkreis dl 004d-tgl 39865|333181542|00||1d1-2d1
2|schaltkreis dl 008d-tgl 39865|333180542|00||1d10-2d10
1|schaltkreis dl 010d-tgl 39865|333185542|00||d5
2|schaltkreis dl 020d-tgl 39865|333183542|00||1d8-2d8
1|schaltkreis dl 030d-tgl 39865|333188542|00||d3
1|schaltkreis dl 074d-tgl 39865|333141224|00||d6
1|schaltkreis 7406pc (uvr)|333240949|00||d13
2|schaltkreis k531 ip5p (74s280)|333214530|00||1d50-2d50
3|schaltkreis k531 kp11p(74s257)|333213531|00||1d11-3d11
4|schaltkreis dl 541d-tgl 43613|333117541|00||1d52-4d52
36|schaltkreis u61256 dc 12|offen|||1d14-36d14
1|haftetikett|6-928775-00-4|01||plan: 23
2|verbindung (wickelbruecke)|0-789329-03-4|||1xr1-2xr1
4|gestanzte bruecke, raster 2,5|offen|||1xr2-4xr2
6|wickelstift|offen|||1xl1-6xl1
1|steckverbinder, 96polig|offen|||x1
2|stift|offen|||plan: 26
2|lp-hebel|offen|||plan: 27'''.split('\n'),
 schluss=['|abweichung 256k byte-dram.3:||||', '14|sws 33-5-23.207-200|||| 1r1-14r1', '2|schaltkreis k531 kp11p(74s257)||||1d11-2d11', '36|schaltkreis u2164c20||||1d14-36d14', '|varianten -01 bis -04 = 256k,||||', '|-05 bis -08 = 1m, je moduladr. 0-3||||'])
L['UH'] = dict(ziel='Uhr/svg/Stueckliste', titel='P 8000/Timer', name='p 8000/timer', aem='405801', kopf=['*|p 8000/timer||offen||'],
 hinweis=('REKONSTRUKTION, keine Originalunterlage (Original: Rs St 721 066-066-4, liegt nicht vor). Quellen: Bestückungsplan', 'Rs 721 066-3, Stromlaufplan, Platinenfotos.  "offen" = Stoff-Nr. nicht bekannt.  "?" = gedeutet.  Lfd.-Nr. neu vergeben.'),
 zeilen='''1|leiterplatte rs 721 065|offen|||plan: 1
4|diode vqa 27h|offen|||1vd1-4vd1
3|diode say 17 tgl 25184 12/4|319153017|00||1vd2-3vd2
1|transistor sc 307e-tgl 37871|319157241|00||vt1
6|kond 100n|offen|||1c1-6c1
1|kond 100/10 tgl 38928|332028240|00||c2
1|kond 1/80|offen|||c3
3|widerstand 23,7k|offen|||1r1-3r1
3|widerstand 68,1k|offen|||1r2-3r2
2|widerstand 18,7k|offen|||1r3-2r3
1|widerstand 261|offen|||r4
3|widerstandsnetzwerk 9x 4,7k|offen|||1n1-3n1
1|schaltkreis ds 8286d-tgl 42622|333144986|00||d1
1|schaltkreis v 4035d|offen|||d2
1|schaltkreis u74hct04|offen|||d3
1|schaltkreis dl 032d-tgl 43606|333117032|00||d4
1|schaltkreis dl 003d-tgl 39865|333187542|00||d5
1|schaltkreis u74hct138dk|offen|||d6
1|schaltkreis dl 030d-tgl 39865|333188542|00||d7
1|schaltkreis dl 8121d|offen|||d8
6|schaltkreis u 40098d|offen|||1d9-6d9
1|digitales zeitmodul u 1301|offen|||d10, plan: 11
7|nietmutter ?|offen|||plan: 12
2|knopfzelle sr44 ?|offen|||b1, plan: 24
2|batteriehalter ?|offen|||plan: 25
1|abdeckplatte ?|offen|||plan: 26
4|zylinderschraube ?|offen|||plan: 27
4|scheibe ?|offen|||plan: 28
0|schraubensicherungslack|offen|||plan: 29
2|stift|offen|||plan: 30
2|lp-hebel|offen|||plan: 31
1|steckverbinder, 96polig|offen|||x1
1|steckverbinder, 10polig ?|offen|||x2'''.replace('\n0|', '\n |').split('\n'), schluss=[])
L['WD1'] = dict(ziel='WDOS/svg/Stueckliste_CPU', titel='P 8000/WDOS, CPU-Karte 721 070', name='p 8000 wdos/cpu-karte', aem='405801', kopf=['*|p 8000 wdos/cpu-karte 721 070||offen||'],
 hinweis=('REKONSTRUKTION, keine Originalunterlage (Original: Rs St 721 070-070-4, liegt nicht vor). Quellen: Bestückungsplan', 'Rs 721 070-3, Platinenfotos.  "offen" = Stoff-Nr. nicht bekannt.  "?" = gedeutet.  Lfd.-Nr. neu vergeben.'),
 zeilen='''1|leiterplatte rs 721 069|offen|||
1|diode vqa 17c|offen|||vd1
15|kond 100n|offen|||1c1-15c1
1|kond 0,047u|offen|||c2
2|widerstand 301|offen|||1r1-2r1
4|widerstand 1,87k|offen|||1r2-4r2
1|schaltkreis 80286|offen|||d1
1|schaltkreis u80612 fc06|offen|||d3
1|schaltkreis u80606 fc06|offen|||d4
1|schaltkreis ds 8212d|offen|||d5
3|schaltkreis ds 8282d-tgl 42623|333144982|00||1d6-3d6
2|schaltkreis ds 8287d|offen|||1d7-2d7
2|schaltkreis k531 ip5p (74s280)|333214530|00||1d8-2d8
3|schaltkreis dl 074d-tgl 39865|333141224|00||1d9-3d9
2|schaltkreis dl 030d-tgl 39865|333188542|00||1d10-2d10
1|schaltkreis dl 010d-tgl 39865|333185542|00||d11
1|schaltkreis dl 008d-tgl 39865|333180542|00||d12
1|schaltkreis dl 004d-tgl 39865|333181542|00||d13
1|schaltkreis dl 003d-tgl 39865|333187542|00||d14
1|schaltkreis dl 002d-tgl 39865|333141152|00||d15
2|schaltkreis dl 000d-tgl 39865|333184542|00||1d16-2d16
1|kuehlkoerper ?|offen|||plan: 22
2|stift|offen|||plan: 23
2|lp-hebel|offen|||plan: 24
1|steckverbinder, 96polig|offen|||xs1 (x1)
2|steckverbinder, 26polig|offen|||1xs2-2xs2'''.split('\n'), schluss=['|d2 und x4 sind nicht bestueckt||||'])
L['WD2'] = dict(ziel='WDOS/svg/Stueckliste_RAM', titel='P 8000/WDOS, RAM-Karte 721 074', name='p 8000 wdos/ram-karte', aem='', kopf=['*|p 8000 wdos/ram-karte 721 074||offen||'],
 hinweis=('REKONSTRUKTION nach Platinenfotos, keine Originalunterlage. "pl" = Platz nach eigener Zählung (Leiterplatte_RAM_Rekonstruktion).', '"offen" = Stoff-Nr. bzw. Wert nicht bekannt.  "?" = gedeutet.  Lfd.-Nr. neu vergeben.'),
 zeilen='''1|leiterplatte 721 073|offen|||
2|schaltkreis dl 299d|offen|||pl 1, 2
1|schaltkreis dl 008d-tgl 39865|333180542|00||pl 3
2|schaltkreis dl 004d-tgl 39865|333181542|00||pl 4, 12
2|schaltkreis dl 002d-tgl 39865|333141152|00||pl 5, 7
4|schaltkreis dl 000d-tgl 39865|333184542|00||pl 6,8,10,11
1|schaltkreis dl 010d-tgl 39865|333185542|00||pl 9
1|schaltkreis r 8207-8|offen|||pl 13
1|schaltkreis dl 003d-tgl 39865|333187542|00||pl 14
1|schaltkreis ds 8205d-tgl 39866|333318935|00||pl 15
2|schaltkreis dl 541d-tgl 43613|333117541|00||pl 16, 18
2|schaltkreis ds 8282d-tgl 42623|333144982|00||pl 17, 21
2|schaltkreis ds 8287d|offen|||pl 19, 20
36|schaltkreis km 41256 ap-12|offen|||pl 22-57
26|widerstand, werte offen|offen|||
39|kondensator blau (100n ?)|offen|||
2|kondensator orange, wert offen|offen|||
1|kondensator gelb, wert offen|offen|||
1|kuehlkoerper ?|offen|||auf pl 13
1|steckverbinder, 96polig|offen|||x1
2|flachbandkabel, 26polig|offen|||zur cpu-karte'''.split('\n'), schluss=['|3 widerstaende tragen "1k0"||||', '|die uebrigen sind nicht lesbar||||'])
def namen(r):
    m = re.match(r'(\d+)([a-z]+\d+)-(\d+)\2', r); return [f'{i}{m[2]}' for i in range(int(m[1]), int(m[3])+1)] if m else [r.split(',')[0]] if re.match(r'\d*[a-z]+\d+(,|$)', r) else []
def x_ok(r): return not r.startswith('b1')
def bloecke(d):
    o = [d['kopf'][:]]; i = 0; seen = set()
    for z in d['zeilen']:
        if z[0] == '>': o[-1].append(z); continue
        m, n, s, k, me, r = z.split('|'); i += 1; q = namen(r)
        if q and m not in '? ' and x_ok(r) and len(q) != int(m): print('Menge ungleich Namen:', z)
        for x in q:
            if x in seen: print('doppelt', x)
            seen.add(x)
        o.append([f'{m}|{n}|{i}|{s}|{k}|{r}'])
    d['n'] = i; d['namen'] = seen; s = []
    for z in d['schluss']:
        if z and z[0] not in '~|' : m, n, _, a, b, r = z.split('|'); z = f'{m}|{n}||||{r.strip()}'
        elif z.startswith('|'): z = ' '+z
        s.append(z)
    return o+([[' |||||']+s] if s else [])
def bauen(k, n=24):
    d = L[k]; B = [[]]
    for p in bloecke(d):
        if len(B[-1])+len(p) > n: B.append([])
        if not B[-1] and p[0].startswith(' ||'): p = p[1:]
        B[-1] += p
    T = d['titel']+', Stückliste (Rekonstruktion, keine Originalunterlage)'; S = []; z = d['ziel']; K = dict(jahr='', datum='28.12.26', erfasst='(neu)', titel=d['name'], ausg='', aem=d['aem'], nr='rekonstruktion')
    for i, t in enumerate(B, 1):
        b = Z.Blatt(); Z.vordruck(b); Z.fuellen(b, '\n'.join(t), i, K, '', str(d['n']) if i == len(B) else None); b.eb = 'Rekonstruktionsvermerk'
        for j, h in enumerate(d['hinweis']): b.t(11.6, 10+4.3*j, h, 'N' if j == 0 else 'V', h=3.3 if j == 0 else 2.9)
        S.append(b); Z.svg(b, Z.AB.svg(f'{z}_{i:02d}.svg'), T+f', Bl. {i}')
    Z.fertig(S, z, T); print(d['n'], 'Positionen')
if __name__ == '__main__': [bauen(k) for k in sys.argv[1:]]

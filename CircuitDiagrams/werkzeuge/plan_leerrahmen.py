"""Schreibt die leeren Rahmenvorlagen A (A2), B (A3), C (A2, schmales Schriftfeld), D und E (A3), F (A2/A3, Compact) und G (A4) als SVG + PDF nach <ZIEL>/Rahmen (ohne die je Blatt wechselnden Texte)."""
import os
from plan_basis import ZIEL; import plan_zeichnen as Z; from plan_rahmen import rahmen_b; from blatt_LP1_01 import rahmen_a2, schriftfeld; from r8_rahmen_c import rahmen_c
from nb_rahmen_d import rahmen_d; from nb_rahmen_e import rahmen_e; from nb_rahmen_f import rahmen_f; from nb_rahmen_g import rahmen_g
os.makedirs(f'{ZIEL}/Rahmen', exist_ok=True)
def a2(p): rahmen_a2(p, True); schriftfeld(p, True)
for n, b, h, t, f in (('A_A2', 594, 420, 'A (A2)', a2), ('B_A3', 420, 297, 'B (A3)', rahmen_b), ('C_A2', 594, 420, 'C (A2, Schriftfeld schmal, ohne Feldeinteilung)', rahmen_c),
  ('D_A3', 420, 297, 'D (A3, Vordruck wie A)', rahmen_d), ('E_A3_Passmass', 420, 297, 'E (A3, mit Passmaß-Tabelle)', rahmen_e), ('E_A3_Dargestellt', 420, 297, 'E (A3, mit Zeile „Dargestellt auf“)', lambda p: rahmen_e(p, kopf='darg')),
  ('F_A2_Plan', 594, 420, 'F (A2, P8000 compact, handgezeichnet)', rahmen_f), ('F_A3_CAD', 420, 297, 'F (A3, P8000 compact, CAD)', lambda p: rahmen_f(p, 'cad')), ('G_A4', 210, 297, 'G (A4 hoch, Vordruck wie D)', rahmen_g)):
    p = Z.Plan('Rahmen_'+n, b, h, 'P8000 Rahmen '+t); f(p); z = f'{ZIEL}/Rahmen/Rahmen_{n}'
    if n[0] in 'ABC' and os.path.exists(z+'.svg'): continue   # A, B, C sind abgenommen, nicht ueberschreiben
    Z.svg(p, z+'.svg'); Z.pdf(p, z+'.pdf'); print(z)

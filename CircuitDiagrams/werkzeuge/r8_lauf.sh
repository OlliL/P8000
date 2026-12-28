#!/bin/bash
# Blatt bauen, Abstaende pruefen, sechs reine Ausschnitte (_arbeit/n_BLATT_1..6.png) und Vergleiche (d_...): r8_lauf.sh R8_01
cd "$(dirname "$0")"; export OMP_NUM_THREADS=1; P=${P8000_PYTHON:-$HOME/.cache/p8000-env/bin/python}
$P plan_bauen.py $1 || exit 1
$P plan_abstand.py $1 .1 | tail -25 &
$P plan_pruefen.py $1 | tail -8 &
i=0; for q in "20 5 215 215" "20 205 215 415" "205 5 400 215" "205 205 400 415" "390 5 594 215" "390 205 594 415"; do $P plan_diff.py $1 $1 $q 1900 >/dev/null & done
$P - $1 <<'X' &
import sys; from PIL import Image; Image.MAX_IMAGE_PIXELS = None; a = Image.open(f'_arbeit/{sys.argv[1]}_neu.png').convert('L')
for i, q in enumerate(((20, 5, 215, 215), (20, 205, 215, 415), (205, 5, 400, 215), (205, 205, 400, 415), (390, 5, 594, 215), (390, 205, 594, 415)), 1): a.crop([10*z for z in q]).save(f'_arbeit/n_{sys.argv[1]}_{i}.png')
X
wait

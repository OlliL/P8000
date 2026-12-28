#!/bin/bash
# Alles neu bauen (SVG je Blatt, Gesamt-PDFs): bau_alle.sh [parallele Prozesse, sonst 4]
cd "$(dirname "$0")"; P=${P8000_PYTHON:-$HOME/.cache/p8000-env/bin/python}; export OMP_NUM_THREADS=1; N=${1:-4}
$P -c 'import stl_zeichnen'   # legt die gewandelten Schriften an, bevor parallel gebaut wird
{ for b in blatt_*.py; do b=${b#blatt_}; echo "plan_bauen.py ${b%.py} einzeln"; done
  echo stl_zeichnen.py; echo stl_zeichnen4.py; echo stl_zeichnen8.py
  for k in DR LT ST W1 W1V; do echo "stl_neu.py $k"; done; for k in D3 UH WD1 WD2; do echo "stl_rek.py $k"; done; } | xargs -P$N -I{} sh -c "$P {} > /dev/null || echo FEHLER: {}"
$P plan_leerrahmen.py; $P ablage.py

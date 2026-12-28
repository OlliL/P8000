#!/bin/bash
# bau.sh NAME: bauen, dann parallel Texte pruefen und enge Stellen melden; reine Zeichnung verkleinert nach _arbeit/z1.png
cd "$(dirname "$0")"; P=${P8000_PYTHON:-$HOME/.cache/p8000-env/bin/python}; export OMP_NUM_THREADS=2; rm -f _arbeit/z1.png
$P plan_abstand.py $1 .05 > _arbeit/abst_$1.txt 2>&1 &
$P plan_bauen.py $1 > _arbeit/bau_$1.txt 2>&1 || { tail -20 _arbeit/bau_$1.txt; exit 1; }
grep -v "Ueberlappung: +\?U /" _arbeit/bau_$1.txt
$P plan_pruefen.py $1 | tail -6 &
$P -c "import cv2; i=cv2.imread('_arbeit/$1_neu.png',0); cv2.imwrite('_arbeit/z1.png',cv2.resize(i,(2000,int(i.shape[0]*2000/i.shape[1])),interpolation=cv2.INTER_AREA))"
wait; tail -${2:-45} _arbeit/abst_$1.txt

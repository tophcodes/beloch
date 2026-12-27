# The layer order: one value per pair of overlapping faces.
# A strip X | Y | Z folded at both creases, seen from above and from the side.
set terminal svg size 1100,430 font "Helvetica,15" background rgb "white"
set output "layers.svg"
unset key; unset border; unset tics
set style fill solid 1.0 noborder
set multiplot layout 1,2
blue = "#cfdcee"; sand = "#f1dfbf"; rose = "#ecd0d0"; edge = "#4a5a70"

# --- panel 1: the paper
set xrange [-0.4:4.4]; set yrange [-1.7:2.4]
set size ratio -1
set object 1 polygon from 0,0 to 1,0 to 1,1 to 0,1 to 0,0 fc rgb blue fs solid border lc rgb edge lw 2 behind
set object 2 polygon from 1,0 to 2,0 to 2,1 to 1,1 to 1,0 fc rgb sand fs solid border lc rgb edge lw 2 behind
set object 3 polygon from 2,0 to 4,0 to 4,1 to 2,1 to 2,0 fc rgb rose fs solid border lc rgb edge lw 2 behind
set label 1 "X" at 0.5,0.5 center
set label 2 "Y" at 1.5,0.5 center
set label 3 "Z" at 3,0.5 center
set label 4 "Papier: drei Flächen, zwei Falten" at 2,1.9 center
set label 5 "gefaltet liegen X und Y auf [0,1]," at 2,-0.7 center tc rgb edge
set label 6 "Z auf [0,2]" at 2,-1.2 center tc rgb edge
plot NaN

# --- panel 2: side view of the folded strip, layers pulled apart
unset object 1; unset object 2; unset object 3
unset label 1; unset label 2; unset label 3; unset label 5; unset label 6
set xrange [-0.9:3.4]; set yrange [-1.7:2.4]
set size noratio
h = 0.16
set object 1 rectangle from 0,1.2 to 1,1.2+h fc rgb "#5b7fb5"
set object 2 rectangle from 0,0.6 to 1,0.6+h fc rgb "#c9963c"
set object 3 rectangle from 0,0.0 to 2,0.0+h fc rgb "#b56b6b"
# fold X-Y at the right end (table x = 1), fold Y-Z at the left end (table x = 0)
set arrow 1 from 1,1.2+h/2 to 1.22,0.98 nohead lc rgb edge lw 2
set arrow 2 from 1.22,0.98 to 1,0.6+h/2 nohead lc rgb edge lw 2
set arrow 3 from 0,0.6+h/2 to -0.22,0.38 nohead lc rgb edge lw 2
set arrow 4 from -0.22,0.38 to 0,0.0+h/2 nohead lc rgb edge lw 2
set label 1 "X" at -0.55,1.28 center
set label 2 "Y" at -0.55,0.68 center
set label 3 "Z" at -0.55,0.08 center
set label 4 "Tisch von der Seite, Schichten auseinandergezogen" at 1.2,1.9 center
set arrow 5 from 0,-0.25 to 1,-0.25 heads size 0.06,90 lc rgb edge lw 1
set arrow 6 from 1,-0.25 to 2,-0.25 heads size 0.06,90 lc rgb edge lw 1
set label 5 "X über Y" at 0.5,-0.6 center
set label 8 "X über Z" at 0.5,-1.0 center
set label 9 "Y über Z" at 0.5,-1.4 center
set label 6 "nur Z:" at 1.5,-0.6 center
set label 7 "kein Paar" at 1.5,-1.0 center
plot NaN
unset multiplot

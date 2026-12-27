# What a sheet is: convex faces that share no place and hang together.
set terminal svg size 1250,430 font "Helvetica,15" background rgb "white"
set output "sheet.svg"
unset key; unset border; unset tics
set style fill solid 1.0 noborder
set multiplot layout 1,3
set size ratio -1
set xrange [-0.5:3.5]; set yrange [-1.5:3.6]
blue = "#cfdcee"; sand = "#f1dfbf"; rose = "#ecd0d0"; mint = "#d3e8d6"; edge = "#4a5a70"; green = "#2e8b57"; red = "#c0392b"

# --- panel 1: a convex sheet is one face
set object 1 polygon from 0,0 to 3,0 to 3,3 to 0,3 to 0,0 fc rgb blue fs solid border lc rgb edge lw 2 behind
set label 1 "A" at 1.5,1.5 center
set label 4 "ein Quadrat: eine Fläche" at 1.5,3.35 center
set label 5 "" at 0,0
plot NaN

# --- panel 2: an L-shaped sheet, two convex faces and a flat hinge
set object 1 polygon from 0,0 to 3,0 to 3,1.3 to 0,1.3 to 0,0 fc rgb blue fs solid border lc rgb edge lw 2 behind
set object 2 polygon from 0,1.3 to 1.3,1.3 to 1.3,3 to 0,3 to 0,1.3 fc rgb sand fs solid border lc rgb edge lw 2 behind
set label 1 "A" at 1.9,0.65 center
set label 2 "B" at 0.65,2.3 center
set arrow 1 from 0,1.3 to 1.3,1.3 nohead lc rgb edge lw 2 dt 2 front
set label 4 "ein L: zwei Flächen, ein flaches Scharnier" at 1.5,3.35 center
set label 5 "nicht konvex, aber jede Fläche ist es" at 1.5,-0.6 center tc rgb green
plot NaN

# --- panel 3: a frame with a hole, four convex faces
unset arrow 1
set object 1 polygon from 0,0 to 3,0 to 3,0.9 to 0,0.9 to 0,0 fc rgb blue fs solid border lc rgb edge lw 2 behind
set object 2 polygon from 0,0.9 to 0.9,0.9 to 0.9,2.1 to 0,2.1 to 0,0.9 fc rgb sand fs solid border lc rgb edge lw 2 behind
set object 3 polygon from 0,2.1 to 3,2.1 to 3,3 to 0,3 to 0,2.1 fc rgb rose fs solid border lc rgb edge lw 2 behind
set object 4 polygon from 2.1,0.9 to 3,0.9 to 3,2.1 to 2.1,2.1 to 2.1,0.9 fc rgb mint fs solid border lc rgb edge lw 2 behind
set label 1 "A" at 1.5,0.45 center
set label 2 "B" at 0.45,1.5 center
set label 3 "C" at 1.5,2.55 center
set label 6 "D" at 2.55,1.5 center
set label 7 "Loch" at 1.5,1.5 center tc rgb red
set label 4 "ein Rahmen: vier Flächen um ein Loch" at 1.5,3.35 center
set label 5 "lokal in Ordnung, aber die zitierten" at 1.5,-0.6 center tc rgb red
set label 8 "Sätze gelten nur ohne Loch" at 1.5,-1.1 center tc rgb red
plot NaN
unset multiplot

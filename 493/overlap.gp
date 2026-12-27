# Overlap: the images of two faces share a place on the table.
set terminal svg size 1180,430 font "Helvetica,15" background rgb "white"
set output "overlap.svg"
unset key; unset border; unset tics
set style fill solid 1.0 noborder
set multiplot layout 1,3
set size ratio -1
set xrange [-0.4:4.4]; set yrange [-1.6:3.0]
blue = "#cfdcee"; sand = "#f1dfbf"; edge = "#4a5a70"; green = "#2e8b57"; red = "#c0392b"
L = 0.9; W = 20
wx(px,a) = px + L*cos(a*pi/180)
wy(py,a) = py + L*sin(a*pi/180)

# --- panel 1: the paper
set object 1 polygon from 0,0 to 2,0 to 2,2 to 0,2 to 0,0 fc rgb blue fs solid border lc rgb edge lw 2 behind
set object 2 polygon from 2,0 to 4,0 to 4,2 to 2,2 to 2,0 fc rgb sand fs solid border lc rgb edge lw 2 behind
set label 1 "A" at 0.3,1.7 center
set label 2 "B" at 3.7,1.7 center
set object 3 polygon from 3,0.8 to wx(3,30),wy(0.8,30) to wx(3,30+W),wy(0.8,30+W) to 3,0.8 fc rgb green front
set arrow 1 from 3,0.8 to wx(3,30),wy(0.8,30) lc rgb "black" lw 2 head filled size 0.13,20 front
set object 4 circle at 3,0.8 size 0.06 fc rgb "black" fs solid front
set label 3 "q" at 2.8,0.65 center
set label 4 "Papier: q ist eine Stelle von B" at 2,2.55 center
set label 5 "Falte bei der Kante zwischen A und B" at 2,-0.6 center tc rgb edge
plot NaN

# --- panel 2: the table after the fold, B laid onto A
unset object 2; unset object 3; unset object 4; unset arrow 1
unset label 2; unset label 3; unset label 5
set object 1 polygon from 0,0 to 2,0 to 2,2 to 0,2 to 0,0 fc rgb blue fs solid border lc rgb edge lw 2 behind
set object 2 polygon from 0.12,0.12 to 2,0.12 to 2,2.12 to 0.12,2.12 to 0.12,0.12 fc rgb sand fs transparent solid 0.75 border lc rgb edge lw 2 behind
set label 1 "A" at 0.3,1.7 center
set label 2 "B darauf" at 1.45,1.85 center
set object 3 polygon from 1,0.8 to wx(1,150),wy(0.8,150) to wx(1,150-W),wy(0.8,150-W) to 1,0.8 fc rgb green front
set arrow 1 from 1,0.8 to wx(1,150),wy(0.8,150) lc rgb "black" lw 2 head filled size 0.13,20 front
set object 4 circle at 1,0.8 size 0.06 fc rgb "black" fs solid front
set label 3 "Bild von q" at 1.25,0.5 center
set label 4 "Tisch, gefaltet" at 1,2.55 center
set label 5 "auch A hat diese Stelle:" at 1,-0.6 center tc rgb green
set label 6 "A und B überlappen" at 1,-1.15 center tc rgb green
plot NaN

# --- panel 3: the table without the fold, A and B side by side
unset object 2; unset object 3; unset object 4; unset arrow 1
unset label 2; unset label 3; unset label 5; unset label 6
set object 2 polygon from 2,0 to 4,0 to 4,2 to 2,2 to 2,0 fc rgb sand fs solid border lc rgb edge lw 2 behind
set label 2 "B" at 3.7,1.7 center
set object 3 polygon from 2,0.6 to 2,0.6+L to wx(2,90+W),wy(0.6,90+W) to 2,0.6 fc rgb "#5b7fb5" front
set object 5 polygon from 2,0.6 to 2,0.6+L to wx(2,90-W),wy(0.6,90-W) to 2,0.6 fc rgb "#c9963c" front
set arrow 1 from 2,0.6 to 2,0.6+L lc rgb "black" lw 2 head filled size 0.13,20 front
set object 4 circle at 2,0.6 size 0.06 fc rgb "black" fs solid front
set label 4 "Tisch, ungefaltet" at 2,2.55 center
set label 5 "an der Kante hat jede Fläche ihre Seite:" at 2,-0.6 center tc rgb red
set label 6 "keine gemeinsame Stelle, keine Überlappung" at 2,-1.15 center tc rgb red
plot NaN
unset multiplot

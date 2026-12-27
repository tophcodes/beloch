# "Runs through" and "a flat hinge on the fold", on the folded strip seen from
# above. The ray runs along the image of the fold between X and Y.
set terminal svg size 1100,470 font "Helvetica,15" background rgb "white"
set output "through.svg"
unset key; unset border; unset tics
set style fill solid 1.0 noborder
set multiplot layout 1,2
set size ratio -1
set xrange [-0.5:2.5]; set yrange [-1.25:1.75]
rose = "#ecd0d0"; edge = "#4a5a70"; cb = "#5b7fb5"; cr = "#b56b6b"; cr2 = "#d79a9a"
L = 0.55; W = 22
wx(px,a) = px + L*cos(a*pi/180)
wy(py,a) = py + L*sin(a*pi/180)

# --- panel 1: Z uncut
set object 1 polygon from 0,0 to 2,0 to 2,1 to 0,1 to 0,0 fc rgb rose fs solid border lc rgb edge lw 2 behind
set arrow 9 from 1,0 to 1,1 nohead lc rgb edge lw 2 dt 2 front
set object 3 polygon from 1,0.2 to 1,0.2+L to wx(1,90+W),wy(0.2,90+W) to 1,0.2 fc rgb cb front
set object 5 polygon from 1,0.2 to 1,0.2+L to wx(1,90-W),wy(0.2,90-W) to 1,0.2 fc rgb cr front
set arrow 1 from 1,0.2 to 1,0.2+L lc rgb "black" lw 2 head filled size 0.08,20 front
set object 4 circle at 1,0.2 size 0.035 fc rgb "black" fs solid front
set label 1 "X, Y und Z" at 0.5,0.15 center
set label 2 "nur Z" at 1.5,0.15 center
set label 3 "Tisch von oben, Z ungeschnitten" at 1,1.45 center
set label 4 "X und Y haben die linke Seite," at 1,-0.35 center
set label 5 "Z hat beide: Z läuft durch die Falte" at 1,-0.72 center tc rgb cr
plot NaN

# --- panel 2: Z cut into Z1 and Z2 along the line that lands on the fold
unset arrow 9
set arrow 9 from 1,0 to 1,1 nohead lc rgb edge lw 2 front
set object 5 polygon from 1,0.2 to 1,0.2+L to wx(1,90-W),wy(0.2,90-W) to 1,0.2 fc rgb cr2 front
set label 1 "X, Y und Z1" at 0.5,0.15 center
set label 2 "nur Z2" at 1.5,0.15 center
set label 3 "Z entlang der Falte geschnitten" at 1,1.45 center
set label 4 "Z1 hat die linke Seite, Z2 die rechte:" at 1,-0.35 center
set label 5 "ein flaches Scharnier auf der Falte" at 1,-0.72 center tc rgb cr
plot NaN
unset multiplot

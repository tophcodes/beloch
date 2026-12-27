# A hinge and its two cases: flat and folded. A third panel shows what the
# model has to exclude: the two faces placed without regard to their edge.
set terminal svg size 1400,430 font "Helvetica,15" background rgb "white"
set output "hinge.svg"
unset key; unset border; unset tics
set style fill solid 1.0 noborder
set multiplot layout 1,4
set size ratio -1
set xrange [-0.6:4.6]; set yrange [-1.6:3.0]
blue = "#cfdcee"; sand = "#f1dfbf"; edge = "#4a5a70"; green = "#2e8b57"; red = "#c0392b"
cb = "#5b7fb5"; cs = "#c9963c"
L = 0.9; W = 20
wx(px,a) = px + L*cos(a*pi/180)
wy(py,a) = py + L*sin(a*pi/180)

# --- panel 1: the paper
set object 1 polygon from 0,0 to 2,0 to 2,2 to 0,2 to 0,0 fc rgb blue fs solid border lc rgb edge lw 2 behind
set object 2 polygon from 2,0 to 4,0 to 4,2 to 2,2 to 2,0 fc rgb sand fs solid border lc rgb edge lw 2 behind
set label 1 "A" at 0.3,1.7 center
set label 2 "B" at 3.7,1.7 center
set object 3 polygon from 2,0.6 to 2,0.6+L to wx(2,90+W),wy(0.6,90+W) to 2,0.6 fc rgb cb front
set object 5 polygon from 2,0.6 to 2,0.6+L to wx(2,90-W),wy(0.6,90-W) to 2,0.6 fc rgb cs front
set arrow 1 from 2,0.6 to 2,0.6+L lc rgb "black" lw 2 head filled size 0.13,20 front
set object 4 circle at 2,0.6 size 0.06 fc rgb "black" fs solid front
set label 4 "Papier: ein Scharnier" at 2,2.55 center
set label 5 "A hat die Stelle, B dieselbe" at 2,-0.6 center tc rgb edge
set label 6 "mit der anderen Seite" at 2,-1.15 center tc rgb edge
plot NaN

# --- panel 2: flat
set label 4 "Tisch: flach" at 2,2.55 center
set label 5 "die Bilder sind wieder" at 2,-0.6 center tc rgb green
set label 6 "die zwei Seiten eines Strahls" at 2,-1.15 center tc rgb green
plot NaN

# --- panel 3: folded, B laid onto A
unset object 2; unset object 5
set object 2 polygon from 0.12,0.12 to 2,0.12 to 2,2.12 to 0.12,2.12 to 0.12,0.12 fc rgb sand fs transparent solid 0.75 border lc rgb edge lw 2 behind
set label 2 "B darauf" at 1.3,1.85 center
set object 3 polygon from 2,0.6 to 2,0.6+L to wx(2,90+W),wy(0.6,90+W) to 2,0.6 fc rgb green front
set label 4 "Tisch: gefaltet" at 1,2.55 center
set label 5 "die Bilder sind" at 1,-0.6 center tc rgb green
set label 6 "dieselbe Stelle" at 1,-1.15 center tc rgb green
plot NaN

# --- panel 4: torn, B placed somewhere else
unset object 2; unset object 3
set object 2 polygon from 2.5,0.9 to 4.2,-0.1 to 5.2,1.6 to 3.5,2.6 to 2.5,0.9 fc rgb sand fs solid border lc rgb edge lw 2 behind
set label 2 "B" at 4.4,1.9 center
set object 3 polygon from 2,0.6 to 2,0.6+L to wx(2,90+W),wy(0.6,90+W) to 2,0.6 fc rgb cb front
set object 5 polygon from 2.8,1.42 to wx(2.8,60),wy(1.42,60) to wx(2.8,60-W),wy(1.42,60-W) to 2.8,1.42 fc rgb cs front
set arrow 2 from 2.8,1.42 to wx(2.8,60),wy(1.42,60) lc rgb "black" lw 2 head filled size 0.13,20 front
set object 6 circle at 2.8,1.42 size 0.06 fc rgb "black" fs solid front
set xrange [-0.6:5.6]
set label 4 "Tisch: gerissen" at 2.5,2.55 center
set label 5 "die Bilder haben nichts" at 2.5,-0.6 center tc rgb red
set label 6 "miteinander zu tun" at 2.5,-1.15 center tc rgb red
plot NaN
unset multiplot

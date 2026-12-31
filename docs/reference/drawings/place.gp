# Places of a face: a point, a ray from it and a side of the ray, each drawn as
# a thin sector.
set terminal svg size 620,400 font "Helvetica,14" background rgb "white"
set output "place.svg"
unset key; unset border; unset tics
set size ratio -1
set lmargin 0; set rmargin 0; set tmargin 0; set bmargin 0
set xrange [-0.5:8.0]; set yrange [-1.5:3.9]
set style fill solid 1.0 noborder
A = "#0880d4"; no = "#d0004f"; ink = "#334155"
L = 1.0; W = 20
x(px,a) = px + L*cos(a*pi/180)
y(py,a) = py + L*sin(a*pi/180)
set object 1 polygon from 0,0 to 4,0 to 4,3 to 0,3 to 0,0 fc rgb "#dbe3ee" fs solid border lc rgb ink lw 2 behind
set label "A" at 0.35,2.65 center font ",16" tc rgb ink
# 1: inside the face
set object 11 polygon from 1.0,1.5 to x(1.0,30),y(1.5,30) to x(1.0,30+W),y(1.5,30+W) to 1.0,1.5 fc rgb A
set arrow 11 from 1.0,1.5 to x(1.0,30),y(1.5,30) lw 2 head filled size 0.13,20
set object 12 circle at 1.0,1.5 size 0.06 fc rgb "black" front
set label "1" at 0.75,1.4 center
# 2 and 3: one ray along the edge, its two sides
set object 21 polygon from 1.6,0 to x(1.6,0),0 to x(1.6,W),y(0,W) to 1.6,0 fc rgb A
set object 31 polygon from 1.6,0 to x(1.6,0),0 to x(1.6,-W),y(0,-W) to 1.6,0 fc rgb no
set arrow 21 from 1.6,0 to 2.6,0 lw 2 head filled size 0.13,20 front
set object 22 circle at 1.6,0 size 0.06 fc rgb "black" front
set label "2" at 2.85,0.28 center
set label "3" at 2.85,-0.32 center
# 4: a ray that leaves the face
set object 41 polygon from 4,2 to x(4,0),2 to x(4,W),y(2,W) to 4,2 fc rgb no
set arrow 41 from 4,2 to 5,2 lw 2 head filled size 0.13,20 front
set object 42 circle at 4,2 size 0.06 fc rgb "black" front
set label "4" at 5.2,2.35 center
set label "A has places 1 and 2" at 5.6,0.9 left tc rgb A
set label "A does not have 3 and 4" at 5.6,0.4 left tc rgb no
set xrange [-0.5:9.3]
plot NaN

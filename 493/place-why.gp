# Why a place is a point with a ray and a side: three candidates for
# "the smallest piece of paper that belongs to exactly one face".
set terminal svg size 1080,430 font "Helvetica,15" background rgb "white"
set output "place-why.svg"
unset key; unset border; unset tics
set style fill solid 1.0 noborder
set multiplot layout 1,3
set size ratio -1
set xrange [-0.3:4.3]; set yrange [-1.5:3.6]
blue = "#dfe8f3"; sand = "#f3ead9"; edge = "#4a5a70"; green = "#2e8b57"; red = "#c0392b"

# --- panel 1: a point on the shared edge
set object 1 polygon from 0,0 to 2,0 to 2,3 to 0,3 to 0,0 fc rgb blue fs solid border lc rgb edge lw 2 behind
set object 2 polygon from 2,0 to 4,0 to 4,3 to 2,3 to 2,0 fc rgb sand fs solid border lc rgb edge lw 2 behind
set label 1 "A" at 1,2.6 center
set label 2 "B" at 3,2.6 center
set object 3 circle at 2,1.5 size 0.09 fc rgb red fs solid front
set label 3 "Punkt" at 2,3.35 center
set label 4 "liegt in A und in B" at 2,-0.6 center tc rgb red
set label 5 "zu wenig" at 2,-1.15 center tc rgb red
plot NaN

# --- panel 2: a half-disc, cut by a second line
unset object 3
unset label 3; unset label 4; unset label 5
set object 4 polygon from 2,1.5 to 2,0.8 to 1.65,0.9 to 1.4,1.15 to 1.3,1.5 to 1.4,1.85 to 1.65,2.1 to 2,2.2 to 2,1.5 fc rgb "#e8a59d" front
set arrow 1 from 0,1.5 to 2,1.5 nohead lc rgb edge lw 2 dt 2 front
set object 5 circle at 2,1.5 size 0.07 fc rgb "black" fs solid front
set label 3 "Punkt + Seite einer Geraden" at 2,3.35 center
set label 6 "A1" at 0.6,2.2 center
set label 7 "A2" at 0.6,0.8 center
unset label 1
set label 4 "ein Schnitt durch A teilt sie:" at 2,-0.6 center tc rgb red
set label 5 "weder A1 noch A2 hat sie" at 2,-1.15 center tc rgb red
plot NaN

# --- panel 3: a thin sector
unset object 4
set object 6 polygon from 2,1.5 to 2,2.45 to 1.68,2.39 to 2,1.5 fc rgb green front
set arrow 2 from 2,1.5 to 2,2.45 lc rgb "black" lw 2 head filled size 0.14,20 front
set label 3 "Punkt + Strahl + Seite" at 2,3.35 center
set label 4 "schmal genug liegt sie immer" at 2,-0.6 center tc rgb green
set label 5 "auf einer Seite jedes Schnitts: in A1" at 2,-1.15 center tc rgb green
plot NaN
unset multiplot

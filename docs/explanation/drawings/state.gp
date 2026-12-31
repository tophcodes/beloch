# The three parts of a folded state, on a square folded in half: the faces on
# the paper, where the folding map puts them on the table, and the layer order.
# Render: cd docs/explanation/drawings && gnuplot state.gp
set terminal svg size 900,250 font "Helvetica,15" background rgb "white"
set output "state.svg"
unset key; unset border; unset tics
set size ratio -1
set style circle nowedge
set lmargin 0; set rmargin 0; set tmargin 0; set bmargin 0
set xrange [-0.3:11.7]; set yrange [-0.9:2.4]
A = "#0880d4"; B = "#ce6400"; ink = "#334155"
fa = "#cfe4f5"; fb = "#f5dfc8"
# paper
set object 1 rect from 0,0 to 1,2 fc rgb fa fs solid border lc rgb ink lw 1
set object 2 rect from 1,0 to 2,2 fc rgb fb fs solid border lc rgb ink lw 1
set arrow 1 from 1,0 to 1,2 nohead lw 2 dt 2 lc rgb ink front
set label "A" at 0.5,1 center font ",20" tc rgb A front
set label "B" at 1.5,1 center font ",20" tc rgb B front
set label "the faces on the paper" at 1,-0.45 center tc rgb ink
# table
set object 31 rect from 5,0 to 5.5,2 fc rgb fa fs solid noborder
set object 32 rect from 5.5,0 to 6,2 fc rgb fb fs solid noborder
set object 3 rect from 5,0 to 6,2 fs empty border lc rgb ink lw 1
set label "A and B" at 5.5,1 center font ",17" tc rgb ink front
set label "where they lie on the table" at 5.5,-0.45 center tc rgb ink
set arrow 2 from 2.5,1 to 4.5,1 head filled size 0.18,20 lw 2 lc rgb ink
set label "folding map" at 3.5,1.3 center tc rgb ink
# section
set arrow 3 from 8.9,1.35 to 10.3,1.35 nohead lw 6 lc rgb B
set arrow 4 from 8.9,0.65 to 10.3,0.65 nohead lw 6 lc rgb A
$fold << EOD
10.3 1.0 0.35 270 450
EOD
set label "B" at 8.6,1.35 center font ",18" tc rgb B
set label "A" at 8.6,0.65 center font ",18" tc rgb A
set label "which one lies above" at 9.7,-0.45 center tc rgb ink
plot $fold using 1:2:3:4:5 with circles fs empty border lc rgb ink lw 2

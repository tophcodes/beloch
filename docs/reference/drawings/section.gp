# What the drawings of sections share. A section shows layers of paper from the
# side: a layer is a horizontal bar, a fold a half circle that joins two bars.
# Each drawing defines its data blocks and loads draw.gp.
#
#   $layers  x0 y x1 color      a bar at height y
#   $folds   x y r from to      a fold at (x, y) of radius r, open from-to degrees
#   $seams   x y                a flat hinge, a tick across a bar
#   $marks   x y                a place where the paper would cross itself
#   $names   x y color "text"   a name beside a bar
#   $words   x y "text"         a caption
#
# Render: cd docs/reference/drawings && gnuplot <name>.gp
unset key; unset border; unset tics
set size ratio -1
set style circle nowedge
set lmargin 0; set rmargin 0; set tmargin 0; set bmargin 0
A = 0x0880d4; B = 0x5aa9e0; C = 0xce6400; D = 0xe0a060; E = 0x009681; G = 0x94a3b8
ink = "#334155"; bad = "#d0004f"

# Why the moving set is closed outward: the lower of two layers folded to the
# top, alone and with the layer above it.
load "section.gp"
set terminal svg size 1000,300 font "Helvetica,14" background rgb "white"
set output "outward-closure.svg"
set xrange [-2.4:14.4]; set yrange [-1.4:3.2]
$axis << EOD
0 -0.4 2.4
6 -0.4 2.4
12 -0.4 2.4
EOD
$layers << EOD
-1.8 0.7 1.8 C
-1.8 0.0 1.8 A
4.2 0.7 7.8 C
4.2 0.0 6 A
4.2 1.4 6 A
10.2 0.7 12 C
10.2 0.0 12 A
10.2 1.4 12 C
10.2 2.1 12 A
EOD
$folds << EOD
6 0.7 0.7 270 450
12 1.05 0.35 270 450
12 1.05 1.05 270 450
EOD
$seams << EOD
99 99
EOD
$marks << EOD
6.7 0.7
EOD
$names << EOD
1.4 1.0 C "upper"
1.4 0.3 A "lower"
EOD
$words << EOD
0 2.8 "before"
6 2.8 "the lower layer alone"
12 2.8 "with the layer above it"
0 -0.9 "the right side folds to the top"
6 -0.9 "the crease wraps the upper layer"
12 -0.9 "the creases nest"
EOD
load "draw.gp"

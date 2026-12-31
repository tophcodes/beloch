# The strip of ex-strip-through-fold before and after its long face is cut at
# the line that lands on the fold.
load "section.gp"
set terminal svg size 900,300 font "Helvetica,14" background rgb "white"
set output "strip-through-fold.svg"
set xrange [-1.3:11.3]; set yrange [-1.7:2.6]
$axis << EOD
2 -0.5 2.0
8 -0.5 2.0
EOD
$layers << EOD
0 1.4 2 A
0 0.7 4 C
0 0.0 2 B
6 1.4 8 A
6 0.7 8 C
8 0.7 10 D
6 0.0 8 B
EOD
$folds << EOD
2 0.7 0.7 270 450
0 0.35 0.35 90 270
8 0.7 0.7 270 450
6 0.35 0.35 90 270
EOD
$seams << EOD
8 0.7
EOD
$marks << EOD
2.7 0.7
8.7 0.7
EOD
$names << EOD
1 1.7 A "X"
3.6 1.0 C "Z"
1 0.3 B "Y"
7 1.7 A "X"
7 1.0 C "Z₁"
9.6 1.0 D "Z₂"
7 0.3 B "Y"
EOD
$words << EOD
2 2.3 "Z is one face"
8 2.3 "Z is cut on the fold"
2 -0.95 "a face runs across the fold:"
2 -1.4 "clause 1 rejects the state"
8 -0.95 "a flat hinge lies on the fold:"
8 -1.4 "clause 2 rejects the state"
EOD
load "draw.gp"

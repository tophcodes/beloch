# Three folds under a flap T that meet every requirement of def-fold and give
# no state: Strip.wrap_crosses, Strip.closed_pocket, LongStrip.hung_layer_blocks.
load "section.gp"
set terminal svg size 1000,560 font "Helvetica,14" background rgb "white"
set output "tuck-fails.svg"
set xrange [-2.6:14.2]; set yrange [-2.0:7.6]
$axis << EOD
0 3.6 6.4
6 3.6 6.4
12 3.6 6.4
0 -0.4 2.6
6 -0.4 2.6
12 -0.4 2.6
EOD
$layers << EOD
-1.8 4.7 0 A
0 4.7 1.4 B
-1.8 4.0 1.4 C
4.2 4.0 6 A
6 4.0 7.4 B
6 4.7 7.4 B
6 5.4 7.4 C
10.2 4.0 12 A
12 4.0 13.4 B
10.2 4.7 13.4 E
10.2 5.4 13.4 C
-1.8 0.7 1.4 C
0 1.4 1.4 B
0 0.0 1.4 A
6 0.0 7.4 B
6 0.7 7.4 B
6 1.4 7.4 A
6 2.1 7.4 C
12 0.0 13.4 B
10.2 0.7 13.4 E
12 1.4 13.4 A
10.2 2.1 13.4 C
EOD
$folds << EOD
1.4 4.35 0.35 270 450
6 5.05 0.35 90 270
7.4 4.35 0.35 270 450
13.4 4.35 0.35 270 450
10.2 5.05 0.35 90 270
0 0.7 0.7 90 270
1.4 1.05 0.35 270 450
6 1.4 0.7 90 270
6 0.7 0.7 90 270
7.4 0.35 0.35 270 450
12 0.7 0.7 90 270
13.4 0.35 0.35 270 450
10.2 1.4 0.7 90 270
EOD
$seams << EOD
0 4.7
6 4.0
12 4.0
EOD
$marks << EOD
-0.7 0.7
5.39 1.05
11.3 0.7
EOD
$names << EOD
-2.1 4.7 A "M"
1.98 4.0 C "T"
3.9 4.0 A "M"
7.8 5.4 C "T"
9.9 4.0 A "M"
13.8 5.4 C "T"
1.75 0.0 A "M"
-2.1 0.7 C "T"
7.75 1.4 A "M"
7.8 2.1 C "T"
13.75 1.4 A "M"
13.8 2.1 C "T"
EOD
$words << EOD
0 7.0 "a layer runs through"
6 7.0 "the pocket is closed"
12 7.0 "a layer hangs on T"
-2.2 6.0 "before"
-2.2 2.6 "after"
0 -1.0 "the new crease wraps T"
6 -1.0 "the new crease cuts the"
6 -1.45 "fold that closes the pocket"
12 -1.0 "the new crease wraps the"
12 -1.45 "layer that hangs on T"
EOD
load "draw.gp"

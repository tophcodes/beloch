# The three conditions at a hinge, each with an order the paper allows and one
# it does not.
load "section.gp"
set terminal svg size 1100,470 font "Helvetica,14" background rgb "white"
set output "non-crossing.svg"
set xrange [-1.75:14.0]; set yrange [-1.35:5.35]
# columns stand 3.6 apart; the hinge image is the dotted line of each column
$axis << EOD
0 -0.5 4.4
3.6 -0.5 4.4
7.2 -0.5 4.4
11.4 -0.5 4.4
EOD
$layers << EOD
-1.1 2.9 0 A
0 2.9 1.1 B
-1.1 3.5 0 C
0 3.5 1.1 D
-0.45 0.6 -1.1 C
1.1 0.0 0.45 D
-1.1 0.0 -0.45 A
0.45 0.6 1.1 B
2.5 3.5 3.6 A
2.5 2.9 3.6 B
2.5 4.1 4.9 C
2.5 1.2 3.6 A
2.5 0.0 3.6 B
2.5 0.6 4.9 C
6.1 3.5 7.2 A
6.1 2.9 7.2 B
6.1 4.1 7.2 C
7.2 4.1 8.5 D
6.1 1.2 7.2 A
6.1 0.0 7.2 B
6.1 0.6 7.2 C
7.2 0.6 8.5 D
10.0 4.4 11.4 A
10.0 2.6 11.4 B
10.0 3.8 11.4 C
10.0 3.2 11.4 D
10.0 1.5 11.4 A
10.0 0.3 11.4 B
10.0 0.9 11.4 C
10.0 -0.3 11.4 D
EOD
$folds << EOD
3.6 3.2 0.3 270 450
3.6 0.6 0.6 270 450
7.2 3.2 0.3 270 450
7.2 0.6 0.6 270 450
11.4 3.5 0.9 270 450
11.4 3.5 0.3 270 450
11.4 0.9 0.6 270 450
11.4 0.3 0.6 270 450
EOD
$seams << EOD
0 2.9
0 3.5
7.2 4.1
7.2 0.6
EOD
$marks << EOD
0 0.3
4.2 0.6
7.8 0.6
11.92 0.6
EOD
$names << EOD
-1.4 2.9 A "A"
1.4 2.9 B "B"
-1.4 3.5 C "C"
1.4 3.5 D "D"
-1.4 0.0 A "A"
1.4 0.6 B "B"
-1.4 0.6 C "C"
1.4 0.0 D "D"
2.2 3.5 A "A"
2.2 2.9 B "B"
2.2 4.1 C "C"
2.2 1.2 A "A"
2.2 0.0 B "B"
2.2 0.6 C "C"
5.8 3.5 A "A"
5.8 2.9 B "B"
5.8 4.1 C "C"
8.8 4.1 D "D"
5.8 1.2 A "A"
5.8 0.0 B "B"
5.8 0.6 C "C"
8.8 0.6 D "D"
9.7 4.4 A "A"
9.7 2.6 B "B"
9.7 3.8 C "C"
9.7 3.2 D "D"
9.7 1.5 A "A"
9.7 0.3 B "B"
9.7 0.9 C "C"
9.7 -0.3 D "D"
EOD
$words << EOD
0 5.0 "tortilla-tortilla"
3.6 5.0 "taco-tortilla, clause 1"
7.2 5.0 "taco-tortilla, clause 2"
11.4 5.0 "taco-taco"
13.3 3.5 "allowed"
13.3 0.6 "forbidden"
EOD
# the two sheets of the first column change places at the hinge
set arrow 1 from -0.45,0.6 to 0.45,0.0 nohead lw 6 lc rgb C front
set arrow 2 from -0.45,0.0 to 0.45,0.6 nohead lw 6 lc rgb A front
load "draw.gp"

# The three conditions at a hinge, each with an order the paper allows and one
# it does not. The first two are drawn for a sheet in one face and for one that is
# cut at the hinge.
load "section.gp"
set terminal svg size 730,680 font "Helvetica,14" background rgb "white"
set output "non-crossing.svg"
set xrange [-3.6:10.4]; set yrange [-0.7:12.4]
# columns stand 4.2 apart; the hinge image is the dotted line of each cell
$axis << EOD
0 6.5 11.4
4.2 6.5 11.4
0 -0.5 4.4
4.2 -0.5 4.4
8.4 -0.5 4.4
EOD
$layers << EOD
-1.1 9.9 0 A
0 9.9 1.1 B
-1.1 10.5 1.1 C
-1.1 7 -0.45 A
0.45 7.6 1.1 B
-1.1 7.6 -0.45 C
0.45 7 1.1 C
3.1 9.9 4.2 A
4.2 9.9 5.3 B
3.1 10.5 4.2 C
4.2 10.5 5.3 D
3.1 7 3.75 A
4.65 7.6 5.3 B
3.1 7.6 3.75 C
4.65 7 5.3 D
-1.1 3.5 0 A
-1.1 2.9 0 B
-1.1 1.2 0 A
-1.1 0 0 B
-1.1 4.1 1.1 C
-1.1 0.6 1.1 C
3.1 3.5 4.2 A
3.1 2.9 4.2 B
3.1 1.2 4.2 A
3.1 0 4.2 B
3.1 4.1 4.2 C
4.2 4.1 5.3 D
3.1 0.6 4.2 C
4.2 0.6 5.3 D
7.3 4.4 8.4 A
7.3 2.6 8.4 B
7.3 3.8 8.4 C
7.3 3.2 8.4 D
7.3 1.5 8.4 A
7.3 0.3 8.4 B
7.3 0.9 8.4 C
7.3 -0.3 8.4 D
EOD
$folds << EOD
0 3.2 0.3 270 450
0 0.6 0.6 270 450
4.2 3.2 0.3 270 450
4.2 0.6 0.6 270 450
8.4 3.5 0.9 270 450
8.4 3.5 0.3 270 450
8.4 0.9 0.6 270 450
8.4 0.3 0.6 270 450
EOD
$seams << EOD
0 9.9
4.2 9.9
4.2 10.5
4.2 4.1
4.2 0.6
EOD
$marks << EOD
0 7.3
4.2 7.3
0.6 0.6
4.8 0.6
8.92 0.6
EOD
$names << EOD
-1.4 9.9 A "A"
1.4 9.9 B "B"
-1.4 10.5 C "C"
-1.4 7 A "A"
1.4 7.6 B "B"
-1.4 7.6 C "C"
2.8 9.9 A "A"
5.6 9.9 B "B"
2.8 10.5 C "C"
5.6 10.5 D "D"
2.8 7 A "A"
5.6 7.6 B "B"
2.8 7.6 C "C"
5.6 7 D "D"
-1.4 3.5 A "A"
-1.4 2.9 B "B"
-1.4 4.1 C "C"
-1.4 1.2 A "A"
-1.4 0 B "B"
-1.4 0.6 C "C"
2.8 3.5 A "A"
2.8 2.9 B "B"
2.8 4.1 C "C"
2.8 1.2 A "A"
2.8 0 B "B"
2.8 0.6 C "C"
5.6 4.1 D "D"
5.6 0.6 D "D"
7 4.4 A "A"
7 2.6 B "B"
7 3.8 C "C"
7 3.2 D "D"
7 1.5 A "A"
7 0.3 B "B"
7 0.9 C "C"
7 -0.3 D "D"
EOD
$words << EOD
0 12 "tortilla-tortilla, uncut"
4.2 12 "tortilla-tortilla, cut"
0 5 "taco-tortilla, uncut"
4.2 5 "taco-tortilla, cut"
8.4 5 "taco-taco"
-2.7 10.5 "allowed"
-2.7 7.6 "forbidden"
-2.7 3.5 "allowed"
-2.7 0.6 "forbidden"
EOD
# the two sheets of tortilla-tortilla change places at the hinge
set arrow 1 from -0.45,7.6 to 0.45,7 nohead lw 6 lc rgb C front
set arrow 2 from -0.45,7 to 0.45,7.6 nohead lw 6 lc rgb A front
set arrow 3 from 3.75,7.6 to 4.65,7 nohead lw 6 lc rgb C front
set arrow 4 from 3.75,7 to 4.65,7.6 nohead lw 6 lc rgb A front
load "draw.gp"

set terminal pngcairo size 1500,330 font "Sans,13"
set output "tube.png"
unset border; unset tics; unset key
set size ratio -1
set xrange [-2.4:4.4]; set yrange [-0.6:1.4]
set multiplot layout 1,3
set style line 1 lw 4 lc rgb "#444444"
set style line 2 lw 4 lc rgb "#c0392b"
set style line 3 lw 4 lc rgb "#2471a3"
set title "1. fold directly at a"
$b << D
0 0
3 0
D
$d << D
3 0
3 0.12
-2 0.12
D
set label 1 "a" at 3.1,-0.25
plot $b w l ls 1, $d w l ls 2
set title "2. four hinges of 1/2, 1/2, 1/2, -1/2: a tube"
$t << D
3 0
3 1
2 1
2 0.12
0 0.12
D
plot $b w l ls 1, $t w l ls 2
set title "3. a flat fold at x = 1 takes both layers along"
$b3 << D
1 0
3 0
D
$t3 << D
3 0
3 1
2 1
2 0.12
1 0.12
D
$m1 << D
1 0.12
1 0.24
1.9 0.24
D
$m2 << D
1 0
0.88 0
0.88 0.36
1.9 0.36
D
plot $b3 w l ls 1, $t3 w l ls 2, $m1 w l ls 2, $m2 w l ls 3
unset multiplot

set terminal pngcairo size 1500,420 font "Sans,13"
set output "landing.png"
unset border; unset tics; unset key
set size ratio -1
set multiplot layout 1,3 margins 0.01,0.99,0.03,0.86 spacing 0.03
set style line 1 lw 4 lc rgb "#444444"
set style line 2 lw 4 lc rgb "#c0392b"
set style line 3 lw 3 dt 2 lc rgb "#d98880"
set style line 4 lw 1.5 dt 3 lc rgb "#888888"
set parametric
set trange [0:1]
# 1: point on point, strip 5 + 4 + 3
set xrange [-5.6:5.2]; set yrange [-1:5.6]
set title "1. until .a lies on .b"
set label 1 ".a" at -5.5,0.45; set label 2 ".b" at 4.15,3.35; set label 3 "5" at 1.6,2.0; set label 4 "4" at 1.9,-0.5; set label 5 "3" at 4.2,1.5
plot -5*t,0 w l ls 3, 5*cos(pi-t*(pi-atan2(3,4))),5*sin(pi-t*(pi-atan2(3,4))) w l ls 4, 4*t,0 w l ls 1, 4,3*t w l ls 1, 4*t,3*t w l ls 2
unset label
# 2: point on a wall
set xrange [-4.2:4.2]; set yrange [-1:4.13]
phi=acos(3/3.5)
set title "2. until .a lies on the wall"
set label 1 ".a" at -4.0,0.4; set label 2 ".a" at 3.15,1.85
plot -3.5*t,0 w l ls 3, 3.5*cos(pi-t*(pi-phi)),3.5*sin(pi-t*(pi-phi)) w l ls 4, 3*t,0 w l ls 1, 3,2.6*t w l ls 1, 3*t,3.5*sin(phi)*t w l ls 2
unset label
# 3: two landings under a ceiling
set xrange [-2.6:3.6]; set yrange [-0.7:3.09]
s=asin(1/1.5)
set title "3. two places on the ceiling"
set label 1 ".a" at -1.75,0.25; set label 2 "first" at -1.5,1.25; set label 3 "second" at 0.75,1.25
plot -1.5*t,0 w l ls 3, 1.5*cos(pi-t*(pi-s)),1.5*sin(pi-t*(pi-s)) w l ls 4, 3*t,0 w l ls 1, 3,t w l ls 1, 3-5*t,1 w l ls 1, -1.5*cos(s)*t,t w l ls 2, 1.5*cos(s)*t,t w l ls 3
unset multiplot

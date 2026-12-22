set terminal pngcairo size 1500,780 font "DejaVu Sans,17" background "white"
set output "reversible-creases.png"
unset border; unset tics; set size ratio -1; set key off
set multiplot layout 1,2
set xrange [-0.04:1.04]; set yrange [-0.10:1.08]
r="lc rgb '#d9480f' lw 7"; g="lc rgb '#868e96' lw 2"; b="lc rgb '#1c7ed6' lw 4"
set style line 1 lc rgb '#d9480f' lw 7
set style line 2 lc rgb '#868e96' lw 2
set style line 3 lc rgb '#1c7ed6' lw 4
set style line 4 lc rgb '#212529' lw 3
do for [k=0:1] {
unset arrow; unset object; unset label
set object 1 rect from 0,0 to 1,1 fs empty border rgb '#212529' lw 3
if (k==0) {
set title "The ring of a sink"
q=0.28; h=0.14
set object 2 polygon from .5,.5-q to .5+q,.5 to .5,.5+q to .5-q,.5 to .5,.5-q behind fc rgb '#fff3bf' fs solid noborder
set arrow from 0,.5 to .5-q,.5 nohead ls 2; set arrow from .5+q,.5 to 1,.5 nohead ls 2
set arrow from .5,0 to .5,.5-q nohead ls 2; set arrow from .5,.5+q to .5,1 nohead ls 2
set arrow from 0,1 to .5-h,.5+h nohead ls 2; set arrow from .5+h,.5-h to 1,0 nohead ls 2
set arrow from .5-q,.5 to .5+q,.5 nohead ls 1; set arrow from .5,.5-q to .5,.5+q nohead ls 1
set arrow from .5-h,.5+h to .5+h,.5-h nohead ls 1
set arrow from .5,.5-q to .5+q,.5 nohead ls 3; set arrow from .5+q,.5 to .5,.5+q nohead ls 3
set arrow from .5,.5+q to .5-q,.5 nohead ls 3; set arrow from .5-q,.5 to .5,.5-q nohead ls 3
set object 11 circle at .5+q,.5 size .015 front fc rgb '#212529' fs solid
set object 12 circle at .5-q,.5 size .015 front fc rgb '#212529' fs solid
set object 13 circle at .5,.5+q size .015 front fc rgb '#212529' fs solid
set object 14 circle at .5,.5-q size .015 front fc rgb '#212529' fs solid
set object 15 circle at .5+h,.5-h size .015 front fc rgb '#212529' fs solid
set object 16 circle at .5-h,.5+h size .015 front fc rgb '#212529' fs solid
set label 1 "orange: reversible creases, each ends at a vertex (dot)" at .5,-.06 center
} else {
set title "A corner folded in earlier"
set object 2 polygon from 0,0 to .5,0 to .5,.5 to 0,.5 to 0,0 behind fc rgb '#fff3bf' fs solid noborder
set arrow from 0,.5 to 1,.5 nohead ls 3; set arrow from .5,0 to .5,1 nohead ls 3
set arrow from 0,1 to 1,0 nohead ls 3
set arrow from .125,0 to 0,.125 nohead lc rgb '#868e96' lw 7
set object 11 circle at .5,.5 size .015 front fc rgb '#212529' fs solid
set label 1 "gray: not reversible, both ends lie on the edge" at .5,-.06 center
}
plot 2
}
unset multiplot

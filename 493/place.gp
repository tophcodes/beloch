# Places of a polygon: a point, a ray from it and a side of the ray.
# Each place is drawn as a thin sector between its ray and its side.
set terminal svg size 760,560 font "Helvetica,15" background rgb "white"
set output "place.svg"
unset key; unset border; unset tics
set size ratio -1
set xrange [-1.3:5.3]; set yrange [-1.2:3.9]
set style fill solid 1.0 noborder

# the face: [0,4] x [0,3]
set object 1 polygon from 0,0 to 4,0 to 4,3 to 0,3 to 0,0 fc rgb "#e9eef5" fs solid 1.0 border lc rgb "#4a5a70" lw 2 behind
set label "Fläche A" at 2,2.75 center tc rgb "#4a5a70"

# sector: point (px,py), ray direction angle a (deg), side s (+1 ccw, -1 cw)
L = 0.95; W = 20
sx(px,a) = px + L*cos(a*pi/180)
sy(py,a) = py + L*sin(a*pi/180)
green = "#2e8b57"; red = "#c0392b"

# 1: inside, any ray
set object 11 polygon from 1.2,1.6 to sx(1.2,30),sy(1.6,30) to sx(1.2,30+W),sy(1.6,30+W) to 1.2,1.6 fc rgb green
set arrow 11 from 1.2,1.6 to sx(1.2,30),sy(1.6,30) lc rgb "black" lw 2 head filled size 0.12,20
set object 12 circle at 1.2,1.6 size 0.05 fc rgb "black" fs solid front
set label "1" at 0.95,1.45 center

# 2: on the lower edge, ray along the edge, side into the face
set object 21 polygon from 1.5,0 to sx(1.5,0),sy(0,0) to sx(1.5,W),sy(0,W) to 1.5,0 fc rgb green
set arrow 21 from 1.5,0 to sx(1.5,0),sy(0,0) lc rgb "black" lw 2 head filled size 0.12,20 front
set object 22 circle at 1.5,0 size 0.05 fc rgb "black" fs solid front
set label "2" at 1.95,0.42 center

# 3: same point and ray, other side
set object 31 polygon from 1.5,0 to sx(1.5,0),sy(0,0) to sx(1.5,-W),sy(0,-W) to 1.5,0 fc rgb red
set label "3" at 1.95,-0.45 center

# 4: at the corner (4,3), ray along the upper edge, side into the face
set object 41 polygon from 4,3 to sx(4,180),sy(3,180) to sx(4,180+W),sy(3,180+W) to 4,3 fc rgb green
set arrow 41 from 4,3 to sx(4,180),sy(3,180) lc rgb "black" lw 2 head filled size 0.12,20 front
set object 42 circle at 4,3 size 0.05 fc rgb "black" fs solid front
set label "4" at 3.5,2.55 center

# 5 and 6: on the right edge, ray into the face, both sides
set object 51 polygon from 4,1.2 to sx(4,180),sy(1.2,180) to sx(4,180-W),sy(1.2,180-W) to 4,1.2 fc rgb green
set object 61 polygon from 4,1.2 to sx(4,180),sy(1.2,180) to sx(4,180+W),sy(1.2,180+W) to 4,1.2 fc rgb green
set arrow 51 from 4,1.2 to sx(4,180),sy(1.2,180) lc rgb "black" lw 2 head filled size 0.12,20 front
set object 52 circle at 4,1.2 size 0.05 fc rgb "black" fs solid front
set label "5" at 3.3,1.58 center
set label "6" at 3.3,0.82 center

# 7: on the right edge, ray out of the face
set object 71 polygon from 4,2.1 to sx(4,0),sy(2.1,0) to sx(4,W),sy(2.1,W) to 4,2.1 fc rgb red
set arrow 71 from 4,2.1 to sx(4,0),sy(2.1,0) lc rgb "black" lw 2 head filled size 0.12,20 front
set object 72 circle at 4,2.1 size 0.05 fc rgb "black" fs solid front
set label "7" at 4.75,2.5 center

set label "grün: A hat die Stelle      rot: A hat sie nicht" at 2,-0.9 center
plot NaN

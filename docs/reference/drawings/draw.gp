plot $axis using 1:2:(0):($3-$2) with vectors nohead dt 3 lw 1 lc rgb "#94a3b8", \
  $folds using 1:2:3:4:5 with circles fs empty border lc rgb ink lw 2, \
  $layers using 1:2:($3-$1):(0):(value(strcol(4))) with vectors nohead lw 6 lc rgb variable, \
  $seams using 1:($2-0.16):(0):(0.32) with vectors nohead lw 2 lc rgb ink, \
  $marks using 1:2:(0.24) with circles fs empty border lc rgb bad lw 2.5, \
  $names using 1:2:4:(value(strcol(3))) with labels font ",15" tc rgb variable, \
  $words using 1:2:3 with labels font ",14" tc rgb ink

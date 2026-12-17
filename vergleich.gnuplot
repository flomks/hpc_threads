set title "Vector Addition - Sequential vs. Parallel"

set xlabel "Vector Size N"
set ylabel "MFLOPS"

set logscale x 10
set logscale y 10

set format x "10^{%L}"
set format y "10^{%L}"

set grid
set key top left

set xrange [1:1000000000]

plot "results/default.txt" using 1:2 with linespoints lw 2 pt 7 title "Sequential", \
     "results/threads.txt" using 1:2 with linespoints lw 2 pt 7 title "2 Threads", \
     "results/threads_4.txt" using 1:2 with linespoints lw 2 pt 7 title "4 Threads"
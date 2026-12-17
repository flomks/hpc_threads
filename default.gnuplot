# Im Projektordner mit gnuplot -persist default_formatiert.gnuplot starten.
# Das Skript liest results/default.txt und schreibt results/default.png.
# Die Variablen eingabe und ausgabe koennen beim Aufruf mit -e gesetzt werden.
if (!exists("eingabe")) eingabe = "results/default.txt"
if (!exists("ausgabe")) ausgabe = "results/default.png"

# Spalte 1 = Index, Spalte 2 = Wert. Eine optionale Thread-ID bleibt in Spalte 3.
set datafile separator whitespace
set title 'Ergebnisvektor c'
set xlabel 'Index i'
set ylabel 'Wert c[i]'
set grid ytics lc rgb '#D1DCE5'
set border 3 lc rgb '#38495B'
set tics nomirror out
set format x '%.0f'
set offsets graph 0.045, graph 0.045, graph 0.09, graph 0.09
unset key

# Bei kleinen Vektoren jeden ganzzahligen Index beschriften.
stats eingabe using 1:2 nooutput
if (exists("STATS_records") && STATS_records > 0) {
    if (STATS_max_x - STATS_min_x <= 20) {
        set xtics 1
    }
} else {
    print 'Erwarte zwei Zahlenspalten, zum Beispiel 0 3.0. Eingabe: ', eingabe
    exit error 'Keine gueltigen Datenpunkte.'
}

set terminal push
set terminal pngcairo size 1200,700 font 'Arial,14'
set output ausgabe
plot eingabe using 1:2 with linespoints lw 2.5 pt 7 ps 1.3 lc rgb '#007C83'
unset output
set terminal pop
replot

## c_i=2i+3

## main parallele Berechnung

```powershell
gcc -std=c17 -O0 -pthread src/main.c -o out/main
```

### Results 
```powershell
./out/main > results/threads.txt
```

### Diagramm
```powershell
gnuplot -persist -e "set grid; set xlabel 'Threads'; set ylabel 'MFLOPS'; plot 'results/threads.txt' using 1:2 with linespoints title 'Threads'"
```

-----
## default sequenzielle Berechnung
```powershell
gcc -std=c17 -O0 -pthread src/default.c -o out/default
```

### Results
```powershell
./out/default > results/default.txt
```

### Diagramm
```powershell
gnuplot -persist default.gnuplot
```


## Skript
```powershell
.\txt_formatieren.ps1
```
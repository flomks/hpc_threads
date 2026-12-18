# Benchmarking of Vector Addition 

## Kompilieren 

Sequenziell: `gcc -std=c17 -O0 -pthread src/default.c -o out/default`

Threads: `gcc -std=c17 -O0 -pthread src/threads.c -o out/threads`

All cmds:
```
gcc -std=c17 -O0 -pthread src/default.c -o out/default
gcc -std=c17 -O0 -pthread src/threads.c -o out/threads
```

### Run & Results 
```
./out/default > results/default.txt
./out/threads > results/threads.txt
```

### Gnuplot
Codierung fixen:
```
(Get-Content results/default.txt) | Set-Content -Encoding ascii results/default.txt
(Get-Content results/threads.txt) | Set-Content -Encoding ascii results/threads.txt
```


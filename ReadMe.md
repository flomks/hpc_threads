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
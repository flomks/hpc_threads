#include <stdio.h>
#include <stdlib.h>

#define N 5

double a[N], b[N], c[N];

int main(int argc, char *argv[]) {

    int i;

    // init
    for (i = 0; i < N; i++) {
        a[i] = i + 1.0;
        b[i] = i + 2.0;
    }

    // addition (seq)
    for (i = 0; i < N; i++) {
        c[i] = a[i] + b[i];
    }


    for (i = 0; i < N; i++) {
        printf("c[%d] = %.1f\n", i, c[i]);
    }

    return 0;
}
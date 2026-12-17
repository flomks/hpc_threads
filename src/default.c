#include <stdio.h>
#include <stdlib.h>
#include <time.h>

#define N 10000000
#define MIN_TIME 0.2
#define MEASURE 9

double a[N], b[N], c[N];

static void vecAdd(void) {
    for (int i = 0; i < N; i++) {
        c[i] = a[i] + b[i];
    }
}

int main(int argc, char *argv[]) {
    int i;
    int measure;
    long r, repetitions = 1;
    double elapsedTime, totalTime = 0.0, meanTime;

    struct timespec startTime, stopTime, diffTime;

    // init
    for (i = 0; i < N; i++) {
        a[i] = i + 1.0;
        b[i] = i + 2.0;
    }

    measure = 0;

    // repeat
    while (measure <= MEASURE) {

        // start tiume
        clock_gettime(CLOCK_MONOTONIC, &startTime);

        for (r = 0; r < repetitions; r++) {
            // vector add (seq)
            vecAdd();
        }

        // End time
        clock_gettime(CLOCK_MONOTONIC, &stopTime);

        diffTime.tv_sec = stopTime.tv_sec - startTime.tv_sec;
        diffTime.tv_nsec = stopTime.tv_nsec - startTime.tv_nsec;

        if (diffTime.tv_nsec < 0) {
            diffTime.tv_nsec += 1000000000L;
            diffTime.tv_sec--;
        }

        elapsedTime = (double) diffTime.tv_sec +
                      (double) diffTime.tv_nsec / 1E9;

        if (measure == 0) {
            if (elapsedTime < MIN_TIME)
                repetitions *= 2;
            else
                measure++;
        } else {
            totalTime += elapsedTime;
            measure++;
        }
    }

    meanTime = totalTime / (MEASURE * (double) repetitions);

    // mflops
    const double mflops = N / (meanTime * 1e6);
    printf("%d %f\n", N, mflops);

    // vec[i] calculated values
    /*
    for (i = 0; i < N; i++) {
        printf("c[%d] = %.1f\n", i, c[i]);
    }
    */


    return 0;
}
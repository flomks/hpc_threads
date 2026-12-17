#include <stdio.h>
#include <stdlib.h>
#include <pthread.h>
#include <time.h>


#define N 1000000000
#define PROCS 2
#define MIN_TIME 0.2
#define MEASURE 9

double *a, *b, *c;

typedef struct workPackage_S {
    int index0;
    int indexN;
} workPackage_T;

static void *vecAdd(void *workPackage) {
    workPackage_T *myWorkPackage = (workPackage_T *) workPackage;

    for (int i = myWorkPackage->index0; i < myWorkPackage->indexN; i++)
        c[i] = a[i] + b[i];

    return NULL;
}

int main(int argc, char *argv[]) {

    int i, chunkSize;
    int measure;
    long r, repetitions = 1;
    double elapsedTime, totalTime = 0.0, meanTime;

    //time struct
    struct timespec startTime, stopTime, diffTime;

    a = (double *) malloc (N* sizeof (double));
    b = (double *) malloc (N* sizeof (double));
    c = (double *) malloc (N* sizeof (double));

    if (a == NULL || b == NULL || c == NULL) {
        fprintf(stderr, "Out of memory\n");
        free (a);
        free (b);
        free (c);

        return EXIT_FAILURE;
    }


    for (long long cur_N = 1; cur_N <= N; cur_N *= 10) {
        for (i = 0; i < cur_N; i++) {
            a[i] = i + 1.0;
            b[i] = i + 2.0;
        }

        pthread_t *threadID = (pthread_t *) malloc(PROCS * sizeof(pthread_t));

        workPackage_T *workPackage = (workPackage_T *) malloc(PROCS *
            sizeof(workPackage_T));

        chunkSize = cur_N / PROCS;

        for (i = 0; i < PROCS; i++) {
            workPackage[i].index0 = i * chunkSize;
            workPackage[i].indexN = (i + 1) * chunkSize;
        }

        workPackage[PROCS - 1].indexN = cur_N;

        measure = 0;
        repetitions = 1;
        totalTime = 0.0;

        // repeat
        while (measure <= MEASURE) {
            clock_gettime(CLOCK_MONOTONIC, &startTime);

            for (r = 0; r < repetitions; r++) {
                for (i = 0; i < PROCS; i++)
                    pthread_create(&(threadID[i]), NULL, &vecAdd,
                                   (void *) &(workPackage[i]));

                for (i = 0; i < PROCS; i++)
                    pthread_join(threadID[i], NULL);
            }


            // end time
            clock_gettime(CLOCK_MONOTONIC, &stopTime);

            // time diff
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

        // print mflops
        const double mflops = cur_N / (meanTime * 1e6);
        printf("%d %f\n", cur_N, mflops);


        // vec[i] calculated values
        /*
        for (i = 0; i < N; i++) {
            printf("c[%d] = %.1f\n", i, c[i]);
        }
        */


        free(threadID);
        free(workPackage);
    }

    free(a);
    free(b);
    free(c);

    return 0;
}
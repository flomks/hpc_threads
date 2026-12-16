#include <stdio.h>
#include <stdlib.h>
#include <pthread.h>

#define N 5
#define PROCS 2

double a[N], b[N], c[N];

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

    for (i = 0; i < N; i++) {
        a[i] = i + 1.0;
        b[i] = i + 2.0;
    }

    pthread_t *threadID = (pthread_t *) malloc(PROCS * sizeof(pthread_t));

    workPackage_T *workPackage = (workPackage_T *) malloc(PROCS *
        sizeof(workPackage_T));

    chunkSize = N / PROCS;

    for (i = 0; i < PROCS; i++) {
        workPackage[i].index0 = i * chunkSize;
        workPackage[i].indexN = (i + 1) * chunkSize;
    }

    workPackage[PROCS - 1].indexN = N;

    for (i = 0; i < PROCS; i++)
        pthread_create(&(threadID[i]), NULL, &vecAdd,
                       (void *) &(workPackage[i]));

    for (i = 0; i < PROCS; i++)
        pthread_join(threadID[i], NULL);

    // Do something in sequential order


    for (i = 0; i < N; i++) {
        printf("c[%d] = %.1f\n", i, c[i]);
    }

    free(threadID);
    free(workPackage);

    return 0;
}
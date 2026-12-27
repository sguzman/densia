#include "../../../../tools/c_input.h"

int main(void) {
    size_t n = (size_t)next_int();
    long long *a = malloc(n*n * sizeof *a);
    if (!a) return 1;
    for (size_t i = 0; i < n*n; ++i) a[i] = next_int();
    for (size_t y = 1; y < n-1; ++y)
        for (size_t x = 1; x < n-1; ++x) {
            long long sum = 0;
            for (size_t j = y-1; j <= y+1; ++j)
                for (size_t i = x-1; i <= x+1; ++i) sum += a[j*n+i];
            printf("%d\n", sum == 3 || (sum == 4 && a[y*n+x] == 1));
        }
    free(a);
    return 0;
}

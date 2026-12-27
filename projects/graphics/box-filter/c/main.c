#include "../../../../tools/c_input.h"

int main(void) {
    size_t n = (size_t)next_int();
    long long *a = malloc(n*n * sizeof *a);
    if (!a) return 1;
    for (size_t i = 0; i < n*n; ++i) a[i] = next_int();
    for (size_t y = 0; y < n-2; ++y)
        for (size_t x = 0; x < n-2; ++x) {
            long long sum = 0;
            for (size_t j = 0; j < 3; ++j)
                for (size_t i = 0; i < 3; ++i) sum += a[(y+j)*n+x+i];
            printf("%lld\n", sum);
        }
    free(a);
    return 0;
}

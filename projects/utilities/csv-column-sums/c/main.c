#include "../../../../tools/c_input.h"

int main(void) {
    long long n = next_int(), sums[3] = {0};
    for (long long i = 0; i < n; ++i)
        for (int j = 0; j < 3; ++j) sums[j] += next_int();
    for (int j = 0; j < 3; ++j) printf("%lld\n", sums[j]);
    return 0;
}

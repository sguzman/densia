#include "../../../../tools/c_input.h"

int main(void) {
    unsigned long long n = (unsigned long long)next_int(), sum = 0;
    for (unsigned long long i = 0; i < n; ++i) sum += i * i;
    printf("%llu\n", sum);
    return 0;
}

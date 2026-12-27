#include <stdio.h>

int main(void) {
    unsigned long long sum = 0;
    for (unsigned long long i = 0; i < 10000; ++i) sum += i * i;
    printf("%llu\n", sum);
    return 0;
}

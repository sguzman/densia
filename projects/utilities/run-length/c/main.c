#include "../../../../tools/c_input.h"

int main(void) {
    long long value = next_int(), count = 1;
    while (more_tokens()) {
        long long x = next_int();
        if (x == value) ++count;
        else { printf("%lld %lld\n", value, count); value = x; count = 1; }
    }
    printf("%lld %lld\n", value, count);
    return 0;
}

#include "../../../../tools/c_input.h"

int main(void) {
    long long n = 0, sum = 0, squares = 0;
    while (more_tokens()) {
        long long x = next_int();
        ++n; sum += x; squares += x * x;
    }
    printf("%lld\n", n * squares - sum * sum);
    return 0;
}

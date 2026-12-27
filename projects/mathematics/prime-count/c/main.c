#include "../../../../tools/c_input.h"

int main(void) {
    long long n = next_int(), count = 0;
    for (long long x = 2; x <= n; ++x) {
        int prime = 1;
        for (long long d = 2; d * d <= x; ++d)
            if (x % d == 0) { prime = 0; break; }
        count += prime;
    }
    printf("%lld\n", count);
    return 0;
}

#include "../../../../tools/c_input.h"

int main(void) {
    long long a[8], total = 0;
    for (int i = 0; i < 8; ++i) a[i] = next_int();
    for (int i = 0; i < 2; ++i)
        for (int j = 0; j < 2; ++j)
            for (int k = 0; k < 2; ++k)
                total += a[2*i+k] * a[4+2*k+j] * (1+2*i+j);
    printf("%lld\n", total);
    return 0;
}

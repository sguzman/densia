#include "../../../../tools/c_input.h"

static long long floor_div(long long a, long long b) {
    long long q = a / b;
    return q - (a % b < 0);
}

int main(void) {
    long long n = next_int(), seed = next_int(), gain = next_int(), feedback = next_int();
    long long filtered = 0;
    for (long long i = 0; i < n; ++i) {
        seed = 48271 * seed % 2147483647;
        long long noise = seed % 511 - 255;
        filtered = floor_div(feedback * filtered + (4-feedback) * noise, 4);
        printf("%s%lld", i ? " " : "", floor_div(filtered * gain, 256));
    }
    putchar('\n');
    return 0;
}

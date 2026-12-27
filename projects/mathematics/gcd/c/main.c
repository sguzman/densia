#include "../../../../tools/c_input.h"

int main(void) {
    long long a = next_int(), b = next_int();
    while (b) { long long r = a % b; a = b; b = r; }
    printf("%lld\n", a);
    return 0;
}

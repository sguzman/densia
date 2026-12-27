#include "../../../../tools/c_input.h"

int main(void) {
    if (!more_tokens()) return 0;
    long long a = next_int(), b = next_int();
    while (more_tokens()) {
        long long c = next_int();
        printf("%lld\n", a+b+c);
        a = b; b = c;
    }
    return 0;
}

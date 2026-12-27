#include "../../../../tools/c_input.h"

int main(void) {
    long long x = next_int(), value = 0;
    while (more_tokens()) value = value * x + next_int();
    printf("%lld\n", value);
    return 0;
}

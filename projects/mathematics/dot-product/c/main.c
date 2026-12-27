#include "../../../../tools/c_input.h"

int main(void) {
    long long a[10000], total = 0;
    size_t n = 0;
    while (peek_byte() != '\n' && peek_byte() != EOF) {
        if (peek_byte() == ' ') { take_byte(); continue; }
        a[n++] = next_int();
    }
    take_byte();
    for (size_t i = 0; i < n; ++i) total += a[i] * next_int();
    printf("%lld\n", total);
    return 0;
}

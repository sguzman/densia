#include "../../../../tools/c_input.h"

int main(void) {
    long long count = 0;
    int inside = 0, c;
    while ((c = take_byte()) != EOF && c != '\n') {
        if (c == ' ') inside = 0;
        else if (!inside) { ++count; inside = 1; }
    }
    printf("%lld\n", count);
    return 0;
}

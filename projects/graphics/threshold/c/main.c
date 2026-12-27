#include "../../../../tools/c_input.h"

int main(void) {
    int first = 1;
    while (more_tokens()) {
        printf("%s%d", first ? "" : " ", next_int() >= 128 ? 255 : 0);
        first = 0;
    }
    putchar('\n');
    return 0;
}

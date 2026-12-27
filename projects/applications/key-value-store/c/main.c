#include "../../../../tools/c_input.h"

int main(void) {
    long long n = next_int(), count = 0, values[64] = {0};
    int present[64] = {0};
    for (long long i = 0; i < n; ++i) {
        int op = (int)next_int(), key = (int)next_int();
        long long value = next_int();
        if (op == 0) {
            if (!present[key]) ++count;
            present[key] = 1; values[key] = value;
        } else if (op == 2 && present[key]) { present[key] = 0; --count; }
        if (op == 3) printf("1 %lld\n", count);
        else printf("%d %lld\n", present[key], present[key] ? values[key] : 0);
    }
    return 0;
}

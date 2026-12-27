#include "../../../../tools/c_input.h"

int main(void) {
    long long threshold = next_int(), n = next_int();
    long long weights[8] = {0}, counts[8] = {0}, sums[8] = {0};
    for (long long i = 0; i < n; ++i) {
        int kind = (int)next_int(), group = (int)next_int();
        long long value = next_int();
        if (kind == 0) weights[group] = value;
        else if (value >= threshold && weights[group] != 0) {
            ++counts[group]; sums[group] += value * weights[group];
        }
    }
    for (int i = 0; i < 8; ++i) printf("%lld %lld\n", counts[i], sums[i]);
    return 0;
}

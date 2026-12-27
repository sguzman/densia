#include "../../../../tools/c_input.h"

static long long floor_div(long long a, long long b) {
    return a / b - (a % b < 0);
}

int main(void) {
    static const long long w1[3][4] = {{8,-4,12,0},{-8,16,4,-12},{0,8,-16,4}};
    static const long long b1[3] = {2,-3,1};
    static const long long w2[2][3] = {{12,-8,4},{-4,8,16}};
    static const long long b2[2] = {1,-2};
    long long n = next_int();
    for (long long t = 0; t < n; ++t) {
        long long x[4], hidden[3];
        for (int i = 0; i < 4; ++i) x[i] = next_int();
        for (int i = 0; i < 3; ++i) {
            long long sum = 0;
            for (int j = 0; j < 4; ++j) sum += w1[i][j] * x[j];
            hidden[i] = floor_div(sum, 16) + b1[i];
            if (hidden[i] < 0) hidden[i] = 0;
        }
        for (int i = 0; i < 2; ++i) {
            long long sum = 0;
            for (int j = 0; j < 3; ++j) sum += w2[i][j] * hidden[j];
            printf("%lld%c", floor_div(sum, 16) + b2[i], i ? '\n' : ' ');
        }
    }
    return 0;
}

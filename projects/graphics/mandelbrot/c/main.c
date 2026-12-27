#include "../../../../tools/c_input.h"

int main(void) {
    int n = (int)next_int();
    for (int y = 0; y < n; ++y)
        for (int x = 0; x < n; ++x) {
            double a = 3.0*x/n-2.0, b = 3.0*y/n-1.5, r = 0, i = 0;
            int count = 0;
            while (count < 32 && r*r+i*i <= 4.0) {
                double next = r*r-i*i+a;
                i = 2.0*r*i+b; r = next; ++count;
            }
            printf("%d\n", count);
        }
    return 0;
}

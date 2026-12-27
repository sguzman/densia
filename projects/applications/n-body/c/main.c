#include "../../../../tools/c_input.h"

typedef struct { double x, y, vx, vy, mass; } Body;

int main(void) {
    int n = (int)next_int(), steps = (int)next_int();
    Body *b = malloc((size_t)n * sizeof *b);
    if (!b) return 1;
    for (int i = 0; i < n; ++i) {
        b[i].x = next_double(); b[i].y = next_double();
        b[i].vx = next_double(); b[i].vy = next_double(); b[i].mass = next_double();
    }
    for (int t = 0; t < steps; ++t) {
        for (int i = 0; i < n; ++i)
            for (int j = 0; j < n; ++j) {
                if (i == j) continue;
                double dx = b[j].x-b[i].x, dy = b[j].y-b[i].y;
                double k = b[j].mass / pow(1.0+dx*dx+dy*dy, 1.5) * 0.01;
                b[i].vx += dx*k; b[i].vy += dy*k;
            }
        for (int i = 0; i < n; ++i) {
            b[i].x += b[i].vx*0.01; b[i].y += b[i].vy*0.01;
        }
    }
    for (int i = 0; i < n; ++i) {
        double values[4] = {b[i].x, b[i].y, b[i].vx, b[i].vy};
        for (int j = 0; j < 4; ++j) printf("%lld\n", (long long)floor(values[j]*1e6+0.5));
    }
    free(b);
    return 0;
}

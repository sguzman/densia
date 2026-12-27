#include "../../../../tools/c_input.h"

typedef struct { long long x, y, z, radius, color; } Sphere;

int main(void) {
    int n = (int)next_int(), count = (int)next_int();
    Sphere *s = malloc((size_t)count * sizeof *s);
    if (!s && count) return 1;
    for (int i = 0; i < count; ++i) {
        s[i].x = next_int(); s[i].y = next_int(); s[i].z = next_int();
        s[i].radius = next_int(); s[i].color = next_int();
    }
    for (int y = 0; y < n; ++y)
        for (int x = 0; x < n; ++x) {
            double best = INFINITY;
            long long pixel = 0;
            for (int j = 0; j < count; ++j) {
                long long dx = x-s[j].x, dy = y-s[j].y, r2 = s[j].radius*s[j].radius;
                long long d = r2-dx*dx-dy*dy;
                if (d < 0) continue;
                double z = (double)s[j].z-sqrt((double)d);
                if (z < best) {
                    best = z;
                    pixel = s[j].color * (r2+d) / (2*r2);
                }
            }
            printf("%lld\n", pixel);
        }
    free(s);
    return 0;
}

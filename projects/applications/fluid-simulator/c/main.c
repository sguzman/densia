#include "../../../../tools/c_input.h"

int main(void) {
    int w = (int)next_int(), h = (int)next_int(), steps = (int)next_int();
    long long *g = malloc((size_t)w * (size_t)h * sizeof *g);
    if (!g) return 1;
    for (int i = 0; i < w*h; ++i) g[i] = next_int();
    for (int t = 0; t < steps; ++t) {
        for (int parity = 0; parity < 2; ++parity)
            for (int y = parity; y < h; y += 2)
                for (int x = 0; x < w; ++x) {
                    int a = y*w+x, b = ((y+1)%h)*w+x;
                    if (g[a] < 0 || g[b] < 0) continue;
                    long long flow = g[a] < 255-g[b] ? g[a] : 255-g[b];
                    g[a] -= flow; g[b] += flow;
                }
        for (int parity = 0; parity < 2; ++parity)
            for (int y = 0; y < h; ++y)
                for (int x = parity; x < w; x += 2) {
                    int a = y*w+x, b = y*w+(x+1)%w;
                    if (g[a] < 0 || g[b] < 0) continue;
                    long long total = g[a]+g[b];
                    g[a] = total/2; g[b] = (total+1)/2;
                }
    }
    for (int i = 0; i < w*h; ++i) printf("%s%lld", i ? " " : "", g[i]);
    putchar('\n'); free(g);
    return 0;
}

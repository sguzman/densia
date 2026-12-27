#include "../../../../tools/c_input.h"

static long long edge(long long ax, long long ay, long long bx, long long by,
                      long long px, long long py) {
    return (bx-ax)*(py-2*ay) - (by-ay)*(px-2*ax);
}

int main(void) {
    int w = (int)next_int(), h = (int)next_int(), n = (int)next_int();
    size_t size = (size_t)w * (size_t)h;
    long long *depth = malloc(size * sizeof *depth), *pixels = calloc(size, sizeof *pixels);
    if (!depth || !pixels) { free(depth); free(pixels); return 1; }
    for (size_t i = 0; i < size; ++i) depth[i] = 65536;
    for (int t = 0; t < n; ++t) {
        long long ax=next_int(), ay=next_int(), bx=next_int(), by=next_int();
        long long cx=next_int(), cy=next_int(), z=next_int(), color=next_int();
        long long area = (bx-ax)*(cy-ay)-(by-ay)*(cx-ax);
        if (!area) continue;
        for (int y = 0; y < h; ++y)
            for (int x = 0; x < w; ++x) {
                size_t i = (size_t)y*(size_t)w+(size_t)x;
                if (z >= depth[i]) continue;
                long long px=2*x+1, py=2*y+1;
                long long a=edge(ax,ay,bx,by,px,py), b=edge(bx,by,cx,cy,px,py);
                long long c=edge(cx,cy,ax,ay,px,py);
                if ((area > 0 && a >= 0 && b >= 0 && c >= 0) ||
                    (area < 0 && a <= 0 && b <= 0 && c <= 0)) {
                    depth[i] = z; pixels[i] = color;
                }
            }
    }
    for (size_t i = 0; i < size; ++i) printf("%s%lld", i ? " " : "", pixels[i]);
    putchar('\n'); free(depth); free(pixels);
    return 0;
}

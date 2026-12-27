#include "../../../../tools/c_input.h"

typedef struct { long long x, y; } Vec;

static long long floor_div(long long a, long long b) {
    return a/b - (a%b < 0);
}

int main(void) {
    static const Vec embedding[4] = {{1,0},{0,1},{-1,1},{1,-1}};
    static const Vec position[4] = {{0,0},{1,0},{0,1},{-1,0}};
    int n = (int)next_int();
    Vec keys[128], values[128];
    for (int t = 0; t < n; ++t) {
        int token = (int)next_int();
        Vec x = {embedding[token].x+position[t%4].x, embedding[token].y+position[t%4].y};
        Vec q = {x.x+x.y, x.y};
        keys[t] = (Vec){x.x, x.x-x.y}; values[t] = x;
        long long total=0, sx=0, sy=0;
        for (int j = 0; j <= t; ++j) {
            long long score = floor_div(q.x*keys[j].x+q.y*keys[j].y, 2);
            if (score < -4) score = -4;
            if (score > 4) score = 4;
            long long weight = 1LL << (score+4);
            total += weight; sx += weight*values[j].x; sy += weight*values[j].y;
        }
        long long cx=floor_div(sx,total), cy=floor_div(sy,total);
        long long hx=x.x+cx+cy, hy=x.y-cx+cy;
        long long fx=hx-hy, fy=-hx+2*hy+1;
        if (fx < 0) fx = 0;
        if (fy < 0) fy = 0;
        long long zx=hx+fx-1, zy=hy+fx+fy;
        printf("%lld %lld %lld\n", zx, zy+1, zx-zy-1);
    }
    return 0;
}

#include "../../../../tools/c_input.h"

static int sign(int n) { return (n > 0) - (n < 0); }

int main(void) {
    int w=(int)next_int(), h=(int)next_int(), n=(int)next_int();
    int p=(int)next_int(), hp=(int)next_int(), e=(int)next_int(), eh=(int)next_int();
    int *grid = malloc((size_t)w * (size_t)h * sizeof *grid);
    int *commands = malloc((size_t)(n ? n : 1) * sizeof *commands);
    if (!grid || !commands) { free(grid); free(commands); return 1; }
    for (int i = 0; i < w*h; ++i) grid[i] = (int)next_int();
    for (int i = 0; i < n; ++i) commands[i] = (int)next_int();
    int offsets[5] = {0,-w,1,w,-1}, gold = 0, turns = 0;
    for (int i = 0; i < n && hp != 0; ++i) {
        int cmd = commands[i], target = p + offsets[cmd];
        if (cmd != 0 && grid[target] != -1) {
            if (eh > 0 && target == e) {
                eh = eh > 2 ? eh-2 : 0;
                if (!eh) ++gold;
            } else {
                p = target;
                if (grid[p] == 1) { hp = hp+3 < 10 ? hp+3 : 10; grid[p] = 0; }
                else if (grid[p] == 2) { gold += 5; grid[p] = 0; }
            }
        }
        if (eh > 0) {
            int dx = p%w-e%w, dy = p/w-e/w;
            if (abs(dx)+abs(dy) == 1) hp = hp > 0 ? hp-1 : 0;
            else if (dx && grid[e+sign(dx)] != -1) e += sign(dx);
            else if (dy && grid[e+w*sign(dy)] != -1) e += w*sign(dy);
        }
        ++turns;
    }
    printf("%d %d %d %d %d %d", turns, hp, gold, p, e, eh);
    for (int i = 0; i < w*h; ++i) printf(" %d", grid[i]);
    putchar('\n'); free(grid); free(commands);
    return 0;
}

#include "../../../../tools/c_input.h"

typedef struct { int x, y; } Cell;

static void shape(char p, Cell c[4]) {
    static const Cell shapes[7][4] = {
        {{0,0},{1,0},{2,0},{3,0}}, {{0,0},{1,0},{0,1},{1,1}},
        {{0,0},{1,0},{2,0},{1,1}}, {{1,0},{2,0},{0,1},{1,1}},
        {{0,0},{1,0},{1,1},{2,1}}, {{0,0},{0,1},{1,1},{2,1}},
        {{2,0},{0,1},{1,1},{2,1}}
    };
    const char *names = "IOTSZJL";
    const char *at = strchr(names, p);
    memcpy(c, shapes[at-names], sizeof shapes[0]);
}

static int fits(const int board[20], const Cell c[4], int x, int y) {
    for (int i = 0; i < 4; ++i) {
        int a=x+c[i].x, b=y+c[i].y;
        if (a < 0 || a >= 10 || b < 0 || b >= 20 || (board[b] & (1 << a))) return 0;
    }
    return 1;
}

int main(void) {
    int n=(int)next_int(), board[20]={0}, locked=0, cleared=0, top=0;
    for (int t = 0; t < n; ++t) {
        char piece[8], commands[4096];
        if (!next_word(piece, sizeof piece) || !next_word(commands, sizeof commands)) return 1;
        Cell cells[4]; shape(piece[0], cells);
        int x=3, y=0;
        if (!fits(board, cells, x, y)) { top=1; break; }
        for (size_t j = 0; commands[j]; ++j) {
            char cmd = commands[j];
            if (cmd == 'L' || cmd == 'R') {
                int nx = x + (cmd == 'L' ? -1 : 1);
                if (fits(board, cells, nx, y)) x = nx;
            } else if (cmd == 'C') {
                int height = 1;
                Cell rotated[4];
                for (int i = 0; i < 4; ++i) if (cells[i].y+1 > height) height=cells[i].y+1;
                for (int i = 0; i < 4; ++i) rotated[i]=(Cell){height-1-cells[i].y,cells[i].x};
                if (fits(board, rotated, x, y)) memcpy(cells, rotated, sizeof cells);
            }
        }
        while (fits(board, cells, x, y+1)) ++y;
        for (int i = 0; i < 4; ++i) board[y+cells[i].y] |= 1 << (x+cells[i].x);
        ++locked;
        int dst = 19;
        for (int src = 19; src >= 0; --src)
            if (board[src] == 1023) ++cleared;
            else board[dst--] = board[src];
        while (dst >= 0) board[dst--] = 0;
    }
    printf("%d %d %d", locked, cleared, top);
    for (int i = 0; i < 20; ++i) printf(" %d", board[i]);
    putchar('\n');
    return 0;
}

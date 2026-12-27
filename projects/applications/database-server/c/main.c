#include "../../../../tools/c_input.h"

typedef struct { int present; long long value; } Row;

int main(void) {
    long long n = next_int();
    Row rows[64] = {{0}}, saved[64] = {{0}};
    int snapshot = 0;
    for (long long i = 0; i < n; ++i) {
        int op = (int)next_int(), key = (int)next_int();
        long long value = next_int(), result = 0;
        int status = 0;
        switch (op) {
        case 0: if (rows[key].present) status = 2;
                else { rows[key].present = 1; rows[key].value = value; } break;
        case 1: if (!rows[key].present) status = 1;
                else rows[key].value = value;
                break;
        case 2: if (!rows[key].present) status = 1;
                rows[key].present = 0; break;
        case 3: if (!rows[key].present) status = 1;
                else result = rows[key].value;
                break;
        case 4: case 5:
            for (int k = key; k < 64 && k <= value; ++k)
                if (rows[k].present) result += op == 4 ? 1 : rows[k].value;
            break;
        case 6: if (snapshot) status = 3;
                else { memcpy(saved, rows, sizeof rows); snapshot = 1; } break;
        case 7: case 8:
            if (!snapshot) status = 3;
            else { if (op == 8) memcpy(rows, saved, sizeof rows); snapshot = 0; }
            break;
        default: return 1;
        }
        printf("%d %lld\n", status, result);
    }
    return 0;
}

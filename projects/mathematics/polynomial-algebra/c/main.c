#include "../../../../tools/c_input.h"

typedef struct { long long c[9]; } Poly;

static Poly constant(long long x) {
    Poly p = {{0}};
    p.c[0] = x;
    return p;
}

static Poly multiply(Poly a, Poly b) {
    Poly c = {{0}};
    for (int i = 0; i < 9; ++i)
        for (int j = 0; j < 9-i; ++j) c.c[i+j] += a.c[i] * b.c[j];
    return c;
}

int main(void) {
    int n = (int)next_int(), top = 0;
    Poly *stack = malloc((size_t)n * sizeof *stack);
    if (!stack) return 1;
    for (int t = 0; t < n; ++t) {
        int op = (int)next_int();
        long long arg = next_int();
        if (op == 0) stack[top++] = constant(arg);
        else if (op == 1) { Poly x = {{0}}; x.c[1] = 1; stack[top++] = x; }
        else if (op >= 2 && op <= 4) {
            Poly b = stack[--top], a = stack[--top], c = {{0}};
            if (op == 4) c = multiply(a, b);
            else for (int i = 0; i < 9; ++i) c.c[i] = a.c[i] + (op == 2 ? b.c[i] : -b.c[i]);
            stack[top++] = c;
        } else if (op == 5) {
            Poly a = stack[--top], d = {{0}};
            for (int i = 0; i < 8; ++i) d.c[i] = (i+1) * a.c[i+1];
            stack[top++] = d;
        } else {
            Poly a = stack[--top];
            long long v = 0;
            for (int i = 8; i >= 0; --i) v = v * arg + a.c[i];
            stack[top++] = constant(v);
        }
    }
    for (int i = 0; i < 9; ++i) printf("%s%lld", i ? " " : "", stack[0].c[i]);
    putchar('\n');
    free(stack);
    return 0;
}

#include "../../../../tools/c_input.h"

typedef struct { int op; long long arg; } Node;

static void compile(const Node *nodes, int *pos, long long *code, int *end) {
    Node node = nodes[(*pos)++];
    if (node.op == 0) code[(*end)++] = node.arg;
    else if (node.op == 1) code[(*end)++] = -5;
    else {
        compile(nodes, pos, code, end);
        if (node.op != 5) compile(nodes, pos, code, end);
        code[(*end)++] = 1-node.op;
    }
}

int main(void) {
    long long x = next_int();
    int n = (int)next_int();
    Node *nodes = malloc((size_t)n * sizeof *nodes);
    long long *code = malloc((size_t)n * sizeof *code), *stack = malloc((size_t)n * sizeof *stack);
    if (!nodes || !code || !stack) { free(nodes); free(code); free(stack); return 1; }
    for (int i = 0; i < n; ++i) { nodes[i].op = (int)next_int(); nodes[i].arg = next_int(); }
    int pos=0, end=0, top=0;
    compile(nodes, &pos, code, &end);
    for (int i = 0; i < end; ++i) {
        long long op = code[i];
        if (op >= 0) stack[top++] = op;
        else if (op == -5) stack[top++] = x;
        else if (op == -4) stack[top-1] = -stack[top-1];
        else {
            long long b = stack[--top], a = stack[--top];
            stack[top++] = op == -1 ? a+b : op == -2 ? a-b : a*b;
        }
    }
    printf("%lld\n", stack[0]);
    free(nodes); free(code); free(stack);
    return 0;
}

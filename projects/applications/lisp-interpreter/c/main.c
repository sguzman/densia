#include "../../../../tools/c_input.h"

#include <stddef.h>

typedef struct Block {
    struct Block *next;
    max_align_t alignment;
} Block;
typedef struct { Block *head; } Arena;

static void *allocate(Arena *arena, size_t size) {
    Block *block = calloc(1, sizeof *block + size);
    if (!block) exit(1);
    block->next = arena->head; arena->head = block;
    return block + 1;
}

static void release(Arena *arena) {
    while (arena->head) {
        Block *next = arena->head->next;
        free(arena->head); arena->head = next;
    }
}

typedef struct Node {
    int kind;
    long long number;
    char *name;
    struct Node *first, *next;
} Node;

typedef struct Env Env;
typedef struct {
    int closure;
    long long number;
    Node *parameter, *body;
    Env *environment;
} Value;
struct Env { Node *name; Value value; Env *parent; };

static Node *parse(Arena *arena) {
    skip_separators();
    Node *node = allocate(arena, sizeof *node);
    if (peek_byte() == '(') {
        take_byte(); node->kind = 0;
        Node **tail = &node->first;
        for (;;) {
            skip_separators();
            if (peek_byte() == ')') { take_byte(); break; }
            if (peek_byte() == EOF) exit(1);
            *tail = parse(arena);
            tail = &(*tail)->next;
        }
    } else {
        size_t size = 0, capacity = 16;
        char *token = malloc(capacity);
        if (!token) exit(1);
        int c;
        while ((c = peek_byte()) != EOF && c > 32 && c != '(' && c != ')') {
            if (size+1 == capacity) {
                capacity *= 2;
                char *next = realloc(token, capacity);
                if (!next) exit(1);
                token = next;
            }
            token[size++] = (char)take_byte();
        }
        if (!size) exit(1);
        token[size] = '\0';
        char *end;
        long long number = strtoll(token, &end, 10);
        if (*end == '\0') { node->kind = 1; node->number = number; }
        else {
            node->kind = 2;
            node->name = allocate(arena, size+1);
            memcpy(node->name, token, size+1);
        }
        free(token);
    }
    return node;
}

static Value number(long long n) { return (Value){.number=n}; }

static Env *bind(Arena *arena, Node *name, Value value, Env *parent) {
    Env *env = allocate(arena, sizeof *env);
    *env = (Env){name, value, parent};
    return env;
}

static Value evaluate(Arena *arena, Node *node, Env *env) {
    if (node->kind == 1) return number(node->number);
    if (node->kind == 2) {
        for (Env *e = env; e; e = e->parent)
            if (!strcmp(node->name, e->name->name)) return e->value;
        exit(1);
    }
    Node *op = node->first, *a = op->next, *b = a->next;
    if (!strcmp(op->name, "if")) {
        Value condition = evaluate(arena, a, env);
        return evaluate(arena, condition.number ? b : b->next, env);
    }
    if (!strcmp(op->name, "let")) {
        Value value = evaluate(arena, b, env);
        Env *scope = bind(arena, a, value, env);
        return evaluate(arena, b->next, scope);
    }
    if (!strcmp(op->name, "fn"))
        return (Value){.closure=1, .parameter=a, .body=b, .environment=env};
    if (!strcmp(op->name, "call")) {
        Value function = evaluate(arena, a, env);
        Value argument = evaluate(arena, b, env);
        if (!function.closure) exit(1);
        Env *scope = bind(arena, function.parameter, argument, function.environment);
        return evaluate(arena, function.body, scope);
    }
    long long x = evaluate(arena, a, env).number;
    long long y = evaluate(arena, b, env).number;
    if (!strcmp(op->name, "+")) return number(x+y);
    if (!strcmp(op->name, "-")) return number(x-y);
    if (!strcmp(op->name, "*")) return number(x*y);
    if (!strcmp(op->name, "<")) return number(x<y);
    if (!strcmp(op->name, "=")) return number(x==y);
    exit(1);
}

int main(void) {
    while (more_tokens()) {
        Arena arena = {0};
        Node *root = parse(&arena);
        Value value = evaluate(&arena, root, NULL);
        if (value.closure) { release(&arena); return 1; }
        printf("%lld\n", value.number);
        release(&arena);
    }
    return 0;
}

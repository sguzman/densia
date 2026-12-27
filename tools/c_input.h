#ifndef DENSIA_INPUT_H
#define DENSIA_INPUT_H

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

static unsigned char input_buffer[65536];
static size_t input_pos, input_len;

static inline int peek_byte(void) {
    if (input_pos == input_len) {
        input_len = fread(input_buffer, 1, sizeof input_buffer, stdin);
        input_pos = 0;
        if (!input_len) return EOF;
    }
    return input_buffer[input_pos];
}

static inline int take_byte(void) {
    int c = peek_byte();
    if (c != EOF) ++input_pos;
    return c;
}

static inline void skip_separators(void) {
    int c;
    while ((c = peek_byte()) != EOF && (c <= 32 || c == ',')) take_byte();
}

static inline int more_tokens(void) {
    skip_separators();
    return peek_byte() != EOF;
}

static inline long long next_int(void) {
    skip_separators();
    int sign = 1, c = peek_byte();
    if (c == '-') { sign = -1; take_byte(); }
    long long value = 0;
    while ((c = peek_byte()) >= '0' && c <= '9')
        value = value * 10 + take_byte() - '0';
    return sign * value;
}

static inline int next_word(char *out, size_t size) {
    skip_separators();
    int c;
    size_t n = 0;
    while ((c = peek_byte()) != EOF && c > 32 && c != ',') {
        if (n + 1 < size) out[n++] = (char)c;
        take_byte();
    }
    out[n] = '\0';
    return n != 0;
}

static inline double next_double(void) {
    char token[128];
    next_word(token, sizeof token);
    return strtod(token, NULL);
}
#endif

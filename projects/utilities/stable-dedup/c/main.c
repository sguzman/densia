#include "../../../../tools/c_input.h"

#include <stdint.h>

typedef struct { uint64_t key; unsigned char used; } Entry;

static size_t bucket(uint64_t x, size_t mask) {
    x ^= x >> 30; x *= UINT64_C(0xbf58476d1ce4e5b9);
    x ^= x >> 27; x *= UINT64_C(0x94d049bb133111eb);
    x ^= x >> 31;
    return (size_t)x & mask;
}

static void place(Entry *table, size_t capacity, uint64_t key) {
    size_t i = bucket(key, capacity-1);
    while (table[i].used) i = (i+1) & (capacity-1);
    table[i] = (Entry){key, 1};
}

int main(void) {
    size_t count=0, capacity=64;
    Entry *table = calloc(capacity, sizeof *table);
    if (!table) return 1;
    while (more_tokens()) {
        long long value = next_int();
        uint64_t key = (uint64_t)value;
        size_t i = bucket(key, capacity-1);
        while (table[i].used && table[i].key != key) i = (i+1) & (capacity-1);
        if (table[i].used) continue;
        if ((count+1)*10 >= capacity*7) {
            size_t old_capacity = capacity;
            Entry *old = table;
            capacity *= 2;
            table = calloc(capacity, sizeof *table);
            if (!table) { free(old); return 1; }
            for (size_t j = 0; j < old_capacity; ++j)
                if (old[j].used) place(table, capacity, old[j].key);
            free(old);
            i = bucket(key, capacity-1);
            while (table[i].used) i = (i+1) & (capacity-1);
        }
        table[i] = (Entry){key, 1}; ++count;
        printf("%lld\n", value);
    }
    free(table);
    return 0;
}

#include "../vkbench.h"
int main(void) {
    vkbench_init();
    int n = vkbench_count();
    vkbench_begin();
    for (int i = 0; i < n; ++i) vkbench_step();
    return vkbench_finish();
}

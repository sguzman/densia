/* Run the Vulkan backend under the host's dynamic linker and C runtime.
 * The protocol acknowledges each submission, preserving serial execution.
 */
#include "vkbench.h"
#include <stdio.h>

static int acknowledge(int value) {
    return putchar(value) != EOF && fflush(stdout) == 0;
}
int main(void) {
    vkbench_init();
    if (!acknowledge('R')) return 2;
    int c;
    while ((c = getchar()) != EOF) {
        switch (c) {
        case 'B':
            vkbench_begin();
            if (!acknowledge('B')) return 2;
            break;
        case 'S':
            vkbench_step();
            if (!acknowledge('S')) return 2;
            break;
        case 'F':
            return vkbench_finish();
        default:
            fprintf(stderr, "vkbench worker: invalid command %d\n", c);
            return 2;
        }
    }
    fprintf(stderr, "vkbench worker: command stream closed\n");
    return 2;
}

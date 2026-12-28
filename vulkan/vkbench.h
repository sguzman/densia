#ifndef DENSIA_VKBENCH_H
#define DENSIA_VKBENCH_H
/* The same C ABI is used by every host. Errors terminate the process with status 2. */
int vkbench_init(void);
int vkbench_count(void);
int vkbench_begin(void);
int vkbench_step(void);
int vkbench_finish(void);
#endif

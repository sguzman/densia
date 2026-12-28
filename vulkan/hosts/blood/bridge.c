#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
static int (*init_fn)(void), (*count_fn)(void), (*begin_fn)(void), (*step_fn)(void), (*finish_fn)(void);
int db_vk_init(void) {
    const char *path = getenv("DENSIA_VK_LIB");
    void *lib = path ? dlopen(path, RTLD_NOW | RTLD_LOCAL) : NULL;
    if (!lib) { fprintf(stderr, "Blood Vulkan bridge: %s\n", dlerror()); exit(2); }
#define LOAD(dst, name) do { *(void **)(&(dst)) = dlsym(lib, name); if (!(dst)) { fprintf(stderr, "missing %s\n", name); exit(2); } } while (0)
    LOAD(init_fn, "vkbench_init"); LOAD(count_fn, "vkbench_count");
    LOAD(begin_fn, "vkbench_begin"); LOAD(step_fn, "vkbench_step"); LOAD(finish_fn, "vkbench_finish");
    return init_fn();
}
int db_vk_count(void) { return count_fn(); }
int db_vk_begin(void) { return begin_fn(); }
int db_vk_step(void) { return step_fn(); }
int db_vk_finish(void) { return finish_fn(); }

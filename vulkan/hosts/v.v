// The build script supplies the library search path and rpath.
fn C.vkbench_init() int
fn C.vkbench_count() int
fn C.vkbench_begin() int
fn C.vkbench_step() int
fn C.vkbench_finish() int
fn main() {
    C.vkbench_init()
    n := C.vkbench_count()
    C.vkbench_begin()
    for _ in 0 .. n { C.vkbench_step() }
    C.vkbench_finish()
}

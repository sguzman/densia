#[link(name = "densia_vk")]
unsafe extern "C" {
    fn vkbench_init() -> i32;
    fn vkbench_count() -> i32;
    fn vkbench_begin() -> i32;
    fn vkbench_step() -> i32;
    fn vkbench_finish() -> i32;
}
fn main() {
    unsafe {
        vkbench_init();
        let n = vkbench_count();
        vkbench_begin();
        for _ in 0..n { vkbench_step(); }
        vkbench_finish();
    }
}

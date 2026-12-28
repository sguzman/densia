# Experimental!
LibPath ← ⊡1&args
Lib ← &ffi ⊂LibPath
◌ Lib {"int" "vkbench_init"} {}
◌ Lib {"int" "vkbench_begin"} {}
⍥(◌ Lib {"int" "vkbench_step"} {}) (Lib {"int" "vkbench_count"} {})
◌ Lib {"int" "vkbench_finish"} {}

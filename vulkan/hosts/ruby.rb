require "fiddle/import"
module Vk
  extend Fiddle::Importer
  dlload ENV.fetch("DENSIA_VK_LIB")
  extern "int vkbench_init()"
  extern "int vkbench_count()"
  extern "int vkbench_begin()"
  extern "int vkbench_step()"
  extern "int vkbench_finish()"
end
Vk.vkbench_init
n = Vk.vkbench_count
Vk.vkbench_begin
n.times { Vk.vkbench_step }
Vk.vkbench_finish

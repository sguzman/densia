#define _GNU_SOURCE
#define _POSIX_C_SOURCE 200809L
#include "vkbench.h"
#include <vulkan/vulkan.h>
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <inttypes.h>
#include <limits.h>

#define CHECK(call) do { VkResult r_ = (call); if (r_ != VK_SUCCESS) { \
    fprintf(stderr, "%s failed: %d (%s:%d)\n", #call, r_, __FILE__, __LINE__); exit(2); } } while (0)
static void fail(const char *s) { fprintf(stderr, "vkbench: %s\n", s); exit(2); }
static uint64_t now_ns(void) {
    struct timespec t;
    if (clock_gettime(CLOCK_MONOTONIC, &t)) fail("clock_gettime");
    return (uint64_t)t.tv_sec * 1000000000u + (uint64_t)t.tv_nsec;
}
static int number(const char *key, int fallback, int lo, int hi) {
    const char *v = getenv(key); if (!v) return fallback;
    char *end = NULL; long x = strtol(v, &end, 10);
    if (!*v || *end || x < lo || x > hi) fail(key);
    return (int)x;
}
typedef struct { VkBuffer buffer; VkDeviceMemory memory; void *map; } Buffer;
static VkInstance instance;
static VkPhysicalDevice physical;
static VkDevice device;
static VkQueue queue;
static VkPhysicalDeviceProperties props;
static VkPhysicalDeviceDriverProperties driver = { .sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_DRIVER_PROPERTIES };
static VkPhysicalDeviceMemoryProperties memprops;
static VkCommandPool pool;
static VkCommandBuffer cmd;
static VkFence fence;
static VkQueryPool queries;
static uint32_t family, timestamp_bits;
static VkDescriptorSetLayout set_layout;
static VkDescriptorPool set_pool;
static VkDescriptorSet set;
static VkPipelineLayout layout;
static VkPipeline pipeline;
static VkRenderPass renderpass;
static VkImage image;
static VkDeviceMemory image_memory;
static VkImageView view;
static VkFramebuffer framebuffer;
static Buffer input, output;
static int n, iterations, raster, scene, fractal, active;
static uint64_t start, setup_ns, device_ticks, checksum;
static int measured_steps;

static uint32_t memory_type(uint32_t bits, VkMemoryPropertyFlags flags) {
    for (uint32_t i = 0; i < memprops.memoryTypeCount; ++i)
        if ((bits & (1u << i)) && (memprops.memoryTypes[i].propertyFlags & flags) == flags) return i;
    fail("required memory type unavailable"); return 0;
}
static Buffer buffer_create(VkDeviceSize size, VkBufferUsageFlags usage) {
    Buffer b = {0};
    VkBufferCreateInfo ci = { .sType = VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO, .size = size,
        .usage = usage, .sharingMode = VK_SHARING_MODE_EXCLUSIVE };
    CHECK(vkCreateBuffer(device, &ci, NULL, &b.buffer));
    VkMemoryRequirements req; vkGetBufferMemoryRequirements(device, b.buffer, &req);
    VkMemoryAllocateInfo ai = { .sType = VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO, .allocationSize = req.size,
        .memoryTypeIndex = memory_type(req.memoryTypeBits, VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT) };
    CHECK(vkAllocateMemory(device, &ai, NULL, &b.memory));
    CHECK(vkBindBufferMemory(device, b.buffer, b.memory, 0));
    CHECK(vkMapMemory(device, b.memory, 0, VK_WHOLE_SIZE, 0, &b.map));
    return b;
}
static void buffer_destroy(Buffer b) {
    if (b.map) vkUnmapMemory(device, b.memory);
    if (b.buffer) vkDestroyBuffer(device, b.buffer, NULL);
    if (b.memory) vkFreeMemory(device, b.memory, NULL);
}
static VkShaderModule shader(const char *name) {
    const char *dir = getenv("DENSIA_VK_SHADER_DIR");
    if (!dir) fail("DENSIA_VK_SHADER_DIR missing");
    char path[4096]; if (snprintf(path, sizeof(path), "%s/%s.spv", dir, name) >= (int)sizeof(path)) fail("shader path too long");
    FILE *f = fopen(path, "rb"); if (!f) fail(path);
    if (fseek(f, 0, SEEK_END)) fail("shader seek");
    long size = ftell(f); if (size <= 0 || size % 4) fail("invalid SPIR-V size");
    rewind(f); uint32_t *code = malloc((size_t)size); if (!code) fail("allocation");
    if (fread(code, 1, (size_t)size, f) != (size_t)size) fail("shader read");
    fclose(f);
    VkShaderModuleCreateInfo ci = { .sType = VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO,
        .codeSize = (size_t)size, .pCode = code };
    VkShaderModule mod; CHECK(vkCreateShaderModule(device, &ci, NULL, &mod)); free(code); return mod;
}
static void select_device(void) {
    VkApplicationInfo app = { .sType = VK_STRUCTURE_TYPE_APPLICATION_INFO, .pApplicationName = "Densia",
        .apiVersion = VK_API_VERSION_1_2 };
    VkInstanceCreateInfo ici = { .sType = VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO, .pApplicationInfo = &app };
    CHECK(vkCreateInstance(&ici, NULL, &instance));
    uint32_t count = 0; CHECK(vkEnumeratePhysicalDevices(instance, &count, NULL));
    if (!count) fail("no Vulkan devices");
    VkPhysicalDevice *devices = calloc(count, sizeof(*devices)); if (!devices) fail("allocation");
    CHECK(vkEnumeratePhysicalDevices(instance, &count, devices));
    const char *mode = getenv("DENSIA_VK_MODE"), *match = getenv("DENSIA_VK_DEVICE");
    if (!mode) mode = "software";
    if (strcmp(mode, "software") && strcmp(mode, "hardware")) fail("invalid mode");
    for (uint32_t i = 0; i < count && !physical; ++i) {
        VkPhysicalDeviceProperties p; vkGetPhysicalDeviceProperties(devices[i], &p);
        int cpu = p.deviceType == VK_PHYSICAL_DEVICE_TYPE_CPU;
        int gpu = p.deviceType == VK_PHYSICAL_DEVICE_TYPE_INTEGRATED_GPU ||
                  p.deviceType == VK_PHYSICAL_DEVICE_TYPE_DISCRETE_GPU ||
                  p.deviceType == VK_PHYSICAL_DEVICE_TYPE_VIRTUAL_GPU;
        if ((!strcmp(mode, "software") && !cpu) || (!strcmp(mode, "hardware") && !gpu)) continue;
        if (match && !strstr(p.deviceName, match)) continue;
        if (p.apiVersion < VK_API_VERSION_1_2) continue;
        uint32_t qcount = 0; vkGetPhysicalDeviceQueueFamilyProperties(devices[i], &qcount, NULL);
        VkQueueFamilyProperties *q = calloc(qcount, sizeof(*q)); if (!q) fail("allocation");
        vkGetPhysicalDeviceQueueFamilyProperties(devices[i], &qcount, q);
        for (uint32_t j = 0; j < qcount; ++j) {
            VkQueueFlags need = VK_QUEUE_GRAPHICS_BIT | VK_QUEUE_COMPUTE_BIT;
            if (q[j].queueCount && (q[j].queueFlags & need) == need) {
                physical = devices[i]; family = j; timestamp_bits = q[j].timestampValidBits; break;
            }
        }
        free(q);
    }
    free(devices); if (!physical) fail("no matching Vulkan 1.2 device with graphics and compute queue");
    VkPhysicalDeviceProperties2 p2 = { .sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PROPERTIES_2, .pNext = &driver };
    vkGetPhysicalDeviceProperties2(physical, &p2); props = p2.properties;
    vkGetPhysicalDeviceMemoryProperties(physical, &memprops);
    float priority = 1.0f;
    VkDeviceQueueCreateInfo qi = { .sType = VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO, .queueFamilyIndex = family,
        .queueCount = 1, .pQueuePriorities = &priority };
    VkDeviceCreateInfo di = { .sType = VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO, .queueCreateInfoCount = 1, .pQueueCreateInfos = &qi };
    CHECK(vkCreateDevice(physical, &di, NULL, &device)); vkGetDeviceQueue(device, family, 0, &queue);
    VkCommandPoolCreateInfo pci = { .sType = VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO, .queueFamilyIndex = family };
    CHECK(vkCreateCommandPool(device, &pci, NULL, &pool));
    VkCommandBufferAllocateInfo cai = { .sType = VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO, .commandPool = pool,
        .level = VK_COMMAND_BUFFER_LEVEL_PRIMARY, .commandBufferCount = 1 };
    CHECK(vkAllocateCommandBuffers(device, &cai, &cmd));
    VkFenceCreateInfo fi = { .sType = VK_STRUCTURE_TYPE_FENCE_CREATE_INFO }; CHECK(vkCreateFence(device, &fi, NULL, &fence));
    if (timestamp_bits && props.limits.timestampPeriod > 0) {
        VkQueryPoolCreateInfo q = { .sType = VK_STRUCTURE_TYPE_QUERY_POOL_CREATE_INFO, .queryType = VK_QUERY_TYPE_TIMESTAMP, .queryCount = 2 };
        CHECK(vkCreateQueryPool(device, &q, NULL, &queries));
    }
}
static uint32_t pixel(uint32_t x, uint32_t y) { return (x * 17u + y * 31u + 13u) & 255u; }
static void compute_setup(void) {
    uint32_t m = (scene || fractal) ? (uint32_t)n : (uint32_t)n - 2;
    input = buffer_create((VkDeviceSize)n*n*4, VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
    output = buffer_create((VkDeviceSize)m*m*4, VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
    uint32_t *src = input.map;
    for (int y = 0; y < n; ++y) for (int x = 0; x < n; ++x) src[y*n+x] = pixel(x,y);
    VkDescriptorSetLayoutBinding bindings[2] = {
        { .binding = 0, .descriptorType = VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, .descriptorCount = 1, .stageFlags = VK_SHADER_STAGE_COMPUTE_BIT },
        { .binding = 1, .descriptorType = VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, .descriptorCount = 1, .stageFlags = VK_SHADER_STAGE_COMPUTE_BIT } };
    VkDescriptorSetLayoutCreateInfo sl = { .sType = VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO, .bindingCount = 2, .pBindings = bindings };
    CHECK(vkCreateDescriptorSetLayout(device, &sl, NULL, &set_layout));
    VkDescriptorPoolSize ps = { VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, 2 };
    VkDescriptorPoolCreateInfo pi = { .sType = VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO, .maxSets = 1, .poolSizeCount = 1, .pPoolSizes = &ps };
    CHECK(vkCreateDescriptorPool(device, &pi, NULL, &set_pool));
    VkDescriptorSetAllocateInfo sa = { .sType = VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO, .descriptorPool = set_pool,
        .descriptorSetCount = 1, .pSetLayouts = &set_layout };
    CHECK(vkAllocateDescriptorSets(device, &sa, &set));
    VkDescriptorBufferInfo bi[2] = { {input.buffer, 0, VK_WHOLE_SIZE}, {output.buffer, 0, VK_WHOLE_SIZE} };
    VkWriteDescriptorSet writes[2] = {0};
    for (uint32_t i = 0; i < 2; ++i) writes[i] = (VkWriteDescriptorSet){ .sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET,
        .dstSet = set, .dstBinding = i, .descriptorCount = 1, .descriptorType = VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, .pBufferInfo = &bi[i] };
    vkUpdateDescriptorSets(device, 2, writes, 0, NULL);
    VkPushConstantRange range = { VK_SHADER_STAGE_COMPUTE_BIT, 0, 4 };
    VkPipelineLayoutCreateInfo li = { .sType = VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO, .setLayoutCount = 1,
        .pSetLayouts = &set_layout, .pushConstantRangeCount = 1, .pPushConstantRanges = &range };
    CHECK(vkCreatePipelineLayout(device, &li, NULL, &layout));
    VkShaderModule mod = shader(scene ? "scene.comp" : fractal ? "fractal.comp" : "box.comp");
    VkComputePipelineCreateInfo ci = { .sType = VK_STRUCTURE_TYPE_COMPUTE_PIPELINE_CREATE_INFO, .layout = layout,
        .stage = { .sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO, .stage = VK_SHADER_STAGE_COMPUTE_BIT, .module = mod, .pName = "main" } };
    CHECK(vkCreateComputePipelines(device, VK_NULL_HANDLE, 1, &ci, NULL, &pipeline)); vkDestroyShaderModule(device, mod, NULL);
}
static void raster_setup(void) {
    VkFormatProperties fp; vkGetPhysicalDeviceFormatProperties(physical, VK_FORMAT_R32_UINT, &fp);
    if (!(fp.optimalTilingFeatures & VK_FORMAT_FEATURE_COLOR_ATTACHMENT_BIT)) fail("R32_UINT color attachment unsupported");
    output = buffer_create((VkDeviceSize)n*n*4, VK_BUFFER_USAGE_TRANSFER_DST_BIT);
    VkImageCreateInfo im = { .sType = VK_STRUCTURE_TYPE_IMAGE_CREATE_INFO, .imageType = VK_IMAGE_TYPE_2D,
        .format = VK_FORMAT_R32_UINT, .extent = {(uint32_t)n,(uint32_t)n,1}, .mipLevels = 1, .arrayLayers = 1,
        .samples = VK_SAMPLE_COUNT_1_BIT, .tiling = VK_IMAGE_TILING_OPTIMAL,
        .usage = VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT | VK_IMAGE_USAGE_TRANSFER_SRC_BIT, .sharingMode = VK_SHARING_MODE_EXCLUSIVE,
        .initialLayout = VK_IMAGE_LAYOUT_UNDEFINED };
    CHECK(vkCreateImage(device, &im, NULL, &image));
    VkMemoryRequirements req; vkGetImageMemoryRequirements(device, image, &req);
    VkMemoryAllocateInfo ai = { .sType = VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO, .allocationSize = req.size,
        .memoryTypeIndex = memory_type(req.memoryTypeBits, VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT) };
    CHECK(vkAllocateMemory(device, &ai, NULL, &image_memory)); CHECK(vkBindImageMemory(device, image, image_memory, 0));
    VkImageViewCreateInfo vi = { .sType = VK_STRUCTURE_TYPE_IMAGE_VIEW_CREATE_INFO, .image = image, .viewType = VK_IMAGE_VIEW_TYPE_2D,
        .format = VK_FORMAT_R32_UINT, .subresourceRange = {VK_IMAGE_ASPECT_COLOR_BIT,0,1,0,1} };
    CHECK(vkCreateImageView(device, &vi, NULL, &view));
    VkAttachmentDescription att = { .format = VK_FORMAT_R32_UINT, .samples = VK_SAMPLE_COUNT_1_BIT,
        .loadOp = VK_ATTACHMENT_LOAD_OP_CLEAR, .storeOp = VK_ATTACHMENT_STORE_OP_STORE,
        .stencilLoadOp = VK_ATTACHMENT_LOAD_OP_DONT_CARE, .stencilStoreOp = VK_ATTACHMENT_STORE_OP_DONT_CARE,
        .initialLayout = VK_IMAGE_LAYOUT_UNDEFINED, .finalLayout = VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL };
    VkAttachmentReference ref = {0, VK_IMAGE_LAYOUT_COLOR_ATTACHMENT_OPTIMAL};
    VkSubpassDescription sub = { .pipelineBindPoint = VK_PIPELINE_BIND_POINT_GRAPHICS, .colorAttachmentCount = 1, .pColorAttachments = &ref };
    VkSubpassDependency deps[2] = {
        { .srcSubpass = VK_SUBPASS_EXTERNAL, .dstSubpass = 0, .srcStageMask = VK_PIPELINE_STAGE_TOP_OF_PIPE_BIT,
          .dstStageMask = VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT, .dstAccessMask = VK_ACCESS_COLOR_ATTACHMENT_WRITE_BIT },
        { .srcSubpass = 0, .dstSubpass = VK_SUBPASS_EXTERNAL, .srcStageMask = VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT,
          .dstStageMask = VK_PIPELINE_STAGE_TRANSFER_BIT, .srcAccessMask = VK_ACCESS_COLOR_ATTACHMENT_WRITE_BIT,
          .dstAccessMask = VK_ACCESS_TRANSFER_READ_BIT } };
    VkRenderPassCreateInfo rp = { .sType = VK_STRUCTURE_TYPE_RENDER_PASS_CREATE_INFO, .attachmentCount = 1, .pAttachments = &att,
        .subpassCount = 1, .pSubpasses = &sub, .dependencyCount = 2, .pDependencies = deps };
    CHECK(vkCreateRenderPass(device, &rp, NULL, &renderpass));
    VkFramebufferCreateInfo fb = { .sType = VK_STRUCTURE_TYPE_FRAMEBUFFER_CREATE_INFO, .renderPass = renderpass,
        .attachmentCount = 1, .pAttachments = &view, .width = n, .height = n, .layers = 1 };
    CHECK(vkCreateFramebuffer(device, &fb, NULL, &framebuffer));
    VkPushConstantRange range = { VK_SHADER_STAGE_FRAGMENT_BIT, 0, 4 };
    VkPipelineLayoutCreateInfo li = { .sType = VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO,
        .pushConstantRangeCount = 1, .pPushConstantRanges = &range };
    CHECK(vkCreatePipelineLayout(device, &li, NULL, &layout));
    VkShaderModule vert = shader("fullscreen.vert"), frag = shader("solid.frag");
    VkPipelineShaderStageCreateInfo stages[2] = {
        { .sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO, .stage = VK_SHADER_STAGE_VERTEX_BIT, .module = vert, .pName = "main" },
        { .sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO, .stage = VK_SHADER_STAGE_FRAGMENT_BIT, .module = frag, .pName = "main" } };
    VkPipelineVertexInputStateCreateInfo vertex = { .sType = VK_STRUCTURE_TYPE_PIPELINE_VERTEX_INPUT_STATE_CREATE_INFO };
    VkPipelineInputAssemblyStateCreateInfo assembly = { .sType = VK_STRUCTURE_TYPE_PIPELINE_INPUT_ASSEMBLY_STATE_CREATE_INFO,
        .topology = VK_PRIMITIVE_TOPOLOGY_TRIANGLE_LIST };
    VkViewport vp = {0,0,(float)n,(float)n,0,1}; VkRect2D rect = {{0,0},{(uint32_t)n,(uint32_t)n}};
    VkPipelineViewportStateCreateInfo viewport = { .sType = VK_STRUCTURE_TYPE_PIPELINE_VIEWPORT_STATE_CREATE_INFO,
        .viewportCount = 1, .pViewports = &vp, .scissorCount = 1, .pScissors = &rect };
    VkPipelineRasterizationStateCreateInfo rast = { .sType = VK_STRUCTURE_TYPE_PIPELINE_RASTERIZATION_STATE_CREATE_INFO,
        .polygonMode = VK_POLYGON_MODE_FILL, .cullMode = VK_CULL_MODE_NONE, .frontFace = VK_FRONT_FACE_COUNTER_CLOCKWISE, .lineWidth = 1 };
    VkPipelineMultisampleStateCreateInfo ms = { .sType = VK_STRUCTURE_TYPE_PIPELINE_MULTISAMPLE_STATE_CREATE_INFO,
        .rasterizationSamples = VK_SAMPLE_COUNT_1_BIT };
    VkPipelineColorBlendAttachmentState ba = { .colorWriteMask = VK_COLOR_COMPONENT_R_BIT };
    VkPipelineColorBlendStateCreateInfo blend = { .sType = VK_STRUCTURE_TYPE_PIPELINE_COLOR_BLEND_STATE_CREATE_INFO,
        .attachmentCount = 1, .pAttachments = &ba };
    VkDynamicState states[] = {VK_DYNAMIC_STATE_SCISSOR};
    VkPipelineDynamicStateCreateInfo dyn = { .sType = VK_STRUCTURE_TYPE_PIPELINE_DYNAMIC_STATE_CREATE_INFO,
        .dynamicStateCount = 1, .pDynamicStates = states };
    VkGraphicsPipelineCreateInfo gi = { .sType = VK_STRUCTURE_TYPE_GRAPHICS_PIPELINE_CREATE_INFO,
        .stageCount = 2, .pStages = stages, .pVertexInputState = &vertex, .pInputAssemblyState = &assembly,
        .pViewportState = &viewport, .pRasterizationState = &rast, .pMultisampleState = &ms,
        .pColorBlendState = &blend, .pDynamicState = &dyn, .layout = layout, .renderPass = renderpass, .subpass = 0 };
    CHECK(vkCreateGraphicsPipelines(device, VK_NULL_HANDLE, 1, &gi, NULL, &pipeline));
    vkDestroyShaderModule(device, vert, NULL); vkDestroyShaderModule(device, frag, NULL);
}
static uint32_t color(int k) { return 0x10203040u + (uint32_t)k * 0x01010101u; }
static void record(void) {
    VkCommandBufferBeginInfo begin = { .sType = VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO };
    CHECK(vkBeginCommandBuffer(cmd, &begin));
    if (queries) {
        vkCmdResetQueryPool(cmd, queries, 0, 2);
        vkCmdWriteTimestamp(cmd, VK_PIPELINE_STAGE_TOP_OF_PIPE_BIT, queries, 0);
    }
    if (!raster) {
        uint32_t dim = (uint32_t)n;
        vkCmdBindPipeline(cmd, VK_PIPELINE_BIND_POINT_COMPUTE, pipeline);
        vkCmdBindDescriptorSets(cmd, VK_PIPELINE_BIND_POINT_COMPUTE, layout, 0, 1, &set, 0, NULL);
        vkCmdPushConstants(cmd, layout, VK_SHADER_STAGE_COMPUTE_BIT, 0, 4, &dim);
        if (scene || fractal) vkCmdDispatch(cmd, (dim+7)/8, (dim+7)/8, 1);
        else vkCmdDispatch(cmd, (dim-2+15)/16, (dim-2+15)/16, 1);
    } else {
        VkClearValue clear = { .color.uint32 = {0,0,0,0} };
        VkRenderPassBeginInfo rp = { .sType = VK_STRUCTURE_TYPE_RENDER_PASS_BEGIN_INFO, .renderPass = renderpass,
            .framebuffer = framebuffer, .renderArea = {{0,0},{(uint32_t)n,(uint32_t)n}}, .clearValueCount = 1, .pClearValues = &clear };
        vkCmdBeginRenderPass(cmd, &rp, VK_SUBPASS_CONTENTS_INLINE);
        vkCmdBindPipeline(cmd, VK_PIPELINE_BIND_POINT_GRAPHICS, pipeline);
        for (int k = 0; k < 8; ++k) {
            VkRect2D rect = {{0,0},{(uint32_t)n,(uint32_t)n}};
            if (k) { rect.offset.x = (k*13)%(n/2); rect.offset.y = (k*7)%(n/2);
                rect.extent.width = n/2; rect.extent.height = n/2; }
            uint32_t c = color(k);
            vkCmdSetScissor(cmd, 0, 1, &rect);
            vkCmdPushConstants(cmd, layout, VK_SHADER_STAGE_FRAGMENT_BIT, 0, 4, &c);
            vkCmdDraw(cmd, 3, 1, 0, 0);
        }
        vkCmdEndRenderPass(cmd);
        VkBufferImageCopy copy = { .imageSubresource = {VK_IMAGE_ASPECT_COLOR_BIT,0,0,1}, .imageExtent = {(uint32_t)n,(uint32_t)n,1} };
        vkCmdCopyImageToBuffer(cmd, image, VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL, output.buffer, 1, &copy);
    }
    if (queries) vkCmdWriteTimestamp(cmd, VK_PIPELINE_STAGE_BOTTOM_OF_PIPE_BIT, queries, 1);
    VkMemoryBarrier barrier = { .sType = VK_STRUCTURE_TYPE_MEMORY_BARRIER,
        .srcAccessMask = raster ? VK_ACCESS_TRANSFER_WRITE_BIT : VK_ACCESS_SHADER_WRITE_BIT, .dstAccessMask = VK_ACCESS_HOST_READ_BIT };
    vkCmdPipelineBarrier(cmd, raster ? VK_PIPELINE_STAGE_TRANSFER_BIT : VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT,
        VK_PIPELINE_STAGE_HOST_BIT, 0, 1, &barrier, 0, NULL, 0, NULL);
    CHECK(vkEndCommandBuffer(cmd));
}
static void submit(int measure) {
    CHECK(vkResetFences(device, 1, &fence));
    VkSubmitInfo si = { .sType = VK_STRUCTURE_TYPE_SUBMIT_INFO, .commandBufferCount = 1, .pCommandBuffers = &cmd };
    CHECK(vkQueueSubmit(queue, 1, &si, fence));
    CHECK(vkWaitForFences(device, 1, &fence, VK_TRUE, UINT64_MAX));
    if (measure && queries) {
        uint64_t q[2]; CHECK(vkGetQueryPoolResults(device, queries, 0, 2, sizeof(q), q, sizeof(uint64_t), VK_QUERY_RESULT_64_BIT | VK_QUERY_RESULT_WAIT_BIT));
        uint64_t diff = q[1] - q[0];
        if (timestamp_bits < 64) diff &= (UINT64_C(1) << timestamp_bits) - 1;
        device_ticks += diff;
    }
    if (measure) ++measured_steps;
}
static uint64_t verify(void) {
    if (scene || fractal) {
        const char *expected = getenv("DENSIA_VK_REFERENCE_HASH");
        if (!expected || strlen(expected) != 16) fail("scene reference hash missing");
        char *end = NULL;
        uint64_t want = strtoull(expected, &end, 16);
        if (*end) fail("invalid scene reference hash");
        uint32_t *pixels = output.map;
        uint64_t h = UINT64_C(14695981039346656037);
        for (int i = 0; i < n*n; ++i) {
            for (int b = 0; b < 4; ++b) {
                h ^= (pixels[i] >> (8*b)) & 255u;
                h *= UINT64_C(1099511628211);
            }
        }
        if (h != want) {
            fprintf(stderr, "scene checksum mismatch: got %016" PRIx64 " expected %016" PRIx64 "\n", h, want);
            exit(2);
        }
        return h;
    }
    uint32_t *out = output.map; int m = raster ? n : n-2;
    uint64_t h = UINT64_C(14695981039346656037);
    for (int y = 0; y < m; ++y) for (int x = 0; x < m; ++x) {
        uint32_t expected;
        if (!raster) {
            uint32_t sum = 0;
            for (int dy = 0; dy < 3; ++dy) for (int dx = 0; dx < 3; ++dx) sum += pixel(x+dx,y+dy);
            expected = sum/9;
        } else {
            expected = color(0);
            for (int k = 1; k < 8; ++k) {
                int ox = (k*13)%(n/2), oy = (k*7)%(n/2);
                if (x >= ox && x < ox+n/2 && y >= oy && y < oy+n/2) expected = color(k);
            }
        }
        uint32_t actual = out[y*m+x];
        if (actual != expected) {
            fprintf(stderr, "vkbench mismatch at %d,%d: got %u expected %u\n", x, y, actual, expected); exit(2);
        }
        for (int b = 0; b < 4; ++b) { h ^= (actual >> (8*b)) & 255u; h *= UINT64_C(1099511628211); }
    }
    return h;
}
static void scene_preview(void) {
    const char *path = getenv("DENSIA_VK_PREVIEW");
    if ((!scene && !fractal) || !path) return;
    FILE *f = fopen(path, "wb");
    if (!f) fail("cannot open scene preview");
    if (fprintf(f, "P6\n%d %d\n255\n", n, n) < 0) fail("cannot write scene preview");
    const uint32_t *pixels = output.map;
    for (int i = 0; i < n*n; ++i) {
        unsigned char rgb[3] = {pixels[i] & 255u, (pixels[i] >> 8) & 255u, (pixels[i] >> 16) & 255u};
        if (fwrite(rgb, 1, 3, f) != 3) fail("cannot write scene preview");
    }
    if (fclose(f)) fail("cannot close scene preview");
}
static const char *loader_path(void) {
    Dl_info info;
    return dladdr((void *)vkCreateInstance, &info) && info.dli_fname ? info.dli_fname : "unknown";
}
static void json_string(const char *s) {
    putchar('"');
    for (; *s; ++s) {
        unsigned char c = (unsigned char)*s;
        if (c == '"' || c == '\\') { putchar('\\'); putchar(c); }
        else if (c < 32) printf("\\u%04x", c);
        else putchar(c);
    }
    putchar('"');
}
int vkbench_init(void) {
    if (device) fail("already initialized");
    uint64_t t = now_ns();
    n = number("DENSIA_VK_SIZE", 128, 8, 2048);
    iterations = number("DENSIA_VK_ITERATIONS", 5, 1, 10000);
    const char *w = getenv("DENSIA_VK_WORKLOAD"); if (!w) w = "box";
    if (strcmp(w, "box") && strcmp(w, "raster") && strcmp(w, "scene") && strcmp(w, "fractal")) fail("invalid workload");
    raster = !strcmp(w, "raster");
    scene = !strcmp(w, "scene");
    fractal = !strcmp(w, "fractal");
    select_device();
    if (raster) raster_setup(); else compute_setup();
    record(); setup_ns = now_ns()-t;
    submit(0); submit(0); verify();
    return 0;
}
int vkbench_count(void) { return iterations; }
int vkbench_begin(void) { if (!device || active) fail("invalid begin"); active = 1; start = now_ns(); return 0; }
int vkbench_step(void) { if (!active) fail("step outside measurement"); submit(1); return 0; }
int vkbench_finish(void) {
    if (!active || measured_steps != iterations) fail("incorrect step count");
    uint64_t elapsed = now_ns()-start; active = 0; checksum = verify();
    scene_preview();
    printf("{\"workload\":\"%s\",\"size\":%d,\"iterations\":%d,\"warmup\":2,\"setup_ns\":%" PRIu64
        ",\"host_ns\":%" PRIu64 ",\"device_ns\":", scene ? "scene" : fractal ? "fractal" : raster ? "raster" : "box", n, iterations, setup_ns, elapsed);
    if (queries) printf("%.3f", (double)device_ticks * props.limits.timestampPeriod); else printf("null");
    printf(",\"checksum\":\"%016" PRIx64 "\",\"device\":", checksum); json_string(props.deviceName);
    printf(",\"loader\":"); json_string(loader_path());
    printf(",\"driver\":"); json_string(driver.driverName);
    printf(",\"driver_info\":"); json_string(driver.driverInfo);
    printf(",\"device_type\":%u,\"vendor_id\":%u,\"device_id\":%u,\"api_version\":%u,\"driver_version\":%u,\"timestamp_bits\":%u}\n",
        props.deviceType, props.vendorID, props.deviceID, props.apiVersion, props.driverVersion, timestamp_bits);
    fflush(stdout);
    vkDestroyPipeline(device, pipeline, NULL); vkDestroyPipelineLayout(device, layout, NULL);
    if (set_pool) vkDestroyDescriptorPool(device, set_pool, NULL);
    if (set_layout) vkDestroyDescriptorSetLayout(device, set_layout, NULL);
    if (framebuffer) vkDestroyFramebuffer(device, framebuffer, NULL);
    if (renderpass) vkDestroyRenderPass(device, renderpass, NULL);
    if (view) vkDestroyImageView(device, view, NULL);
    if (image) vkDestroyImage(device, image, NULL);
    if (image_memory) vkFreeMemory(device, image_memory, NULL);
    buffer_destroy(input); buffer_destroy(output);
    if (queries) vkDestroyQueryPool(device, queries, NULL);
    vkDestroyFence(device, fence, NULL); vkDestroyCommandPool(device, pool, NULL);
    vkDestroyDevice(device, NULL); vkDestroyInstance(instance, NULL);
    return 0;
}

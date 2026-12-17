// VMA 3.3.0 implementation and allocator initialization for the Odin binding.
#define VMA_IMPLEMENTATION
#define VMA_STATIC_VULKAN_FUNCTIONS 0
#define VMA_DYNAMIC_VULKAN_FUNCTIONS 1
#include "vk_mem_alloc.h"

// Keep the conditional VmaVulkanFunctions layout on the C++ side.
extern "C" VkResult odin_vma_create_allocator(
    VkInstance instance, VkPhysicalDevice physical_device, VkDevice device,
    PFN_vkGetInstanceProcAddr get_instance_proc, PFN_vkGetDeviceProcAddr get_device_proc,
    uint32_t api_version, VmaAllocator* allocator)
{
    VmaVulkanFunctions functions{};
    functions.vkGetInstanceProcAddr = get_instance_proc;
    functions.vkGetDeviceProcAddr = get_device_proc;
    VmaAllocatorCreateInfo info{};
    info.instance = instance;
    info.physicalDevice = physical_device;
    info.device = device;
    info.vulkanApiVersion = api_version;
    info.pVulkanFunctions = &functions;
    return vmaCreateAllocator(&info, allocator);
}

static_assert(sizeof(VmaAllocationCreateInfo) == 48, "Update the Odin allocation create info layout");
static_assert(offsetof(VmaAllocationCreateInfo, pool) == 24, "Unexpected VMA ABI");
static_assert(offsetof(VmaAllocationCreateInfo, priority) == 40, "Unexpected VMA ABI");

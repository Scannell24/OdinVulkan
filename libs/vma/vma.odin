package vma

import vk "vendor:vulkan"

// Small binding for the VMA 3.3.0 API used by example 27.
Allocator :: distinct rawptr
Allocation :: distinct rawptr

Memory_Usage :: enum i32 {
	UNKNOWN = 0,
	AUTO = 7,
	AUTO_PREFER_DEVICE = 8,
	AUTO_PREFER_HOST = 9,
}

HOST_ACCESS_SEQUENTIAL_WRITE :: u32(0x00000400)

// ABI equivalent of VmaAllocationCreateInfo in vk_mem_alloc.h.
Allocation_Create_Info :: struct {
	flags:            u32,
	usage:            Memory_Usage,
	required_flags:   vk.MemoryPropertyFlags,
	preferred_flags:  vk.MemoryPropertyFlags,
	memory_type_bits: u32,
	pool:             rawptr,
	user_data:        rawptr,
	priority:         f32,
}

#assert(size_of(Allocation_Create_Info) == 48)
#assert(offset_of(Allocation_Create_Info, pool) == 24)
#assert(offset_of(Allocation_Create_Info, priority) == 40)

when ODIN_OS == .Windows && ODIN_ARCH == .amd64 {
	foreign import vma_lib "bin/vma.lib"
} else {
	#panic("Build libs/vma for this platform and add its foreign import before using example 27")
}

@(default_calling_convention = "c")
foreign vma_lib {
	@(link_name = "odin_vma_create_allocator")
	CreateAllocator :: proc(instance: vk.Instance, physical_device: vk.PhysicalDevice, device: vk.Device, get_instance_proc, get_device_proc: rawptr, api_version: u32, allocator: ^Allocator) -> vk.Result ---
	@(link_name = "vmaDestroyAllocator")
	DestroyAllocator :: proc(allocator: Allocator) ---
	@(link_name = "vmaCreateBuffer")
	CreateBuffer :: proc(allocator: Allocator, buffer_info: ^vk.BufferCreateInfo, allocation_info: ^Allocation_Create_Info, buffer: ^vk.Buffer, allocation: ^Allocation, result_info: rawptr) -> vk.Result ---
	@(link_name = "vmaDestroyBuffer")
	DestroyBuffer :: proc(allocator: Allocator, buffer: vk.Buffer, allocation: Allocation) ---
	@(link_name = "vmaCreateImage")
	CreateImage :: proc(allocator: Allocator, image_info: ^vk.ImageCreateInfo, allocation_info: ^Allocation_Create_Info, image: ^vk.Image, allocation: ^Allocation, result_info: rawptr) -> vk.Result ---
	@(link_name = "vmaDestroyImage")
	DestroyImage :: proc(allocator: Allocator, image: vk.Image, allocation: Allocation) ---
	@(link_name = "vmaMapMemory")
	MapMemory :: proc(allocator: Allocator, allocation: Allocation, data: ^rawptr) -> vk.Result ---
	@(link_name = "vmaUnmapMemory")
	UnmapMemory :: proc(allocator: Allocator, allocation: Allocation) ---
	@(link_name = "vmaFlushAllocation")
	FlushAllocation :: proc(allocator: Allocator, allocation: Allocation, offset, size: vk.DeviceSize) -> vk.Result ---
}

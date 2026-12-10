find_package(Vulkan REQUIRED)
target_link_libraries(evergreen PRIVATE Vulkan::Vulkan)
if(WIN32)
  target_compile_definitions(evergreen PRIVATE VK_USE_PLATFORM_WIN32_KHR)
endif()
file(GLOB_RECURSE VULKAN_SOURCES CONFIGURE_DEPENDS
  "${CMAKE_CURRENT_SOURCE_DIR}/src/rendering/backends/vulkan/*.cpp")
target_sources(evergreen PRIVATE ${VULKAN_SOURCES})
# Cached for shader targets in this project and consuming applications.
find_program(EVERGREEN_GLSLC NAMES glslc
  HINTS "$ENV{VULKAN_SDK}/Bin" "$ENV{VULKAN_SDK}/bin")

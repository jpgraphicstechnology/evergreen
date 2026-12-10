cmake_minimum_required(VERSION 3.21)
project(evergreen VERSION 0.1.0 LANGUAGES CXX)

set(EVERGREEN_GRAPHICS_API "Vulkan" CACHE STRING "Graphics backend")
set_property(CACHE EVERGREEN_GRAPHICS_API PROPERTY STRINGS Vulkan)
if(NOT EVERGREEN_GRAPHICS_API STREQUAL "Vulkan")
  message(FATAL_ERROR "Unsupported EVERGREEN_GRAPHICS_API '${EVERGREEN_GRAPHICS_API}'. Supported: Vulkan")
endif()

file(GLOB_RECURSE EVERGREEN_SOURCES CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/src/*.cpp")
list(FILTER EVERGREEN_SOURCES EXCLUDE REGEX "/rendering/backends/")
# Temporary build-only translation unit while the new library has no sources.
if(NOT EVERGREEN_SOURCES)
  file(WRITE "${CMAKE_CURRENT_BINARY_DIR}/empty.cpp" "// Empty library scaffold.\n")
  list(APPEND EVERGREEN_SOURCES "${CMAKE_CURRENT_BINARY_DIR}/empty.cpp")
endif()
add_library(evergreen STATIC ${EVERGREEN_SOURCES})
add_library(evergreen::evergreen ALIAS evergreen)
target_compile_features(evergreen PUBLIC cxx_std_17)
set_target_properties(evergreen PROPERTIES CXX_EXTENSIONS OFF DEBUG_POSTFIX d)
include(GNUInstallDirs)
target_include_directories(evergreen PUBLIC
  "$<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>"
  "$<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>"
  PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}/src")

find_package(Threads REQUIRED)
find_package(spdlog CONFIG REQUIRED)
target_link_libraries(evergreen PRIVATE Threads::Threads spdlog::spdlog)
target_compile_definitions(evergreen PRIVATE
  $<$<CONFIG:Debug>:SPDLOG_ACTIVE_LEVEL=SPDLOG_LEVEL_DEBUG>
  $<$<NOT:$<CONFIG:Debug>>:SPDLOG_ACTIVE_LEVEL=SPDLOG_LEVEL_INFO>)
include("${CMAKE_CURRENT_SOURCE_DIR}/cmake/SDL.cmake")
include("${CMAKE_CURRENT_SOURCE_DIR}/cmake/backends/Vulkan.cmake")
include("${CMAKE_CURRENT_SOURCE_DIR}/cmake/Shaders.cmake")
evergreen_add_shaders(evergreen_shaders "${CMAKE_CURRENT_SOURCE_DIR}/shaders/src"
  "${CMAKE_CURRENT_BINARY_DIR}/shaders/output")
if(CMAKE_SOURCE_DIR STREQUAL PROJECT_SOURCE_DIR)
  add_custom_target(shaders DEPENDS evergreen_shaders)
endif()
message(STATUS "EVERGREEN_GRAPHICS_API = ${EVERGREEN_GRAPHICS_API}")

include(CMakePackageConfigHelpers)

install(TARGETS evergreen EXPORT evergreenTargets
  ARCHIVE DESTINATION "${CMAKE_INSTALL_LIBDIR}")
install(DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/include/"
  DESTINATION "${CMAKE_INSTALL_INCLUDEDIR}")
install(EXPORT evergreenTargets
  NAMESPACE evergreen::
  DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/evergreen")
configure_package_config_file(
  "${CMAKE_CURRENT_SOURCE_DIR}/cmake/evergreenConfig.cmake.in"
  "${CMAKE_CURRENT_BINARY_DIR}/evergreenConfig.cmake"
  INSTALL_DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/evergreen")
write_basic_package_version_file(
  "${CMAKE_CURRENT_BINARY_DIR}/evergreenConfigVersion.cmake"
  VERSION "${PROJECT_VERSION}" COMPATIBILITY SameMinorVersion)
install(FILES
  "${CMAKE_CURRENT_BINARY_DIR}/evergreenConfig.cmake"
  "${CMAKE_CURRENT_BINARY_DIR}/evergreenConfigVersion.cmake"
  "${CMAKE_CURRENT_SOURCE_DIR}/cmake/Shaders.cmake"
  DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/evergreen")



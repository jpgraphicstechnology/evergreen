# Shader targets remain independent of library/executable builds.
function(evergreen_add_shaders target source_dir output_dir)
  file(GLOB_RECURSE shader_sources CONFIGURE_DEPENDS
    "${source_dir}/*.vert" "${source_dir}/*.frag" "${source_dir}/*.comp"
    "${source_dir}/*.geom" "${source_dir}/*.tesc" "${source_dir}/*.tese")
  # Conservatively rebuild shaders when any shared include changes.
  file(GLOB_RECURSE shader_includes CONFIGURE_DEPENDS
    "${source_dir}/*.glsl" "${source_dir}/*.h" "${source_dir}/*.inc")
  if(shader_sources)
    find_program(EVERGREEN_GLSLC NAMES glslc
      HINTS "$ENV{VULKAN_SDK}/Bin" "$ENV{VULKAN_SDK}/bin")
  endif()
  if(shader_sources AND NOT EVERGREEN_GLSLC)
    message(FATAL_ERROR "glslc is required for ${target}. Install the Vulkan SDK or set EVERGREEN_GLSLC.")
  endif()
  set(outputs)
  foreach(shader IN LISTS shader_sources)
    file(RELATIVE_PATH relative "${source_dir}" "${shader}")
    set(output "${output_dir}/${relative}.spv")
    get_filename_component(output_parent "${output}" DIRECTORY)
    add_custom_command(OUTPUT "${output}"
      COMMAND "${CMAKE_COMMAND}" -E make_directory "${output_parent}"
      COMMAND "${EVERGREEN_GLSLC}" "-I${source_dir}" "${shader}" -o "${output}"
      DEPENDS "${shader}" ${shader_includes}
      COMMENT "Compiling ${relative}"
      VERBATIM)
    list(APPEND outputs "${output}")
  endforeach()
  add_custom_target(${target} DEPENDS ${outputs})
endfunction()


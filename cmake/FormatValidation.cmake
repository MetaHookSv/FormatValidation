include_guard(GLOBAL)

# format_validation_add_component(<name> <source_root> [DIRECTORIES <directory>...])
# DIRECTORIES lists the repository-relative directories to scan instead of src, include and tests.
function(format_validation_add_component name source_root)
    cmake_parse_arguments(PARSE_ARGV 2 arg "" "" "DIRECTORIES")
    if(arg_UNPARSED_ARGUMENTS)
        message(FATAL_ERROR "format_validation_add_component: unknown arguments: ${arg_UNPARSED_ARGUMENTS}")
    endif()
    if(TARGET "${name}-format-check")
        return()
    endif()
    string(REPLACE ";" "," directories "${arg_DIRECTORIES}")
    get_filename_component(tool_root "${CMAKE_CURRENT_FUNCTION_LIST_DIR}/.." ABSOLUTE)
    get_filename_component(source_root "${source_root}" ABSOLUTE)
    if(NOT EXISTS "${source_root}/CMakeLists.txt")
        message(FATAL_ERROR "FormatValidation component is missing: ${source_root}")
    endif()
    configure_file("${tool_root}/.clang-format" "${source_root}/.clang-format" COPYONLY)
    foreach(mode check fix)
        if(mode STREQUAL "check")
            set(target_name "${name}-format-check")
        else()
            set(target_name "${name}-format")
        endif()
        add_custom_target("${target_name}"
            COMMAND "${CMAKE_COMMAND}"
                "-DFORMAT_VALIDATION_REPOSITORY_ROOT=${source_root}"
                "-DFORMAT_VALIDATION_MODE=${mode}"
                "-DFORMAT_VALIDATION_DIRECTORIES=${directories}"
                "-DFORMAT_VALIDATION_CLANG_FORMAT_EXECUTABLE=${FORMAT_VALIDATION_CLANG_FORMAT_EXECUTABLE}"
                -P "${tool_root}/cmake/RunFormatValidation.cmake"
            COMMENT "clang-format ${mode}: ${name}"
            VERBATIM)
        set_target_properties("${target_name}" PROPERTIES FOLDER "FormatValidation")
    endforeach()
    if(CMAKE_SOURCE_DIR STREQUAL source_root)
        add_custom_target(format-check)
        add_dependencies(format-check "${name}-format-check")
        add_custom_target(format)
        add_dependencies(format "${name}-format")
    endif()
endfunction()

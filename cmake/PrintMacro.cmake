
macro(print_list list message)
    list(REMOVE_DUPLICATES ${list})

    message(STATUS "${message}:")
    foreach(item IN LISTS ${list})
        message(STATUS "    ${item}")
    endforeach()
endmacro()

macro(print_includes)
    get_directory_property(all_includes INCLUDE_DIRECTORIES)
    set(norm_includes "")
    foreach(dir IN LISTS all_includes)
        get_filename_component(abs_dir "${dir}" REALPATH)
        list(APPEND norm_includes "${abs_dir}")
    endforeach()
    print_list(norm_includes "Include dirs")
endmacro()

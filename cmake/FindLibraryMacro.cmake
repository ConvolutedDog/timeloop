macro(find_library_with_header _name _header _lib)
    # Parse optional argument (REQUIRED)
    set(_required TRUE)
    if(${ARGC} GREATER 3)
        if(${ARGV3} STREQUAL "REQUIRED")
            set(_required TRUE)
        else()
            message(FATAL_ERROR "Invalid argument ${ARGV3} passed to find_library_with_header")
        endif()
    endif()

    # Set variables for finding
    string(TOUPPER ${_name} _NAME_UPPER)
    set(_find_quietly_var ${_NAME_UPPER}_FIND_QUIETLY)
    set(_find_required_var ${_NAME_UPPER}_FIND_REQUIRED)

    if(NOT DEFINED ${_find_quietly_var})
        set(${_find_quietly_var} FALSE)
    endif()
    set(${_find_required_var} ${_required})

    # Find the header path
    find_path(${_NAME_UPPER}_INCLUDE_DIR ${_header}
        /usr/include
        /usr/local/include
        PATH_SUFFIXES ${_name}
    )

    # Find the library path
    find_library(${_NAME_UPPER}_LIBRARY NAMES ${_lib}
        /usr/lib
        /usr/lib64
        /usr/local/lib
    )

    # Check if found
    if(${_NAME_UPPER}_INCLUDE_DIR AND ${_NAME_UPPER}_LIBRARY)
        set(${_NAME_UPPER}_FOUND TRUE)
    else()
        set(${_NAME_UPPER}_FOUND FALSE)
    endif()

    # Process result
    if(${_NAME_UPPER}_FOUND)
        if(NOT ${${_find_quietly_var}})
            message(STATUS "Found ${_name}:")
            message(STATUS "    ${_NAME_UPPER}_LIBRARY: ${${_NAME_UPPER}_LIBRARY}")
            message(STATUS "    ${_NAME_UPPER}_INCLUDE_DIR: ${${_NAME_UPPER}_INCLUDE_DIR}")
        endif()

        # Mark cached variables as advanced
        mark_as_advanced(${_NAME_UPPER}_INCLUDE_DIR ${_NAME_UPPER}_LIBRARY)

        # Set import target
        if(NOT TARGET ${_name}::${_name})
            add_library(${_name}::${_name} UNKNOWN IMPORTED)
            set_target_properties(${_name}::${_name} PROPERTIES
                IMPORTED_LOCATION "${${_NAME_UPPER}_LIBRARY}"
                INTERFACE_INCLUDE_DIRECTORIES "${${_NAME_UPPER}_INCLUDE_DIR}"
            )
        endif()
    else()
        if(${${_find_required_var}})
            if(NOT ${_NAME_UPPER}_INCLUDE_DIR)
                message(FATAL_ERROR "Could not find ${_name} header file (${_header})!")
            endif()
            if(NOT ${_NAME_UPPER}_LIBRARY)
                message(FATAL_ERROR "Could not find ${_name} library file (${_lib})!")
            endif()
        elseif(NOT ${${_find_quietly_var}})
            message(STATUS "${_name} NOT found")
        endif()
    endif()
endmacro()

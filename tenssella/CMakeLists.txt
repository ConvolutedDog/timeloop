# CMakeLists.txt (tenssella)

cmake_minimum_required(VERSION 3.10)
project(Tenssella CXX)

# --- 1. Define Build Options ---
option(DISABLE_EMU_MT "Disable multi-threaded emulation" OFF)
option(ENABLE_EMU_DEBUG "Enable debug messages in emulation code" ON)

# --- 2. Set Build Output Directory ---
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR})

# --- 3. Basic Include Directories ---
include_directories(
    ${CMAKE_CURRENT_SOURCE_DIR}
)

# --- 4. Compiler Flags and Definitions ---

# Set C++ standard
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# Base compiler flags
set(COMMON_CXX_FLAGS
    -Wall
    -Wextra
    -Wunused-parameter
    -fmax-errors=1
    -std=c++17
    -g
)

# CPP Definitions (CPPDEFINES)
add_compile_definitions(
    $<$<BOOL:${DISABLE_EMU_MT}>:DISABLE_MT>
    $<$<BOOL:${ENABLE_EMU_DEBUG}>:EMU_DEBUG>
)

# --- 5. Handle Environment Variables for Library Paths ---

set(LIBS_TO_CHECK BARVINOK NTL)

foreach(lib ${LIBS_TO_CHECK})
    if(DEFINED ENV{${lib}PATH})
        set(${lib}_PATH $ENV{${lib}PATH})
        message(STATUS "Found ${lib}PATH: ${${lib}_PATH}")

        # Add include directory
        include_directories(${${lib}_PATH}/include)

        # Add library directory
        link_directories(${${lib}_PATH}/lib)
    else()
        message(STATUS "${lib}PATH environment variable not set, using system paths")
    endif()
endforeach()

# --- 6. Dependency Management ---

# Find required libraries
find_library(ISL_LIB isl REQUIRED)
find_library(BARVINOK_LIB barvinok REQUIRED)
find_library(NTL_LIB ntl REQUIRED)
find_package(Threads REQUIRED) # pthread
find_library(POLYLIBGMP_LIB polylibgmp REQUIRED)

# Check for stdc++fs library (Note: may not be needed with gcc 9+)
set(CMAKE_REQUIRED_LIBRARIES "stdc++fs")
check_library_exists(stdc++fs "" "" HAVE_STDCXXFS)
if(HAVE_STDCXXFS)
    find_library(STDCXXFS_LIB stdc++fs)
    if(STDCXXFS_LIB)
        message(STATUS "Found stdc++fs library: ${STDCXXFS_LIB}")
    endif()
else()
    message(STATUS "stdc++fs library not found or not needed (gcc 9+)")
endif()

# Combined dependency list
set(BASE_LIBS
    ${ISL_LIB}
    ${BARVINOK_LIB}
    ${NTL_LIB}
    Threads::Threads # pthread
    ${POLYLIBGMP_LIB}
)

if(STDCXXFS_LIB)
    list(APPEND BASE_LIBS ${STDCXXFS_LIB})
endif()

# --- 7. Collect Source Files ---

# Collect .cpp files in current directory
file(GLOB CURRENT_CPP_SOURCES
    "${CMAKE_CURRENT_SOURCE_DIR}/*.cpp"
)

# Collect .cpp files in tutorial directory
file(GLOB TUTORIAL_CPP_SOURCES
    "${CMAKE_CURRENT_SOURCE_DIR}/tutorial/*.cpp"
)

# Combine all sources
set(ALL_SOURCES
    ${CURRENT_CPP_SOURCES}
    ${TUTORIAL_CPP_SOURCES}
)

# Print source files for verification
message(STATUS "Source files to compile:")
foreach(src_file ${ALL_SOURCES})
    # Get relative path for cleaner output
    file(RELATIVE_PATH rel_path ${CMAKE_CURRENT_SOURCE_DIR} ${src_file})
    message(STATUS "  ${rel_path}")
endforeach()

# Check if we found any source files
list(LENGTH ALL_SOURCES NUM_SOURCES)
if(NUM_SOURCES EQUAL 0)
    message(FATAL_ERROR "No .cpp source files found in ${CMAKE_CURRENT_SOURCE_DIR} or tutorial/")
endif()

# --- 8. Create Executable ---

# Add executable
add_executable(tenssella ${ALL_SOURCES})

# Apply compiler flags
target_compile_options(tenssella PRIVATE ${COMMON_CXX_FLAGS})

# Link libraries
target_link_libraries(tenssella PRIVATE ${BASE_LIBS})

# Set C++ standard on target
set_target_properties(tenssella PROPERTIES
    CXX_STANDARD 17
    CXX_STANDARD_REQUIRED ON
)

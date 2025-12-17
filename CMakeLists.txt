# CMakeLists.txt (timeloop)

cmake_minimum_required(VERSION 3.10)
project(Timeloop CXX)

# --- 1. Define Build Options ---
option(LINK_STATIC "Use static linking (default is dynamic)" OFF)
option(USE_ACCELERGY "Build Timeloop with Accelergy (default is to use pat/src)" OFF)
option(DEBUG_BUILD "Debug build (default is off)" OFF)
option(WITH_ISL "Build with ISL support (default is false)" OFF)
option(USE_CLANG "Build using clang" OFF)

# Add CMake modules
set(CMAKE_MODULE_PATH ${CMAKE_SOURCE_DIR}/cmake ${CMAKE_MODULE_PATH})
message(STATUS "Using CMake modules from ${CMAKE_MODULE_PATH}")

# Enable compile commands (default is on)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# On macOS, defaults to use clang.
if(APPLE)
    if(NOT DEFINED USE_CLANG)
        set(USE_CLANG ON CACHE BOOL "Build using clang" FORCE)
    endif()
endif()

# Set the compiler
if(USE_CLANG)
    set(CMAKE_C_COMPILER "clang")
    set(CMAKE_CXX_COMPILER "clang++")
    message(STATUS "Building with clang instead of gcc.")
else()
    find_program(GCC_AR gcc-ar)
    find_program(GCC_RANLIB gcc-ranlib)

    if(GCC_AR AND GCC_RANLIB)
        set(CMAKE_AR ${GCC_AR})
        set(CMAKE_RANLIB ${GCC_RANLIB})
        message(STATUS "Using GCC toolchain: AR=${GCC_AR}, RANLIB=${GCC_RANLIB}")
    else()
        message(
            WARNING
            "gcc-ar or gcc-ranlib not found, using default. CMake handles "
            "this implicitly via CMAKE_AR and CMAKE_RANLIB variables if needed, "
            "but often not necessary if the correct compiler is used. "
            "We will rely on default GCC behavior unless specified otherwise."
        )
    endif()
endif()

# --- 2. Set Build Type ---
if(DEBUG_BUILD)
    set(CMAKE_BUILD_TYPE "Debug" CACHE STRING "Choose the type of build." FORCE)
else()
    set(CMAKE_BUILD_TYPE "Release" CACHE STRING "Choose the type of build." FORCE)
endif()

# --- 3. Setup BUILD_BASE_DIR definition ---
set(BUILD_BASE_DIR ${CMAKE_SOURCE_DIR} CACHE INTERNAL "Base build directory")

# --- 4. Add Subdirectories ---
add_subdirectory(src)
add_subdirectory(tests)

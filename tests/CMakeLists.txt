# CMakeLists.txt (timeloop/tests)

set(CMAKE_CXX_STANDARD 17)

set(TARGET_INSTALL_DIR ${BUILD_BASE_DIR}/tests)
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${TARGET_INSTALL_DIR})

include_directories(${BUILD_BASE_DIR}/tests)
add_executable(c++_to_python c++_to_python.cpp)

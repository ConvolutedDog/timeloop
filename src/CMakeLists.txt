# CMakeLists.txt (timeloop/src)

# --- 1. Compiler Flags and Definitions ---

# Set the build output directory
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${BUILD_BASE_DIR}/bin)
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY ${BUILD_BASE_DIR}/lib)

# Basic Include Directories (CPPPATH)
include_directories(
    ${BUILD_BASE_DIR}/include
)

message(STATUS "BUILD_BASE_DIR: ${BUILD_BASE_DIR}")

# CPP Definitions (CPPDEFINES)
add_compile_definitions(
    BUILD_BASE_DIR=\"${BUILD_BASE_DIR}\"
    $<$<BOOL:${USE_ACCELERGY}>:USE_ACCELERGY>
    $<$<BOOL:${APPLE}>:BOOST_LOG_DYN_LINK>
)

# Set base compiler flags (CCFLAGS)
set(COMMON_CXX_FLAGS
    -fPIC
    # -Werror
    -Wall
    -Wextra
    -std=c++17
    -pthread
)

# Debug Flags
if(DEBUG_BUILD)
    list(APPEND COMMON_CXX_FLAGS -g -O0)
else()
    list(APPEND COMMON_CXX_FLAGS -g -O3 -flto)
endif()

# Error Limit Flags
if(USE_CLANG)
    list(APPEND COMMON_CXX_FLAGS -ferror-limit=1)
else()
    list(APPEND COMMON_CXX_FLAGS -fmax-errors=1)
endif()

# Linker Flags (LINKFLAGS)
add_link_options(
    -std=c++17
    -pthread
)

if(NOT APPLE)
    add_link_options(
        -static-libgcc
        -static-libstdc++
    )
endif()

if(LINK_STATIC)
    message(STATUS "Using static linking.")
    add_link_options(
        -Wl,--whole-archive
        -static
        -lpthread
        -Wl,--no-whole-archive
    )
else()
    message(STATUS "Using dynamic linking.")
endif()

# --- 2. Dependency Management (Finding and Linking Libraries) ---

# Find Library Macro
include(${CMAKE_MODULE_PATH}/FindLibraryMacro.cmake)

# Required Libraries
find_library_with_header(CONFIGPLUSPLUS libconfig.h++ config++ REQUIRED)
find_library_with_header(YAMLCPP yaml-cpp yaml-cpp REQUIRED)
find_library_with_header(NCURSES ncurses.h ncurses REQUIRED)

# Barvinok, ISL, NTL, GMP/Polylib: These are often custom-built and need
# custom search logic. For simplicity, we assume they are installed in
# standard locations or can be found by find_library_with_header.

find_library_with_header(BARVINOK barvinok barvinok REQUIRED)
find_library_with_header(ISL isl isl REQUIRED)
find_library_with_header(NTL NTL ntl REQUIRED)
find_library_with_header(POLYLIB polylib polylibgmp REQUIRED)
find_library_with_header(GMP gmp.h gmp REQUIRED)
find_library_with_header(PTHREAD pthread.h pthread REQUIRED)

# Boost Libraries
if(NOT APPLE)
    find_package(Boost REQUIRED COMPONENTS iostreams serialization thread)
else()
    find_package(Boost REQUIRED COMPONENTS iostreams serialization thread-mt)
endif()

# Combined dependency list for the libraries
set(BASE_CORE_LIBS
    ${CONFIGPLUSPLUS_LIBRARY}
    ${YAMLCPP_LIBRARY}
    ${NCURSES_LIBRARY}
    ${BARVINOK_LIBRARY}
    ${ISL_LIBRARY}
    ${NTL_LIBRARY}
    ${POLYLIB_LIBRARY}
    ${GMP_LIBRARY}
    ${PTHREAD_LIBRARY}
    Boost::iostreams
    Boost::serialization
)

include_directories(
    ${CONFIGPLUSPLUS_INCLUDE_DIR}
    ${YAMLCPP_INCLUDE_DIR}
    ${NCURSES_INCLUDE_DIR}
    ${BARVINOK_INCLUDE_DIR}
    ${ISL_INCLUDE_DIR}
    ${NTL_INCLUDE_DIR}
    ${POLYLIB_INCLUDE_DIR}
    ${GMP_INCLUDE_DIR}
    ${PTHREAD_INCLUDE_DIR}
    ${Boost_INCLUDE_DIR}
)

if(APPLE)
    # Boost::thread-mt is needed for Apple
    list(APPEND BASE_CORE_LIBS Boost::thread-mt)
else()
    # tinfo is the sublibrary of ncurses, so we don't need to include its
    # header directory, because it is already included in ncurses.
    find_library(TINFO_LIBRARY tinfo REQUIRED)
    list(APPEND BASE_CORE_LIBS ${TINFO_LIBRARY})
    # Boost::thread is needed for non-Apple systems
    list(APPEND BASE_CORE_LIBS Boost::thread)
endif()

if(LINK_STATIC)
    find_library(TINFO_LIBRARY tinfo REQUIRED)
    list(APPEND BASE_CORE_LIBS ${TINFO_LIBRARY})
    find_library_with_header(GPM gpm.h gpm REQUIRED)
    list(APPEND BASE_CORE_LIBS ${GPM_LIBRARY})
    include_directories(${GPM_INCLUDE_DIR})
endif()

include(${CMAKE_MODULE_PATH}/PrintMacro.cmake)
print_includes()

# --- 3. Application Source Groups ---

set(COMMON_SOURCES
    einsum-graph/einsum-graph.cpp
    isl-wrapper/ctx-manager.cpp
    isl-wrapper/isl-functions.cpp
    loop-analysis/aahr-carve.cpp
    loop-analysis/coordinate-space-tile-info.cpp
    loop-analysis/isl-analysis/isl-nest-analysis.cpp
    loop-analysis/isl-analysis/isl-to-legacy-adaptor.cpp
    loop-analysis/loop-state.cpp
    loop-analysis/mapping-to-isl/fused-mapping-to-isl.cpp
    loop-analysis/mapping-to-isl/mapping-to-isl.cpp
    loop-analysis/mapping-to-isl/tiling.cpp
    loop-analysis/isl-ir/ir.cpp
    loop-analysis/isl-ir/input-output.cpp
    loop-analysis/tiling.cpp
    loop-analysis/tiling-tile-info.cpp
    loop-analysis/point.cpp
    loop-analysis/point-set-aahr.cpp
    loop-analysis/point-set-multi-aahr.cpp
    loop-analysis/nest-analysis-tile-info.cpp
    loop-analysis/nest-analysis.cpp
    loop-analysis/spatial-analysis.cpp
    loop-analysis/temporal-analysis.cpp
    sparse-analysis/state.cpp
    sparse-analysis/sparse-analysis.cpp
    sparse-analysis/compute-gs-analyzer.cpp
    sparse-analysis/storage-gs-analyzer.cpp
    sparse-analysis/representation-analyzer.cpp
    sparse-analysis/storage-optimization-combiner.cpp
    loop-analysis/operation-type.cpp
    pat/pat.cpp
    mapping/loop.cpp
    mapping/nest.cpp
    mapping/spacetime.cpp
    mapping/fused-mapping/dfs.cpp
    mapping/fused-mapping/fused-mapping.cpp
    mapping/fused-mapping/mapping-path.cpp
    mapping/fused-mapping/parser.cpp
    model/model-base.cpp
    model/engine.cpp
    model/level.cpp
    model/arithmetic.cpp
    model/buffer.cpp
    model/topology.cpp
    model/network.cpp
    model/network-factory.cpp
    model/network-legacy.cpp
    model/network-reduction-tree.cpp
    model/network-simple-multicast.cpp
    model/sparse-optimization-info.cpp
    model/sparse-optimization-parser.cpp
    model/util.cpp
    layout/layout.cpp
    util/banner.cpp
    util/args.cpp
    util/numeric.cpp
    util/map2d.cpp
    util/accelergy_interface.cpp
    workload/shape-models/problem-shape.cpp
    workload/fused-workload.cpp
    workload/fused-workload-dependency-analyzer.cpp
    workload/workload.cpp
    workload/shape-models/operation-space.cpp
    workload/density-models/density-distribution.cpp
    workload/density-models/density-distribution-factory.cpp
    workload/density-models/fixed-structured-distribution.cpp
    workload/density-models/hypergeometric-distribution.cpp
    workload/density-models/banded-distribution.cpp
    workload/format-models/metadata-format.cpp
    workload/format-models/metadata-format-factory.cpp
    workload/format-models/run-length-encoding.cpp
    workload/format-models/uncompressed-offset-pair.cpp
    workload/format-models/coordinate-payload.cpp
    workload/format-models/uncompressed-bitmask.cpp
    workload/format-models/bitmask.cpp
    compound-config/compound-config.cpp
    compound-config/hyphens-to-underscores.cpp
)

if(WITH_ISL)
    list(APPEND COMMON_SOURCES "loop-analysis/point-set-isl.cpp")
endif()

set(MODELLIB_SOURCES
    ${COMMON_SOURCES}
    data/cnn/cnn-layers.cpp
    data/cnn/cnn-densities.cpp
    mapping/mapping.cpp
    mapping/parser.cpp
    mapping/arch-properties.cpp
    mapping/constraints.cpp
    applications/model/model.cpp
)
set(MAPSPACE_SOURCES
    mapspaces/mapspace-base.cpp
    mapspaces/mapspace-factory.cpp
    mapspaces/subspaces.cpp
    mapspaces/uber.cpp
    mapspaces/ruby.cpp
)
set(SEARCH_SOURCES
    search/search-factory.cpp
    search/exhaustive.cpp
    search/hybrid.cpp
    search/linear-pruned.cpp
    search/random-pruned.cpp
    search/random.cpp
)
set(MAPPER_APPLICATION_SOURCES
    applications/mapper/mapper.cpp
    applications/mapper/mapper-thread.cpp
)
set(LOOPTREE_APPLICATION_SOURCES
    applications/looptree-model/model.cpp
)

# Combine for mapperlib
set(MAPPERLIB_SOURCES
    ${MODELLIB_SOURCES}
    ${MAPSPACE_SOURCES}
    ${SEARCH_SOURCES}
    ${MAPPER_APPLICATION_SOURCES}
    ${LOOPTREE_APPLICATION_SOURCES}
)

# Check for pat directory (mimicking scons error check)
if(NOT EXISTS "${CMAKE_SOURCE_DIR}/src/pat")
    message(FATAL_ERROR "ERROR: 'src/pat' not found. Please ensure 'pat-public/src/pat' is copied/linked to 'src/pat'.")
endif()

# --- 4. Library Targets (timeloop-model and timeloop-mapper) ---

if(LINK_STATIC)
    set(LIB_TYPE STATIC)
    set(TIMELOOP_MODEL_NAME "timeloop-model-static")
    set(TIMELOOP_MAPPER_NAME "timeloop-mapper-static")
else()
    set(LIB_TYPE SHARED)
    set(TIMELOOP_MODEL_NAME "timeloop-model-shared")
    set(TIMELOOP_MAPPER_NAME "timeloop-mapper-shared")
endif()

# Timeloop-Model Library
add_library(${TIMELOOP_MODEL_NAME} ${LIB_TYPE} ${MODELLIB_SOURCES})
target_compile_options(${TIMELOOP_MODEL_NAME} PRIVATE ${COMMON_CXX_FLAGS})
target_link_libraries(${TIMELOOP_MODEL_NAME} PUBLIC ${BASE_CORE_LIBS})

# Timeloop-Mapper Library
add_library(${TIMELOOP_MAPPER_NAME} ${LIB_TYPE} ${MAPPERLIB_SOURCES})
target_compile_options(${TIMELOOP_MAPPER_NAME} PRIVATE ${COMMON_CXX_FLAGS})
target_link_libraries(${TIMELOOP_MAPPER_NAME} PUBLIC ${BASE_CORE_LIBS})

# Set output names
set_target_properties(${TIMELOOP_MODEL_NAME} PROPERTIES OUTPUT_NAME timeloop-model)
set_target_properties(${TIMELOOP_MAPPER_NAME} PROPERTIES OUTPUT_NAME timeloop-mapper)

# Install libraries
install(TARGETS ${TIMELOOP_MODEL_NAME} DESTINATION ${BUILD_BASE_DIR}/lib)
install(TARGETS ${TIMELOOP_MAPPER_NAME} DESTINATION ${BUILD_BASE_DIR}/lib)

if(LINK_STATIC)
    set(CORE_LIBS
        ${TIMELOOP_MAPPER_NAME}
        ${BASE_CORE_LIBS}
    )
else()
    set(CORE_LIBS
        ${BASE_CORE_LIBS}
        ${TIMELOOP_MAPPER_NAME}
    )
endif()

print_list(CORE_LIBS "Libs to link")

# --- 5. Executable Targets ---

set(METRICS_SOURCES
    applications/metrics/metrics.cpp
    applications/metrics/main.cpp
)
set(MODEL_SOURCES
    applications/model/model.cpp
    applications/model/main.cpp
)
set(MAPPER_SOURCES
    applications/mapper/main.cpp
)
set(SIMPLE_MAPPER_SOURCES
    applications/simple-mapper/simple-mapper.cpp
    applications/simple-mapper/main.cpp
)
set(DESIGN_SPACE_SOURCES
    applications/mapper/mapper.cpp
    applications/mapper/mapper-thread.cpp
    applications/design-space/arch.cpp
    applications/design-space/problem.cpp
    applications/design-space/design-space.cpp
    applications/design-space/main.cpp
)
set(LOOPTREE_SOURCES
    applications/looptree-model/model.cpp
    applications/looptree-model/main.cpp
)
set(EINSUMGRAPH_SOURCES
    applications/einsum-graph/main.cpp
)
set(COMPOUND_CONFIG_TEST_SOURCES
    unit-test/compound-config/test-compound-config.cpp
)
set(UNITTEST_SOURCES
    unit-test/test-main.cpp
    unit-test/test-simple-link-transfer.cpp
    unit-test/test-multicast.cpp
    unit-test/test-isl-functions.cpp
    unit-test/test-mapping-to-isl.cpp
    unit-test/test-temporal-reuse-analysis.cpp
)
set(APPLICATION_SOURCES
    applications/model/model.cpp
    applications/mapper/mapper.cpp
    applications/mapper/mapper-thread.cpp
)

# Helper function for executables
function(add_timeloop_executable target_name)
    cmake_parse_arguments(PARSE_ARGV 1 ARG "" "" "SOURCES;LIBS")

    if(NOT ARG_SOURCES)
        message(FATAL_ERROR "No sources specified for ${target_name}")
    endif()

    message(STATUS "Adding executable: ${target_name}")

    add_executable(${target_name} ${ARG_SOURCES})
    target_link_libraries(${target_name} PRIVATE ${CORE_LIBS} ${ARG_LIBS})
    target_compile_options(${target_name} PRIVATE ${COMMON_CXX_FLAGS})
    install(TARGETS ${target_name} DESTINATION ${BUILD_BASE_DIR}/bin)
endfunction()

add_timeloop_executable(timeloop-metrics SOURCES ${METRICS_SOURCES})
add_timeloop_executable(timeloop-model SOURCES ${MODEL_SOURCES})
add_timeloop_executable(timeloop-simple-mapper SOURCES ${SIMPLE_MAPPER_SOURCES})
add_timeloop_executable(timeloop-mapper SOURCES ${MAPPER_SOURCES})
add_timeloop_executable(timeloop-design-space SOURCES ${DESIGN_SPACE_SOURCES})
add_timeloop_executable(timeloop-tests SOURCES ${UNITTEST_SOURCES})
add_timeloop_executable(timeloop-config-test SOURCES ${COMPOUND_CONFIG_TEST_SOURCES})
add_timeloop_executable(looptree-model SOURCES ${LOOPTREE_SOURCES})
add_timeloop_executable(einsumgraph SOURCES ${EINSUMGRAPH_SOURCES})

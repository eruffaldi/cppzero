cmake_minimum_required(VERSION 3.28)
project(test1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# Build mode detection for wasm32-wasi toolchains (for example via wasi-sdk).
set(ZERO_IS_WASI OFF)
if(CMAKE_SYSTEM_NAME STREQUAL "WASI")
    set(ZERO_IS_WASI ON)
elseif(CMAKE_CXX_COMPILER_TARGET MATCHES "wasm32-wasi")
    set(ZERO_IS_WASI ON)
endif()

if(ZERO_IS_WASI)
    set(CMAKE_EXECUTABLE_SUFFIX ".wasm")
endif()

file(GLOB ZERO_MODULE_SOURCES CONFIGURE_DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/src/*.cppm"
)

if(NOT ZERO_MODULE_SOURCES)
    message(FATAL_ERROR "No module interface files found in src/*.cppm")
endif()

add_library(zero_core STATIC)
target_sources(zero_core
    PUBLIC
        FILE_SET CXX_MODULES FILES
            ${ZERO_MODULE_SOURCES}
)

add_executable(app src/main.cpp src/start.cpp)
target_link_libraries(app PRIVATE zero_core)

if(ZERO_IS_WASI)
    target_compile_definitions(zero_core PUBLIC ZERO_TARGET_WASI=1)
    target_compile_definitions(app PRIVATE ZERO_TARGET_WASI=1)
endif()

option(ZERO_FULLY_STATIC "Link the app fully static when possible" ON)
option(ZERO_NOSTDLIB "Link without libc/libstdc++ (uses custom _start)" ON)

option(ZERO_SMALL_PAGES "Use 4KB page alignment (smaller binary, requires 4KB-page kernel)" ON)

if(ZERO_FULLY_STATIC AND NOT ZERO_IS_WASI)
    if(ZERO_NOSTDLIB)
        target_link_options(app PRIVATE -nostdlib -static -Wl,--gc-sections)
    elseif(CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang")
        target_link_options(app PRIVATE -static -static-libgcc -static-libstdc++)
    endif()
    if(ZERO_SMALL_PAGES AND CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang")
        target_link_options(app PRIVATE -Wl,-z,max-page-size=4096)
    endif()
endif()

if(ZERO_IS_WASI)
    message(STATUS "Configuring test1 for WASI target (${CMAKE_CXX_COMPILER_TARGET})")
else()
    message(STATUS "Configuring test1 for native target (${CMAKE_SYSTEM_NAME})")
endif()

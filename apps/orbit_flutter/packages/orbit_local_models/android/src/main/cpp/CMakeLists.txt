cmake_minimum_required(VERSION 3.22)
project(orbit_local_models LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

# CPU only. Do not fetch or compile servers, GPU backends, demos or tools.
set(BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_COMMON OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_TESTS OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_TOOLS OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_SERVER OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_APP OFF CACHE BOOL "" FORCE)
set(LLAMA_OPENSSL OFF CACHE BOOL "" FORCE)
set(GGML_NATIVE OFF CACHE BOOL "" FORCE)
set(GGML_OPENMP OFF CACHE BOOL "" FORCE)
set(GGML_LLAMAFILE OFF CACHE BOOL "" FORCE)
set(GGML_CPU_REPACK OFF CACHE BOOL "" FORCE)
set(GGML_CCACHE OFF CACHE BOOL "" FORCE)
if(ANDROID)
    set(GGML_CPU_ARM_ARCH "armv8-a" CACHE STRING "" FORCE)
endif()

include(FetchContent)
if(POLICY CMP0135)
    cmake_policy(SET CMP0135 NEW)
endif()
FetchContent_Declare(llama_cpp
    URL https://codeload.github.com/ggml-org/llama.cpp/tar.gz/2d8a32502909ca065c41c4cf5f2fb1c427c047fc
    URL_HASH SHA256=7befec5f2a7fbd7fc69b69e4f80c9824a64cb760cd1b18aa0e1a6b1af53de7d8
)
FetchContent_MakeAvailable(llama_cpp)

add_library(orbit_local_core STATIC falcon_repack.cpp falcon_chat.cpp falcon_reply.cpp)
target_link_libraries(orbit_local_core PUBLIC llama)
target_compile_options(orbit_local_core PRIVATE -O2 -Wall -Wextra)

if(ANDROID)
    add_library(orbit_local_models SHARED bridge.cpp)
    target_link_libraries(orbit_local_models PRIVATE orbit_local_core)
    # Keep the statically linked C++ runtime private to this JNI library.
    target_link_options(orbit_local_models PRIVATE "-Wl,--exclude-libs,ALL")
elseif(ORBIT_NATIVE_TESTS)
    enable_testing()
    add_executable(orbit_local_models_test ../../../../native_test/falcon_test.cpp)
    target_include_directories(orbit_local_models_test PRIVATE .)
    target_link_libraries(orbit_local_models_test PRIVATE orbit_local_core)
    add_test(NAME falcon_conversion_and_generation COMMAND orbit_local_models_test)
endif()

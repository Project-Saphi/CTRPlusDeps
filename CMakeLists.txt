# Builds SDL3 (shared) and bgfx, bx and bimg (static, with the shaderc tool) from the sources in this repository and
# installs them into one prefix, configured as CTRPlus configures them when it builds them itself
# (CTRPlus's cmake/DeviceDependencies.cmake). FFmpeg is built by scripts/build-ffmpeg.sh.
cmake_minimum_required(VERSION 3.24)
# The MSVC runtime is chosen by the CMAKE_MSVC_RUNTIME_LIBRARY default: /MD, as CTRPlus uses.
cmake_policy(SET CMP0091 NEW)
set(CMAKE_POLICY_DEFAULT_CMP0091 NEW)
project(CTRPlusDeps C CXX)

# As CTRPlus compiles them.
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>DLL")
list(APPEND CMAKE_VS_GLOBALS "VcpkgEnabled=false")
# CTRPlus may link these static libraries into a position-independent executable, whatever its compiler's default.
set(CMAKE_POSITION_INDEPENDENT_CODE ON)
# One layout on every system: libraries and CMake packages in lib, not lib64.
set(CMAKE_INSTALL_LIBDIR lib CACHE PATH "")

# SDL3: the same choices as CTRPlus.
set(SDL_SHARED ON CACHE BOOL "" FORCE)
set(SDL_STATIC OFF CACHE BOOL "" FORCE)
set(SDL_TEST_LIBRARY OFF CACHE BOOL "" FORCE)
set(SDL_TESTS OFF CACHE BOOL "" FORCE)
set(SDL_EXAMPLES OFF CACHE BOOL "" FORCE)
set(SDL_AUDIO OFF CACHE BOOL "" FORCE)
set(SDL_RENDER ON CACHE BOOL "" FORCE)
set(SDL_GPU OFF CACHE BOOL "" FORCE)
set(SDL_CAMERA OFF CACHE BOOL "" FORCE)
set(SDL_DIALOG ON CACHE BOOL "" FORCE)
set(SDL_TRAY OFF CACHE BOOL "" FORCE)
set(SDL_INSTALL ON CACHE BOOL "" FORCE)
add_subdirectory(sdl)

# bgfx: the same choices as CTRPlus, and installed.
set(BGFX_DIR "${CMAKE_CURRENT_SOURCE_DIR}/bgfx/bgfx" CACHE STRING "" FORCE)
set(BX_DIR "${CMAKE_CURRENT_SOURCE_DIR}/bgfx/bx" CACHE STRING "" FORCE)
set(BIMG_DIR "${CMAKE_CURRENT_SOURCE_DIR}/bgfx/bimg" CACHE STRING "" FORCE)
set(BX_AMALGAMATED OFF CACHE BOOL "" FORCE)
set(BGFX_AMALGAMATED OFF CACHE BOOL "" FORCE)
set(BGFX_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
set(BGFX_BUILD_TESTS OFF CACHE BOOL "" FORCE)
set(BGFX_BUILD_TOOLS ON CACHE BOOL "" FORCE)
set(BGFX_BUILD_TOOLS_BIN2C OFF CACHE BOOL "" FORCE)
set(BGFX_BUILD_TOOLS_GEOMETRY OFF CACHE BOOL "" FORCE)
set(BGFX_BUILD_TOOLS_TEXTURE OFF CACHE BOOL "" FORCE)
set(BGFX_BUILD_TOOLS_SHADER ON CACHE BOOL "" FORCE)
set(BGFX_INSTALL ON CACHE BOOL "" FORCE)
set(BGFX_CUSTOM_TARGETS OFF CACHE BOOL "" FORCE)
add_subdirectory(bgfx/bgfx.cmake)

# Vulkan can need one descriptor set per draw; the game's full race grid exhausts the smaller default pool. A detailed
# added level can bring over 3,500 images, so the default 4,096 texture handles run out.
target_compile_definitions(bgfx PRIVATE
    BGFX_CONFIG_RENDERER_VULKAN_MAX_DESCRIPTOR_SETS_PER_FRAME=BGFX_CONFIG_MAX_DRAW_CALLS
    BGFX_CONFIG_MAX_TEXTURES=16384)

# shaderc's include files: bgfx_shader.sh is installed by bgfx.cmake; shaderlib.sh comes from bgfx's examples.
install(FILES "${BGFX_DIR}/examples/common/shaderlib.sh" DESTINATION include/bgfx)

# Licences, under the names CTRPlus gives them.
install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/sdl/LICENSE.txt" DESTINATION licenses RENAME SDL3.txt)
install(FILES "${BGFX_DIR}/LICENSE" DESTINATION licenses RENAME bgfx.txt)
install(FILES "${BX_DIR}/LICENSE" DESTINATION licenses RENAME bx.txt)
install(FILES "${BIMG_DIR}/LICENSE" DESTINATION licenses RENAME bimg.txt)
install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/bgfx/bgfx.cmake/LICENSE" DESTINATION licenses RENAME bgfx-cmake.txt)

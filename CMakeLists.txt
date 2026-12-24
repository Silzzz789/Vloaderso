cmake_minimum_required(VERSION 3.22.1)
project(VloaderMultiABI LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

option(USE_AML_SDK "Build with official AML SDK headers (mod/amlmod.h)" OFF)
set(AML_SDK_DIR "" CACHE PATH "Path to AML SDK root directory containing mod/amlmod.h")

option(ENABLE_GL_BACKEND "Link EGL and GLESv2 for GPU/shader compatibility detection" ON)

set(VLOADER_SOURCES
    src/vloader_entry.cpp
    # Tambahkan file source tambahan di sini jika kamu memiliki source asli / Dobby / ImGui:
    # src/vloader_ui.cpp
    # vendor/imgui/imgui.cpp
    # vendor/imgui/imgui_draw.cpp
    # vendor/imgui/imgui_tables.cpp
    # vendor/imgui/imgui_widgets.cpp
    # vendor/imgui/backends/imgui_impl_opengl3.cpp
)

add_library(Vloader SHARED ${VLOADER_SOURCES})

target_include_directories(Vloader PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src
)

if(USE_AML_SDK)
    if(NOT AML_SDK_DIR OR NOT EXISTS "${AML_SDK_DIR}/mod/amlmod.h")
        message(FATAL_ERROR "USE_AML_SDK=ON membutuhkan -DAML_SDK_DIR=/path/ke/aml_sdk yang berisi mod/amlmod.h")
    endif()
    target_include_directories(Vloader PRIVATE "${AML_SDK_DIR}")
    target_compile_definitions(Vloader PRIVATE VLOADER_USE_AML_SDK=1)
else()
    target_compile_definitions(Vloader PRIVATE VLOADER_USE_AML_SDK=0)
endif()

if(ANDROID_ABI STREQUAL "arm64-v8a")
    target_compile_definitions(Vloader PRIVATE
        VLOADER_ABI_NAME="arm64-v8a"
        VLOADER_BITS=64
        VLOADER_IS_64BIT=1
    )
elseif(ANDROID_ABI STREQUAL "armeabi-v7a")
    target_compile_definitions(Vloader PRIVATE
        VLOADER_ABI_NAME="armeabi-v7a"
        VLOADER_BITS=32
        VLOADER_IS_64BIT=0
    )
else()
    target_compile_definitions(Vloader PRIVATE
        VLOADER_ABI_NAME="${ANDROID_ABI}"
        VLOADER_BITS=0
        VLOADER_IS_64BIT=0
    )
endif()

# Wajib untuk Android 15+ (ELF 16 KB page alignment) dan kompatibilitas lintas merek HP
target_link_options(Vloader PRIVATE
    "-Wl,-z,max-page-size=16384"
    "-Wl,-z,common-page-size=16384"
    "-Wl,--gc-sections"
    "-Wl,--exclude-libs,ALL"
)

target_compile_options(Vloader PRIVATE
    -O2
    -Wall
    -Wextra
    -Wno-unused-parameter
    -Wno-format-security
    -ffunction-sections
    -fdata-sections
    -fno-exceptions
    -fno-rtti
    -fvisibility=hidden
)

# Pastikan simbol entrypoint plugin tetap diekspor
target_compile_definitions(Vloader PRIVATE VLOADER_EXPORT_API=1)

set(VLOADER_LIBS
    log
    dl
    m
    android
)

if(ENABLE_GL_BACKEND)
    target_compile_definitions(Vloader PRIVATE VLOADER_ENABLE_GL=1)
    list(APPEND VLOADER_LIBS EGL GLESv2)
else()
    target_compile_definitions(Vloader PRIVATE VLOADER_ENABLE_GL=0)
endif()

# Static STL mencegah konflik versi libc++_shared.so antar client/launcher GTA SA/SA-MP
target_link_libraries(Vloader PRIVATE ${VLOADER_LIBS})

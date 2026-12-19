cmake_minimum_required(VERSION 4.4)

project(KisoWindow
        DESCRIPTION "A window module for KISO framework."
        HOMEPAGE_URL https://github.com/TheMonHub/kiso-window
        LANGUAGES C
)

option(INSTALL "" OFF)

set(CMAKE_C_STANDARD 23)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS ON)

include(FetchContent)

set(GLFW_BUILD_DOCS OFF CACHE BOOL "" FORCE)
set(GLFW_BUILD_TESTS OFF CACHE BOOL "" FORCE)
set(GLFW_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
set(GLFW_INSTALL OFF CACHE BOOL "" FORCE)
if(DEFINED ENV{TERMUX_VERSION})
    set(HAVE_MEMFD_CREATE OFF CACHE BOOL "" FORCE)
    set(CMAKE_SYSTEM_NAME "Linux")
endif()

FetchContent_Declare(
        glfw
        GIT_REPOSITORY https://github.com/glfw/glfw.git
        GIT_TAG        3.4
)
FetchContent_MakeAvailable(glfw)

add_library(kiso-window-ffi MODULE
        src/kiso_window.c
        src/kiso_window.h
        _deps/stb_image.h
        _deps/tinyfiledialogs.c
        _deps/tinyfiledialogs.h
)

if(DEFINED ENV{TERMUX_VERSION})
    find_library(AndroidLibM
            NAMES m
            PATHS /system/lib
            REQUIRED
    )
    target_link_libraries(kiso-window-ffi PRIVATE "${AndroidLibM}")
endif()

target_link_libraries(kiso-window-ffi PRIVATE
        glfw
)

set_target_properties(kiso-window-ffi PROPERTIES
        PREFIX ""
)

if(WIN32)
    target_link_libraries(kiso-window-ffi PRIVATE comdlg32 ole32)
endif()

target_include_directories(kiso-window-ffi PRIVATE
        _deps
)

if(INSTALL)
    install(TARGETS kiso-window-ffi
            LIBRARY DESTINATION ${INST_LIBDIR}
            RUNTIME DESTINATION ${INST_LIBDIR}
    )

    install(DIRECTORY lua/
            DESTINATION ${INST_LUADIR}
    )
endif()
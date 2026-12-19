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

add_library(kiso-window-ffi MODULE
        src/kiso_window.c
        src/kiso_window.h
        _deps/stb_image.h
        _deps/tinyfiledialogs.c
        _deps/tinyfiledialogs.h
        _deps/glfw3.h
        src/glfw_loader.h
)

set_target_properties(kiso-window-ffi PROPERTIES
        PREFIX ""
)

if(DEFINED ENV{TERMUX_VERSION})
    find_library(AndroidLibM
            NAMES m
            PATHS /system/lib
            REQUIRED
    )
    target_link_libraries(kiso-window-ffi PRIVATE "${AndroidLibM}")
endif()

if(WIN32)
    target_link_libraries(kiso-window-ffi PRIVATE comdlg32 ole32)
endif()

if(APPLE)
    target_link_options(kiso-window-ffi PRIVATE "-undefined" "dynamic_lookup")
elseif(UNIX)
    target_link_options(kiso-window-ffi PRIVATE "-Wl,--allow-shlib-undefined")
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

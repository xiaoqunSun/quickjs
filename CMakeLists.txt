cmake_minimum_required(VERSION 3.16)
project(quickjs LANGUAGES C)

set(CMAKE_C_STANDARD 99)
set(CMAKE_C_STANDARD_REQUIRED ON)

set(QUICKJS_SOURCES
    quickjs.c
    quickjs-libc.c
    libregexp.c
    libunicode.c
    cutils.c
    dtoa.c
)

add_library(quickjs SHARED ${QUICKJS_SOURCES})
target_include_directories(quickjs PUBLIC ${CMAKE_CURRENT_SOURCE_DIR})

file(READ ${CMAKE_CURRENT_SOURCE_DIR}/VERSION QJS_VERSION)
string(STRIP "${QJS_VERSION}" QJS_VERSION)

target_compile_definitions(quickjs
    PRIVATE JS_SHARED_LIBRARY JS_BUILD_DLL CONFIG_VERSION="${QJS_VERSION}"
    PUBLIC JS_SHARED_LIBRARY
)

if(MSVC)
    target_compile_definitions(quickjs PRIVATE _CRT_SECURE_NO_WARNINGS NOMINMAX)
    target_compile_options(quickjs PRIVATE /W3)
    target_compile_options(quickjs PRIVATE $<$<CONFIG:Release>:/O2>)
endif()

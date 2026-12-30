# Copyright (C) 2026 Tony Acero
# This file is part of Scid (Shane's Chess Information Database).
# Licensed under the GNU General Public License v2+.

cmake_minimum_required(VERSION 3.15)
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  project(scid-web LANGUAGES CXX)
endif()
set(CMAKE_CXX_STANDARD 20 CACHE STRING "")
set(CMAKE_CXX_EXTENSIONS OFF)


if(NOT TARGET polyglot)
  file(GLOB POLYGLOT_SRC ${CMAKE_CURRENT_SOURCE_DIR}/../src/polyglot/*.cpp)
  add_library(polyglot STATIC ${POLYGLOT_SRC})
endif()

# Prefer system-installed packages (distro/offline friendly) before FetchContent.
find_package(httplib QUIET)
find_package(nlohmann_json QUIET)

# Some distributions (Arch) package cpp-httplib as the bare header, with no
# CMake package. It is header-only, so the header is all that is needed; it
# adds HTTPS or compression only when told to with CPPHTTPLIB_* defines.
if(NOT TARGET httplib::httplib)
  # find_path does not search again once SCID_WEB_HTTPLIB_INCLUDE_DIR is in
  # the cache, so a cpp-httplib removed after an earlier configure (for
  # example by a system upgrade) would leave the build pointing at a header
  # that is gone, failing with "httplib.h: No such file or directory". Drop
  # the cached path when the header is missing so it is searched again, and
  # fetched if it is still not found.
  if(SCID_WEB_HTTPLIB_INCLUDE_DIR
     AND NOT EXISTS "${SCID_WEB_HTTPLIB_INCLUDE_DIR}/httplib.h")
    unset(SCID_WEB_HTTPLIB_INCLUDE_DIR CACHE)
  endif()
  find_path(SCID_WEB_HTTPLIB_INCLUDE_DIR httplib.h)
  if(SCID_WEB_HTTPLIB_INCLUDE_DIR)
    add_library(httplib::httplib INTERFACE IMPORTED)
    set_target_properties(httplib::httplib PROPERTIES
      INTERFACE_INCLUDE_DIRECTORIES "${SCID_WEB_HTTPLIB_INCLUDE_DIR}")
    message(STATUS "scid-web: using cpp-httplib header in ${SCID_WEB_HTTPLIB_INCLUDE_DIR}")
  endif()
endif()

if(NOT TARGET httplib::httplib OR NOT TARGET nlohmann_json::nlohmann_json)
  include(FetchContent)

  if(NOT TARGET httplib::httplib)
    FetchContent_Declare(
      httplib
      GIT_REPOSITORY https://github.com/yhirose/cpp-httplib.git
      GIT_TAG        v0.18.3
      GIT_SHALLOW    TRUE
    )
    set(HTTPLIB_INSTALL OFF CACHE BOOL "" FORCE)
    set(HTTPLIB_TEST OFF CACHE BOOL "" FORCE)
    # scid-web serves plain HTTP on localhost: keep OpenSSL and Brotli (and
    # what they pull in) out of the binary, so the packages that ship it gain
    # no hidden runtime dependencies. zlib stays, for gzip responses.
    set(HTTPLIB_USE_OPENSSL_IF_AVAILABLE OFF CACHE BOOL "" FORCE)
    set(HTTPLIB_USE_BROTLI_IF_AVAILABLE OFF CACHE BOOL "" FORCE)
    FetchContent_MakeAvailable(httplib)
  endif()

  if(NOT TARGET nlohmann_json::nlohmann_json)
    FetchContent_Declare(
      nlohmann_json
      GIT_REPOSITORY https://github.com/nlohmann/json.git
      GIT_TAG        v3.11.3
      GIT_SHALLOW    TRUE
    )
    set(JSON_BuildTests OFF CACHE BOOL "" FORCE)
    set(JSON_Install OFF CACHE BOOL "" FORCE)
    FetchContent_MakeAvailable(nlohmann_json)
  endif()
endif()

find_package(Threads REQUIRED)

# Tcl-free SCID C++20 core library
set(SCID_CORE_SRC
  ${CMAKE_CURRENT_SOURCE_DIR}/../src/cb2_annotations.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../src/cb2_format.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../src/cb2_index.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../src/cb2_moves.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../src/cb2_writer.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../src/cbh_annotations.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../src/cbh_format.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../src/cbh_moves.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../src/codec_cb2.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../src/codec_scid4.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../src/epdbook.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../src/scidbase.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../src/sortcache.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../src/stored.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../src/game.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../src/position.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../src/textbuf.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../src/misc.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../src/searchboard.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../src/searchindex.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../src/pbook.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../src/filter.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../src/matsig.cpp
  ${CMAKE_CURRENT_SOURCE_DIR}/../src/spellchk.cpp
)

add_library(scid_core STATIC ${SCID_CORE_SRC})
target_include_directories(scid_core PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/../src)
target_link_libraries(scid_core PUBLIC polyglot Threads::Threads)

# Shared backend library (linked by both scid-web binary and unit tests)
set(SCID_WEB_LIB_SRC
  src/config.cpp
  src/game_json.cpp
  src/base_manager.cpp
  src/book_manager.cpp
  src/uci_manager.cpp
  src/engine_process.cpp
  src/security.cpp
  src/routes.cpp
)

add_library(scid_web_lib STATIC ${SCID_WEB_LIB_SRC})
target_include_directories(scid_web_lib PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/src)
if(NOT MSVC)
  # cpp-httplib and nlohmann_json require C++ exceptions even if top-level passes -fno-exceptions
  target_compile_options(scid_web_lib PUBLIC -fexceptions)
endif()
if(MSVC)
  # cpp-httplib targets the Windows 10 API set, and its header outgrows
  # MSVC's default object-file section limit. /utf-8: read the sources as the
  # UTF-8 they are. NOGDI: wingdi.h defines ERROR, a constant in src/error.h,
  # and nothing here draws.
  target_compile_definitions(scid_web_lib PUBLIC
    _WIN32_WINNT=0x0A00 NOMINMAX WIN32_LEAN_AND_MEAN NOGDI)
  target_compile_options(scid_web_lib PUBLIC /bigobj /utf-8 /EHsc)
endif()
target_link_libraries(scid_web_lib PUBLIC
  scid_core
  httplib::httplib
  nlohmann_json::nlohmann_json
  Threads::Threads
)
if(DEFINED CPACK_PACKAGE_VERSION AND NOT "${CPACK_PACKAGE_VERSION}" STREQUAL "")
  set(_SCID_WEB_VER "${CPACK_PACKAGE_VERSION}")
else()
  set(_SCID_WEB_VER "0.1.0")
endif()
target_compile_definitions(scid_web_lib PUBLIC SCID_WEB_VERSION="${_SCID_WEB_VER}")

if(MSVC)
  # The manifest makes the process code page UTF-8 (see the file).
  add_executable(scid-web src/main.cpp scid-web.manifest)
else()
  add_executable(scid-web src/main.cpp)
endif()
target_link_libraries(scid-web PRIVATE scid_web_lib)
set_target_properties(scid-web PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}")

install(TARGETS scid-web DESTINATION bin)

# The React bundle (built with `npm ci && npm run build` in web/) goes to
# share/scid/web, where scid-web looks for it when --static-dir is left out.
# scid.eco and books/ are installed by the top-level CMakeLists.txt.
set(SCID_WEB_DIST_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../web/dist" CACHE PATH
    "Built web frontend to install with scid-web")
if(NOT EXISTS "${SCID_WEB_DIST_DIR}/index.html")
  message(WARNING "scid-web: no built frontend at ${SCID_WEB_DIST_DIR}; "
                  "run `npm ci && npm run build` in web/ before installing, "
                  "or the installed scid-web will serve no web page.")
endif()
install(DIRECTORY "${SCID_WEB_DIST_DIR}/" DESTINATION share/scid/web OPTIONAL)

if(GTEST)
  # Built on its own from web_server/, googletest comes from the checked-out
  # ./googletest when there is one, else from GitHub (the top-level build adds
  # it through gtest/).
  if(NOT TARGET gtest_main)
    set(gtest_force_shared_crt ON CACHE BOOL "Always use msvcrt.dll")
    set(INSTALL_GTEST OFF CACHE BOOL "" FORCE)
    if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/../googletest/CMakeLists.txt")
      add_subdirectory(${CMAKE_CURRENT_SOURCE_DIR}/../googletest
                       ${CMAKE_CURRENT_BINARY_DIR}/googletest-build EXCLUDE_FROM_ALL)
    else()
      include(FetchContent)
      FetchContent_Declare(
        googletest
        GIT_REPOSITORY https://github.com/google/googletest.git
        GIT_TAG        v1.15.2
        GIT_SHALLOW    TRUE
      )
      FetchContent_MakeAvailable(googletest)
    endif()
  endif()
  # The stand-in UCI engine the engine tests start.
  add_executable(fake_uci_engine tests/fake_uci_engine.cpp)
  # The database file tests of gtest/ run here too: CI runs scid_tests only on
  # Linux, and src/filemap.h has its own code for Windows.
  add_executable(scid_web_tests tests/test_web_backend.cpp
    ../gtest/test_filemap.cpp ../gtest/test_scidbase.cpp)
  target_link_libraries(scid_web_tests PRIVATE scid_web_lib gtest_main)
  add_dependencies(scid_web_tests fake_uci_engine)
  target_compile_definitions(scid_web_tests PRIVATE
    SCID_REPO_DIR="${CMAKE_CURRENT_SOURCE_DIR}/.."
    SCID_FAKE_UCI_ENGINE="$<TARGET_FILE:fake_uci_engine>"
  )
  set_target_properties(scid_web_tests PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}")
  include(GoogleTest)
  gtest_discover_tests(scid_web_tests)
endif()

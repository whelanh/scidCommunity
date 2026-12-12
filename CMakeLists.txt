# Copyright (C) 2016-2017  Fulvio Benini
# This file is part of Scid (Shane's Chess Information Database).
#
# Scid is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation.
#
# Scid is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with Scid. If not, see <http://www.gnu.org/licenses/>.

cmake_minimum_required(VERSION 3.15)
project(scid)
if(NOT CPACK_PACKAGE_VERSION)
  if(DEFINED ENV{SCIDCOMMUNITY_VERSION} AND NOT "$ENV{SCIDCOMMUNITY_VERSION}" STREQUAL "")
    set(CPACK_PACKAGE_VERSION $ENV{SCIDCOMMUNITY_VERSION})
  else()
    # Try to get the version from git
    find_package(Git QUIET)
    if(GIT_FOUND)
      execute_process(
        COMMAND ${GIT_EXECUTABLE} describe --tags --always --dirty
        WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
        RESULT_VARIABLE GIT_RESULT
        OUTPUT_VARIABLE GIT_VERSION
        OUTPUT_STRIP_TRAILING_WHITESPACE
      )
      if(GIT_RESULT EQUAL 0)
        # Remove 'v' prefix if present
        if(GIT_VERSION MATCHES "^v")
          string(SUBSTRING ${GIT_VERSION} 1 -1 GIT_VERSION)
        endif()
        # A clone without release tags prints a bare commit hash, which is
        # not a version: fall through to the fallbacks below.
        if(GIT_VERSION MATCHES "^[0-9]+\\.[0-9]+")
          set(CPACK_PACKAGE_VERSION ${GIT_VERSION})
        endif()
      endif()
    endif()

    # If git didn't work, try to extract version from GIT_ARCHIVE_VERSION
    # (populated by git's export-subst in GitHub source archives)
    if(NOT CPACK_PACKAGE_VERSION)
      if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/GIT_ARCHIVE_VERSION")
        file(READ "${CMAKE_CURRENT_SOURCE_DIR}/GIT_ARCHIVE_VERSION" _ARCHIVE_REF_NAMES)
        string(STRIP "${_ARCHIVE_REF_NAMES}" _ARCHIVE_REF_NAMES)
        # Match "tag: vX.Y.Z" in the ref names
        if(_ARCHIVE_REF_NAMES MATCHES "tag: v([0-9]+\\.[0-9]+(\\.[0-9]+)?)")
          set(CPACK_PACKAGE_VERSION "${CMAKE_MATCH_1}")
        endif()
      endif()
    endif()

    if(NOT CPACK_PACKAGE_VERSION)
      set(CPACK_PACKAGE_VERSION 5.1.0)
    endif()
  endif()
endif()
set(
  CPACK_PACKAGE_DESCRIPTION_SUMMARY
  "chess database application with play and training functionality"
)
set(CPACK_DEBIAN_PACKAGE_DEPENDS "tk8.6 (>= 8.6.0), libtcl8.6 (>= 8.6.0), libtk8.6 (>= 8.6.0), curl")
set(CPACK_DEBIAN_PACKAGE_SHLIBDEPS ON)
include(CPack)

# Pass version and build date to C++ code as compile-time definitions
# This allows the Help/About dialog to show dynamic version and date information
# Get build date from git commit date (works better with reproducible builds like Flatpak)
if(GIT_FOUND)
  execute_process(
    COMMAND ${GIT_EXECUTABLE} log -1 --format=%cd --date=format:%b\ %d\ %Y
    WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
    RESULT_VARIABLE GIT_DATE_RESULT
    OUTPUT_VARIABLE SCID_BUILD_DATE
    OUTPUT_STRIP_TRAILING_WHITESPACE
  )
  if(NOT GIT_DATE_RESULT EQUAL 0)
    string(TIMESTAMP SCID_BUILD_DATE "%b %d %Y")
  endif()
else()
  string(TIMESTAMP SCID_BUILD_DATE "%b %d %Y")
endif()
add_compile_definitions(
  SCID_VERSION_STRING="${CPACK_PACKAGE_VERSION}"
  SCID_BUILD_DATE="${SCID_BUILD_DATE}"
)


set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_CXX_STANDARD 20 CACHE STRING "")
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CXX_FLAGS)
  set(CMAKE_BUILD_TYPE "Release")
endif()

if(MSVC)
  add_definitions(/D_CRT_SECURE_NO_WARNINGS /D_SCL_SECURE_NO_WARNINGS)
  # To run/debug using Visual Studio set "scid" as startup project and add:
  # Command Arguments: ../tcl/start.tcl
  # Environment:       PATH=C:\tcl\bin
endif()

find_package(Threads)
find_package(TCL)
# libcurl: the cloud-eval fetch. Optional: when it is missing the Windows build
# falls back to WinHTTP and the others to the curl pipe, so an existing build
# keeps working without the new dependency.
find_package(CURL)

# polyglot
file(GLOB POLYGLOT_SRC src/polyglot/*.cpp)
add_library(polyglot ${POLYGLOT_SRC})

# The CTG converter reports errors with exceptions (all caught inside
# ctg2obr()). The release builds pass -fno-exceptions via CMAKE_CXX_FLAGS, so
# re-enable exceptions for this one source file; GCC uses the last flag.
if(NOT MSVC)
  set_source_files_properties(src/polyglot/ctg2obr.cpp PROPERTIES COMPILE_OPTIONS "-fexceptions")
endif()

# scidCommunity
# CONFIGURE_DEPENDS: a new source file must be picked up by the next build, not
# by a manual re-configure (cmake --build only re-runs the glob when this list
# is allowed to notice that it changed).
file(GLOB SCID_SRC CONFIGURE_DEPENDS src/*.h src/*.cpp)

# CQL (Chess Query Language) engine, imported from Scid vs. PC.
# src/cql/ is a subdirectory, so the non-recursive glob above skips it.
file(GLOB CQL_SRC src/cql/*.cpp)
list(APPEND SCID_SRC ${CQL_SRC})
# The engine's #ifdef INTEGRATED branch is the library version (CqlMatchGame),
# as opposed to the STANDALONE command line program.
set_source_files_properties(${CQL_SRC} PROPERTIES COMPILE_DEFINITIONS INTEGRATED)
# The engine has been updated to C++20 style and compiles warning-free with the
# same flags as the rest of the tree, so it needs no -Wno-* suppressions and no
# relaxed MSVC string-literal check.
#
# -frtti: the engine dispatches on dynamic_cast<>() throughout. The release
# packages pass -fno-rtti in CMAKE_CXX_FLAGS (see the ctg2obr() note above and
# .github/workflows/release.yml), so re-enable RTTI for these files only; GCC
# honours the last flag on the command line.
if(NOT MSVC)
  set_source_files_properties(${CQL_SRC} PROPERTIES COMPILE_OPTIONS "-frtti")
endif()

if(MSVC)
  add_executable(scidCommunity WIN32 ${SCID_SRC} resources/win/scid.rc resources/win/scid.manifest
    src/tkdnd/win/TkDND_OleDND.cpp src/tkdnd/win/OleDND.h)
  target_link_options(scidCommunity PRIVATE /ENTRY:mainCRTStartup)
  # cloudfetch_win.cpp is compiled into every MSVC build (the src/*.cpp glob),
  # so its WinHTTP calls need winhttp.lib whether or not libcurl is found.
  set(SCID_WIN_LIBS ole32 shell32 winhttp)
  target_link_libraries(scidCommunity PRIVATE ${SCID_WIN_LIBS})
elseif(APPLE)
  add_executable(scidCommunity ${SCID_SRC})
else()
  find_package(X11 REQUIRED)
  add_executable(scidCommunity ${SCID_SRC} src/tkdnd/unix/TkDND_XDND.c)
  target_link_libraries(scidCommunity PRIVATE ${X11_LIBRARIES})
endif()
set_property(TARGET scidCommunity PROPERTY INTERPROCEDURAL_OPTIMIZATION_RELEASE True)
target_include_directories(scidCommunity PRIVATE ${TCL_INCLUDE_PATH} ${TK_INCLUDE_PATH} ${CMAKE_CURRENT_SOURCE_DIR}/src/external ${CMAKE_CURRENT_SOURCE_DIR}/src)
target_link_libraries(scidCommunity PRIVATE polyglot ${CMAKE_THREAD_LIBS_INIT} ${TCL_LIBRARY} ${TK_LIBRARY})
if(CURL_FOUND)
  target_compile_definitions(scidCommunity PRIVATE SCID_HAVE_CURL)
  target_link_libraries(scidCommunity PRIVATE CURL::libcurl)
endif()

option(SPELLCHKVALIDATE "Verify the integrity of spelling files" OFF)
if(SPELLCHKVALIDATE)
  target_compile_definitions(scidCommunity PRIVATE -DSPELLCHKVALIDATE)
endif()

install(TARGETS scidCommunity DESTINATION bin)

# Create symlink for system-wide access (for RPM/DEB packages installed in /opt)
if(CMAKE_INSTALL_PREFIX MATCHES "^/opt/")
  # Create a symlink from /usr/local/bin to the installed binary
  install(CODE "execute_process(COMMAND ${CMAKE_COMMAND} -E make_directory \
    \$ENV{DESTDIR}/usr/local/bin)")
  install(CODE "execute_process(COMMAND ${CMAKE_COMMAND} -E create_symlink \
    ${CMAKE_INSTALL_PREFIX}/bin/scidCommunity \
    \$ENV{DESTDIR}/usr/local/bin/scidcommunity)")
endif()

file(GLOB ECO_FILES *.eco)
install(FILES ${ECO_FILES} DESTINATION share/scid)
install(DIRECTORY bitmaps DESTINATION share/scid)
install(DIRECTORY books DESTINATION share/scid)
install(DIRECTORY html DESTINATION share/scid)
install(DIRECTORY img DESTINATION share/scid)
# The Woodpecker trainer's bundled puzzles; manifest.csv is for review only.
install(DIRECTORY puzzles DESTINATION share/scid
        FILES_MATCHING PATTERN "set-*.pgn" PATTERN "marks.tsv" PATTERN "Copyright.txt")
install(DIRECTORY scripts DESTINATION share/scid)
install(DIRECTORY sounds DESTINATION share/scid)
install(DIRECTORY tcl DESTINATION share/scid)
# The licence, and the notices of ported code that must travel with binaries.
install(FILES COPYING docs/third-party-notices.md DESTINATION share/scid)

# Install desktop file, appdata, and icons
# Rasterised PNG icons are installed instead of the scalable SVG. flatpak-builder
# runs appstreamcli compose at the end of every build, and it cannot read this
# SVG (it fails with "icon-file-read-error"); the PNGs compose cleanly.
install(FILES data/io.github.whelanh.scidCommunity.desktop DESTINATION share/applications)
install(FILES data/io.github.whelanh.scidCommunity.appdata.xml DESTINATION share/metainfo)
# Keep in sync with the hicolor icon glob in copr/scidcommunity.spec.
install(DIRECTORY data/icons/hicolor DESTINATION share/icons)

# engine phalanx
if(NOT WIN32)
  file(GLOB PHALANX_SRC engines/phalanx-scid/*.c)
  add_executable(phalanx-scid ${PHALANX_SRC})
  set_target_properties(phalanx-scid PROPERTIES COMPILE_FLAGS "-w")
  install(TARGETS phalanx-scid DESTINATION bin)
endif()


option(GTEST "Build unit tests" OFF)
if(GTEST)
  add_subdirectory(gtest)
endif()

option(TREE_BENCH "Build the tree window performance benchmark" OFF)
if(TREE_BENCH)
  add_subdirectory(bench)
endif()

option(BUILD_WEB_UI "Build native C++20 scid-web HTTP/SSE server" OFF)
if(BUILD_WEB_UI)
  add_subdirectory(web_server)
endif()

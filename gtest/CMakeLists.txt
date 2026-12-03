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

# CMake 4 removed compatibility with minima below 3.5, so this floor has to stay
# at or above that. It is 3.16 rather than 3.15 because the bundled googletest
# declares 3.16: a lower floor passes this check and then fails inside googletest.
cmake_minimum_required(VERSION 3.16)
set(CMAKE_CXX_STANDARD 20 CACHE STRING "")

# googletest: prefer the checked-out ./googletest submodule so no network access
# is needed and the caller's working directory is never touched. Fall back to a
# clone inside the build tree only when the submodule is not available.
set(GTEST_SRC "${CMAKE_CURRENT_LIST_DIR}/../googletest")
if(NOT EXISTS "${GTEST_SRC}/CMakeLists.txt")
  set(GTEST_SRC "${CMAKE_BINARY_DIR}/googletest")
  if(NOT EXISTS "${GTEST_SRC}/CMakeLists.txt")
    find_package(Git REQUIRED)
    message(STATUS "googletest sources not found, cloning into ${GTEST_SRC}")
    execute_process(
      COMMAND ${GIT_EXECUTABLE} clone --depth 1 https://github.com/google/googletest.git googletest
      WORKING_DIRECTORY "${CMAKE_BINARY_DIR}"
      RESULT_VARIABLE GTEST_CLONE_RESULT
    )
    if(NOT GTEST_CLONE_RESULT EQUAL 0)
      message(FATAL_ERROR "Failed to clone googletest into ${GTEST_SRC} (git exited with ${GTEST_CLONE_RESULT})")
    endif()
  endif()
endif()
set(gtest_force_shared_crt ON CACHE BOOL "Always use msvcrt.dll")
add_subdirectory(${GTEST_SRC} ${CMAKE_BINARY_DIR}/googletest-build EXCLUDE_FROM_ALL)

# scid_sources
set(SCID_BASE
  ../src/cb2_annotations.cpp
  ../src/cb2_format.cpp
  ../src/cb2_index.cpp
  ../src/cb2_moves.cpp
  ../src/cb2_writer.cpp
  ../src/cbh_annotations.cpp
  ../src/cbh_format.cpp
  ../src/cbh_moves.cpp
  ../src/codec_cb2.cpp
  ../src/codec_scid4.cpp
  ../src/epdbook.cpp
  ../src/scidbase.cpp
  ../src/sortcache.cpp
  ../src/stored.cpp
  ../src/game.cpp ../src/position.cpp ../src/textbuf.cpp ../src/misc.cpp
  ../src/matsig.cpp
  ../src/filter.cpp
  ../src/searchboard.cpp
  ../src/spellchk.cpp
)
add_library(scid_base ${SCID_BASE})
target_include_directories(scid_base PUBLIC ../src)
find_package(Threads REQUIRED)
target_link_libraries(scid_base PUBLIC ${CMAKE_THREAD_LIBS_INIT})

# scid_tests
file(GLOB GTEST_SRC *.cpp)
add_executable(scid_tests ${GTEST_SRC} ../src/polyglot/obrbook.cpp)
target_compile_definitions(scid_tests PRIVATE -DSCID_TESTDIR=\"${CMAKE_CURRENT_LIST_DIR}/\")
target_link_libraries(scid_tests PRIVATE scid_base gtest_main)

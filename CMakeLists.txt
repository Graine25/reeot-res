# Makes the packages of EdgeOfTimeRecomp's 2.0 update from the art and the texts in here, see README.md.
# The build of the game adds this folder as well.

cmake_minimum_required(VERSION 3.25)
if (CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  # project() chooses Debug on Windows, and that takes many minutes for the suits.
  set(CMAKE_BUILD_TYPE Release CACHE STRING "Debug or Release")
endif ()
project(reeot_res LANGUAGES C CXX)

set(REEOT_GAME_DATA "${CMAKE_CURRENT_SOURCE_DIR}/game" CACHE PATH "Your game")
set(REEOT_METADATA_DIR "${CMAKE_CURRENT_SOURCE_DIR}/game/metadata"
    CACHE PATH "achievements.toml and icons, which ReXGlue writes from Default.xex"
)
set(REEOT_PACKAGE_DIR "${CMAKE_CURRENT_BINARY_DIR}/packages" CACHE PATH "Where the packages go")

if (NOT TARGET pkztool)
  if (NOT EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/thirdparty/PKZLib/contrib/zlib/CMakeLists.txt")
    message(FATAL_ERROR "PKZLib is not there. Run: git submodule update --init --recursive")
  endif ()
  set(PKZLIB_BUILD_TESTS OFF)
  add_subdirectory(thirdparty/PKZLib EXCLUDE_FROM_ALL)
endif ()

add_executable(reeot_pictures EXCLUDE_FROM_ALL tools/pictures/main.cpp tools/pictures/pack.cpp)
target_compile_features(reeot_pictures PRIVATE cxx_std_20)
target_link_libraries(reeot_pictures PRIVATE pkzlib)
target_compile_definitions(reeot_pictures PRIVATE _CRT_SECURE_NO_WARNINGS)

include(cmake/packages.cmake)

foreach (name ui menu achievements icons)
  reeot_add_package(${name})
endforeach ()

# The game never loads these two, they would take 90 MB of its memory. The renderer reads them, so
# they are packs of plain pictures.
reeot_add_package(suits PICTURES)
# They have the layout of the originals at a larger size, and their names.
reeot_add_pictures(
  fonts
  fonts/TempusGothic_texture_0.dds      fonts/TempusGothic_texture_0.dds           3
  fonts/SteelworksBook_texture_0.dds    fonts/SansaCon-UltraBlack_texture_0.dds    3
  ui/Reeot_Reminder_Icon_DA.dds         fonts/Reminder_Icon_DA.dds                 2
)

reeot_finish_packages()
